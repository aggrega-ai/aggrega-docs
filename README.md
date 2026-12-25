# Aggrega

## What is Aggrega

Aggrega is an open-source compiler for infrastructure as code in the AI era. You can describe your applications and systems using a catalog of configurable components. The compiler will check and validate the description, pointing at each error it finds. The build is reproducible and compatible with GitOps concepts. The compiler produces files in the languages you already know, which can be deployed with CI and deployment tools you are used to. The language and the catalog support advanced concepts like the relationship between components, policies, for example an agentic AI system with flows of information and guardrails.

- **Developers describe, Ops implement.** Developers declare components, their features and who uses whom; the platform team decides how and where each one runs.
- **One application, many platforms.** The same application runs on Docker Compose on a laptop and on Kubernetes in production: changing target changes a mapping, not your code.
- **Reproducible and governed.** Same input, same output, with every dependency pinned in a lockfile. Your policies plug into the compiler and stop a build that breaks them, saying what to fix.
- **A verified core.** Identical output, nothing emitted that was not declared, and every connection value reaching the consumers its connections name are stated as theorems in Lean about a model of the compiler's shared core. A differential test compares the model with the compiler over example and generated Releases. They are theorems about a model, not a proof about the Go code: [The Verified Core](architecture/17-verified-core.md) states what is proved, of what, and what is not covered.

Aggrega is Italian for 'it brings together': the name says what the tool does, gathering the parts of an application into one description.

- **[Use it with your AI assistant](ai-assistants/set-up.md)**

  Paste one prompt into an assistant that can run commands: it installs Aggrega, adds the Aggrega skill and connects to the Aggrega MCP server, checking with you before it installs anything.

- **[Quickstart](getting-started.md)**

  Install Aggrega, write a runnable example into a folder and run it on your machine, then grow it one step at a time: an AI agent on a local model, or a web app with PostgreSQL.

- **[Learn Aggrega](learn.md)**

  A path through the documentation in reading order, from what Aggrega is for to the language reference.

## An Aggregate and its Release

The developer's Aggregate declares a web application, the PostgreSQL database it uses and the connection between them:

<!-- quotes: examples:quickstart-web/1/aggregate.yaml -->
```yaml
kind: Aggregate
[… omitted: the metadata]
spec:
  components:
    [… omitted: comments]
    web:
      type: core/compute/server
      [… omitted: the password the application signs in with]
      uses:
        database:
          db:
            target: db
```

The Release places that Aggregate: it names the Manifest that decides where it runs and the image the web application runs.

<!-- quotes: examples:quickstart-web/1/release.yaml -->
```yaml
kind: Release
[… omitted: the metadata]
spec:
  aggregate: quickstart-web
  manifest: quickstart-web-compose
  components:
    web:
      infra:
        [… omitted: comments]
        image: hub.aggrega.ai/tools/quickstart-web:1.1.0@sha256:72d42d6db51d34d1268108eca1989e1467ccb2c66d15ed3e50ca97e09003c8fb
        [… omitted: comments]
        port: 8080
```

[The example](language-reference/examples/quickstart-web/README.md) shows every file and what `aggrega build` writes from them, then grows the application step by step, from Docker Compose on your machine to Terraform for AWS.

Aggrega writes Helm charts, Kubernetes manifests, Docker Compose files, Terraform and CloudFormation files from the same kind of description.

## Install

On Linux and macOS:

```bash
curl -fsSL https://aggrega.ai/install.sh | sh
```

On Windows, in PowerShell:

```powershell
irm https://aggrega.ai/install.ps1 | iex
```

Either command installs the `aggrega` binary for the current user. [Install](install.md#install-the-binary) covers what the command does, Homebrew, Scoop, winget and the manual download; [Connect the MCP server](ai-assistants/mcp-server.md) connects an AI assistant. The [Aggrega extension for Visual Studio Code](authoring/editor/install.md#installing-the-extension) brings validation, navigation, hover and completion to Aggrega YAML, backed by the `aggrega` binary.

## The documentation

User-facing documentation for the Aggrega language and compiler, written in English and translated into every other language the site offers. It has three parts.

- **[Architecture](architecture/README.md)** — the "why" of Aggrega. Vision, positioning, mental model, compiler pipeline at conceptual level, enterprise governance, catalog, extensibility, design choices. Follow the numbered chapters 01 through 17 in order for first-time reading.
- **[Authoring Guide](authoring/README.md)** — the "how to sit down and author" of Aggrega. The authoring loop, the four collaborating roles, the kind-to-role map, and how to connect an AI assistant through the Model Context Protocol server. Start with [Authoring Aggrega files](authoring/getting-started.md); to have your AI assistant install and set up Aggrega itself, paste the prompt in [Set up Aggrega with your AI assistant](ai-assistants/set-up.md).
- **[Language Reference](language-reference/README.md)** — the "what" and "how to use" of Aggrega. Start with [Status of the Language](language-reference/10-status.md) for the current state of readiness, then follow the numbered chapters 01 through 09 in order for first-time reading. Unnumbered subdirectories (entities/, vocabulary/, templates/, providers/, plugins/, schema/, cli/, errors/, examples/) are reference catalogs — jump to specific items as needed.

## About Aggrega

The Aggrega compiler is open source under [Apache-2.0](https://github.com/aggrega-ai/aggrega-cli/blob/main/LICENSE), and stays that way: the whole compiler, every feature, today and in every future release.

[About Aggrega](https://aggrega.ai/about/) says who builds it, how to reach them and how to report a problem.

The ecosystem is built on four pillars:

1. **The Separation Model (OAM-Inspired):** Design guidance that separates Developer Intent (the abstract "What" and "How much") from Platform Ops physical reality (the physical "How" and "Where"). The compiler does not enforce the split: it accepts any authoring pattern that passes schema validation.
2. **The Semantic DSL & Operational Ontology:** Developers map their architecture using a closed set of universal cloud primitives (e.g., `server`, `worker`, `stateful-server`) on Aggrega's reserved `component.aggrega.ai/type` label. All advanced context—such as AI agent autonomy, generative capabilities, or data compliance—is layered on top via static Duck-Typing labels, and a catalog classifying components on an axis of its own adds a label key of its own.
3. **Programmable Policies & Validation:** The core Go compiler is unopinionated. Corporate governance is driven entirely by industry standards and pluggable WebAssembly: JSON Schema 2020-12 (authored via a compact YAML-shaped shorthand or full JSON Schema YAML) for catalog validation, the governance socket's `label-transform` role for dynamic topology tagging, and its verdict roles for evaluating architectural security boundaries.
4. **The AOT Compiler & Execution Handoff:** A strict compilation pipeline translates the DSL into a capability-agnostic Intermediate Representation (IR) graph. The IR captures the topology of components and the `uses` edges between them (who uses whom); the compiler passes this graph to the WebAssembly (Wasm) governance socket to detect transitive trust vulnerabilities, then executes Wasm rendering plugins to generate the precise proxy and guardrail configurations. Aggrega writes these artifacts to disk and hands them off to other tools, like CI/CD pipelines or runtime orchestrators, which deploy them.

## License

The Aggrega documentation is released under the Apache License, Version 2.0; the full text is in the [`LICENSE`](https://github.com/aggrega-ai/aggrega-docs/blob/main/LICENSE) file of its repository.
