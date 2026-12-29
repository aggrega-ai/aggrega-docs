---
example:
  level: start
  tier: catalog-only
  position: 49
  products: [core/observability/langfuse, core/datastore/postgres, core/datastore/redis, core/storage/s3-object-store]
  shows: [connections, features, guardrails]
---

# A chart that installs several services: name one of them, and restrict each

An application connected to the console of a tracing platform that its
maintainers' own chart installs, with a network policy for each of the
platform's parts and one address admitted for the console alone.

One chart can install several services. Langfuse's installs a console, which
people and applications call, and a worker, which processes what arrives in the
background. To a network policy written for "the platform" they are one thing:
the application that may call the console may call the worker too, and an
address the console needs is opened to both.

The `core/observability/langfuse` Component names these parts, `console` and
`worker`, and its chart Recipe says which pods each one is. A connection can
then name one part, and a Feature that restricts the network treats each on its
own. The rules are on the pages of the
[Component](../../entities/component.md#exported-components-exportedcomponents),
the [Recipe](../../entities/recipe.md#the-components-field--naming-the-parts-of-one-render)
and the [FeatureRecipe](../../entities/featurerecipe.md#reading-a-hosts-components).

## Who writes what

| file | author | what it says here |
|---|---|---|
| `aggregate.yaml` | the developer | the platform, its stores, and an application connected to the platform's console |
| `release.yaml` | the operator | the namespace, the Secrets, and the two network Features on the platform |
| `manifest.yaml` | the operator | which Recipe realizes each component and each Feature on Kubernetes |

This workspace authors **no catalog entity of its own**.

## Draft the example

You can build this example with the commands below, or [have your AI assistant build it for you](#with-an-ai-assistant).

Write the example into a new folder named after it:

```sh
aggrega draft --example chart-exported-components
```

It then prints the commands to run next. The first changes into the new folder:

```sh
cd chart-exported-components
```

## Build

```bash
aggrega build --release release.yaml --auto-pull
```

Lockfiles are not shipped, so the first build resolves one. The build also
fetches the Langfuse chart from its publisher's chart repository, which has to
be reachable.

## With an AI assistant

An AI assistant [set up with Aggrega's tools](../../../ai-assistants/set-up.md)
can do the same: paste this prompt into it.

<!-- copyable -->

> Use the Aggrega tools only, and create no folder yourself. If the Workspace folder holds no `chart-exported-components` folder yet, call the `draft` tool once with `example` set to `chart-exported-components` and no `dir`: it writes the example into a new `chart-exported-components` folder. Then call the `build` tool with `workspace_root` set to `chart-exported-components`, `release` set to `release.yaml`, `auto_pull` set to true and `write` set to true. Tell me which files the build wrote; they are under `chart-exported-components/dist/`.

## Connecting to one part

The developer writes the part after the component's name:

<!-- quotes: aggregate.yaml -->
```yaml
    app:
      type: core/compute/worker:1.0.0
      uses:
        tracing:
          console:
            # One part of the platform. `target: tracing` would be all of it.
            target: tracing.console
            inject:
              env:
                - { in: LANGFUSE_HOST, from: endpoint }
```

The application reads what the console publishes, here its address.

## Restricting each part

The operator attaches `core/egress-allowlist`, which limits where the platform's
pods may connect, and `core/caller-allowlist`, which limits who may connect to
them. An address can be admitted for one part by naming it:

<!-- quotes: release.yaml -->
```yaml
            egress-allowlist:
              type: core/egress-allowlist:1.2.0
              infra:
                control_plane_present: true
                admitted_destinations:
                  # The analytics store, for every part of the platform.
                  - cidr: 192.0.2.1/32
                  # A sign-in provider, for the console alone.
                  - cidr: 198.51.100.10/32
                    component: console
            caller-allowlist:
              type: core/caller-allowlist:1.1.0
              infra:
                control_plane_present: true
```

The two addresses are documentation addresses: replace them with yours.

## The policies

Each Feature writes one policy for each of the platform's two workloads.

**Who may call.** The console admits its own pods and the application's. The
worker admits its own pods and nothing else: the application connected to the
console, not to the platform.

<!-- quotes: boundaries/platform/helm/tracing--caller-allowlist--networkpolicy.yaml -->
```yaml
  name: "tracing-web-deployment-caller-allowlist"
[… omitted: the namespace, and the console's pods, which the policy selects]
  ingress:
    - from:
        -
          namespaceSelector:
            matchLabels:
              "kubernetes.io/metadata.name": "langfuse"
          podSelector:
            matchLabels:
              "app": "web"
              "app.kubernetes.io/instance": "tracing"
              "app.kubernetes.io/name": "langfuse"
        -
          namespaceSelector:
            matchLabels:
              "kubernetes.io/metadata.name": "langfuse"
          podSelector:
            matchLabels:
              "app": "app"
      ports:
        - port: 3000
          protocol: "TCP"
[… omitted: the start of the next policy]
  name: "tracing-worker-deployment-caller-allowlist"
[… omitted: the namespace, and the worker's pods]
  ingress:
    - from:
        -
          namespaceSelector:
            matchLabels:
              "kubernetes.io/metadata.name": "langfuse"
          podSelector:
            matchLabels:
              "app": "worker"
              "app.kubernetes.io/instance": "tracing"
              "app.kubernetes.io/name": "langfuse"
      ports:
        - port: 3030
          protocol: "TCP"
```

**Where each may connect.** Both reach the database, the cache, the object store,
the cluster's DNS and the analytics store. Only the console reaches the sign-in
provider:

<!-- quotes: boundaries/platform/helm/tracing--egress-allowlist--networkpolicy.yaml -->
```yaml
  name: "tracing-web-deployment-egress-allowlist"
[… omitted: the console's pods, its stores and the DNS]
    - to:
        -
          ipBlock:
            cidr: "192.0.2.1/32"
        -
          ipBlock:
            cidr: "198.51.100.10/32"
[… omitted: the start of the next policy]
  name: "tracing-worker-deployment-egress-allowlist"
[… omitted: the worker's pods, its stores and the DNS]
    - to:
        -
          ipBlock:
            cidr: "192.0.2.1/32"
```

## A part the Component does not name

The chart calls the console's workload `web`; the Component calls that part
`console`. Change the Aggregate's target to `tracing.web`, and the build halts:

<!-- quotes: output:refusal.txt -->
```text
[DEVELOPER_ERROR E0358] aggregate.yaml at .spec.components.app.uses.tracing.console
  uses edge target names a component its owner does not export ("tracing.web", component "tracing", which exports "console, worker", wired into socket "tracing"). Name one of the components it exports, or the component alone to reach the whole of it.
```

## A Recipe that names no parts

The catalog's other Kubernetes Recipe for this platform, `helm/langfuse:1.1.0`,
declares no `components`, so with it neither Feature can tell the parts apart
and this Release halts: connect to `tracing` and remove `component: console`
from the range, and it builds.

## What the build cannot know

- **Whether the policies are enforced.** Only the cluster's network plugin
  enforces them; `control_plane_present: true` is the operator's statement that
  it does.
- **The Secrets and the analytics store.** The Release names Secrets that already
  exist in the namespace `langfuse`, and an analytics store that runs outside the
  Aggregate. Create both before applying the files.
