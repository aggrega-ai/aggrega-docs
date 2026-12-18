# Calling Aggrega from a developer portal

A developer portal scaffolds a repository for a team, or starts a job when someone asks for something. Aggrega fits at that point without a plugin: `aggrega build` is a command, so a portal reaches it through a CI job, which a portal already knows how to start. This page shows two shapes.

- **A scaffolding template.** A Backstage software template creates a repository holding an Aggregate, a Manifest and a Release, plus a CI workflow that runs `aggrega build`.
- **A self-service action.** The same workflow starts on request, through GitHub's REST API, with the Release to build as an input. A portal action that calls a REST endpoint can start it.

Nothing here is a Backstage plugin or module. The template uses actions Backstage ships, and the portal's part in the second shape is one HTTP request.

## The workspace the template creates

The template creates its workspace from [`quickstart-web/4`](../language-reference/examples/quickstart-web/README.md), a web application with PostgreSQL and Redis built for AWS through Terraform. Its Aggregate, Manifest, Release and `.aggrega-config.yaml` are the files the template copies, and the example's page says what each one holds. The template carries no second copy of them: it fetches the example's folder at the `v0.10.7` tag of `aggrega-docs`, and the workflow installs `AGGREGA_VERSION=0.10.7`. The fetch address and `AGGREGA_VERSION` name the same release and move together.

To create a workspace of your own, replace the `fetch:plain` address in the template below with the address of a folder in your own repository that holds your Aggregate and Release.

## The CI workflow

The workflow installs `aggrega` with the documented one-command install, pinned to a release through `AGGREGA_VERSION`, and builds the Release. The install command is the one [Install Aggrega](../install.md#install-with-one-command) documents, and `--auto-pull` fills the lockfile in the job, because a fresh repository holds no lockfile.

The third trigger, `workflow_dispatch`, takes one input, the path of the Release to build. The input reaches the shell through an environment variable and never through the command text, so the value a portal sends cannot become shell syntax. The job also uploads `dist/`, so whoever started it can download what was built.

```yaml
name: aggrega build

on:
  push:
    branches: [main]
  pull_request:
  workflow_dispatch:
    inputs:
      release:
        description: Path of the Release to build
        type: string
        default: release.yaml

permissions:
  contents: read

concurrency:
  group: aggrega-build-${{ github.ref }}
  cancel-in-progress: true

jobs:
  build:
    name: Build the Release
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
        with:
          persist-credentials: false
      - name: Install aggrega
        run: |
          curl -fsSL https://aggrega.ai/install.sh | AGGREGA_VERSION=0.10.7 sh
          echo "$HOME/.local/bin" >> "$GITHUB_PATH"
      - name: Build
        env:
          RELEASE: ${{ inputs.release || 'release.yaml' }}
        run: aggrega build --release "$RELEASE" --auto-pull --no-color
      - uses: actions/upload-artifact@cf430e030ddbb5b0abf93d22962f4752f3646cd9 # v7.0.2
        with:
          name: dist
          path: dist/
```

Save it as `skeleton/.github/workflows/aggrega-build.yaml` beside the template.

## The Backstage software template

The template has one parameter, the repository to create, and three steps: copy the example's workspace, copy the skeleton folder holding the workflow, and publish the result to GitHub. Both copies use `fetch:plain`. Backstage's [source for the action](https://github.com/backstage/backstage/blob/v1.58.0/plugins/scaffolder-backend/src/scaffolder/actions/builtin/fetch/plain.ts) at `v1.58.0` describes it as "Downloads content and places it in the workspace", and its `url` input as a "Relative path or absolute URL pointing to the directory tree to fetch". The `fetch:template` action [describes itself](https://github.com/backstage/backstage/blob/v1.58.0/plugins/scaffolder-backend/src/scaffolder/actions/builtin/fetch/template.ts) as one that "templates variables into file and directory names and content"; the workflow holds `${{ }}` expressions of its own, so the template uses `fetch:plain` for it.

```yaml
apiVersion: scaffolder.backstage.io/v1beta3
kind: Template
metadata:
  name: aggrega-workspace
  title: Aggrega workspace
  description: A repository holding an Aggregate, a Manifest and a Release, with a CI job that runs aggrega build.
spec:
  owner: group:default/platform-team
  type: service
  parameters:
    - title: Where the repository goes
      required:
        - repoUrl
      properties:
        repoUrl:
          title: Repository
          type: string
          ui:field: RepoUrlPicker
          ui:options:
            allowedHosts:
              - github.com
  steps:
    - id: workspace
      name: Copy the Aggregate, Manifest and Release
      action: fetch:plain
      input:
        url: https://github.com/aggrega-ai/aggrega-docs/tree/v0.10.7/language-reference/examples/quickstart-web/4
    - id: ci
      name: Add the CI workflow
      action: fetch:plain
      input:
        url: ./skeleton
    - id: publish
      name: Create the repository
      action: publish:github
      input:
        repoUrl: ${{ parameters.repoUrl }}
        description: An Aggrega workspace
        defaultBranch: main
  output:
    links:
      - title: Repository
        url: ${{ steps.publish.output.remoteUrl }}
```

`owner` names the group that owns the template in your catalog; replace `group:default/platform-team` with yours.

## Calling the workflow from a portal's self-service action

A portal action that calls an HTTP endpoint can start the workflow above, through GitHub's "Create a workflow dispatch event" endpoint. [GitHub's documentation](https://docs.github.com/en/rest/actions/workflows#create-a-workflow-dispatch-event) says: "You can use this endpoint to manually trigger a GitHub Actions workflow run." Its `inputs` body parameter is "Input keys and values configured in the workflow file." The request is

```http
POST https://api.github.com/repos/{owner}/{repo}/actions/workflows/aggrega-build.yaml/dispatches
Accept: application/vnd.github+json
Authorization: Bearer {token}
Content-Type: application/json

{"ref": "main", "inputs": {"release": "release.yaml"}}
```

with the workflow's file name in place of an id, and a token GitHub's documentation lists for the endpoint. The portal fills `{owner}`, `{repo}` and the `release` input from its form.

## What the files are checked against

- **The template** validates against Backstage's published Template schema, [`Template.v1beta3.schema.json`](https://github.com/backstage/backstage/blob/v1.58.0/plugins/scaffolder-common/src/Template.v1beta3.schema.json) at tag `v1.58.0` of `backstage/backstage`, together with the catalog model's `Entity`, `EntityMeta` and `common` schemas at the same tag. The same validation rejects the template with its `steps` removed.
- **The workflow** passes the audits of zizmor 1.32.0, which reports `unpinned-uses` on the same file when the `actions/checkout` pin is replaced by a tag.
- **The workspace** builds with `aggrega build --release release.yaml --auto-pull`, which exits 0 and writes `dist/`.
