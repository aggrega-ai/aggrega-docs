# Language Reference

The "what" and "how to use" of Aggrega. Syntax, CLI invocation, error catalog, worked examples.

Read the chapters below in order for first-time understanding. Reference subdirectories are listed under their chapter — jump directly when looking up a specific entity, keyword, provider, CLI command, or error.

Before reading the chapter sequence, consult [Status of the Language](10-status.md) for the current state of readiness — which language surfaces are available today, which are accepted but not yet acted on by the compiler, and which are planned for future iterations. [Compatibility](compatibility.md) states what a release promises for the schemas, the command line, the assistant tools, the error codes and the plugin kits.

## Entity tier model

Aggrega's authoring entity kinds are organised into three tiers reflecting adoption progression (below). Alongside them sits the platform-owned Workload, which is not an authoring kind of its own — it is the shape a Recipe's synthesized input takes, expressing compute shape through the `form:` vocabulary (stateless, stateful, daemon, scheduled, task, reference). **Tiering is a documentation and onboarding mechanism, not a runtime constraint**: every entity kind is a first-class language citizen; the compiler treats them uniformly; the open-source Aggrega supports all tiers without licensing or feature gating. The tier markers signal "advanced; skip if not needed" for navigation, not capability.

| Tier | Entity kinds | When to adopt |
| --- | --- | --- |
| **Tier 1 — the minimum viable surface** | Aggregate, Component, Recipe, Manifest, Release | Day 1 — solo founders and small teams ship working software with only Tier 1. The mental model: "I have an app; I want to deploy it; here's how." |
| **Tier 2 — role separation** | Feature, FeatureRecipe, Plugin | Day 30 — small teams where roles split (developer + Ops + sometimes Security). Tier 2 enters via provider-rendering Plugins (Ops choose among Helm, helm-chart, Compose, Terraform, CloudFormation and ARM), Features (Security manages credentials separately from app config), and FeatureRecipes (binding-time customisation per provider). |
| **Tier 3 — cross-Component reuse** | SchemaLibrary, MappingLibrary, WorkloadLibrary, ArtifactLibrary | Day 365 — mature catalogs where common shapes recur across many entities. The threshold is informal: when a shape (e.g., `PodResources`) appears in 5+ Components and coordinating updates is friction, a SchemaLibrary entry justifies itself. |

Each progression is opt-in. A solo founder is never forced to look at Tier 3; an enterprise catalog has full access to Tier 3 as needed. Tier 1 is *complete* for the solo-founder use case — a developer can ship working applications using only Tier 1 entities. This is a strong design property: Tier 1 is not a "subset that compiles"; it is a "subset that ships software."

The five-entity Tier 1 surface carries an entry cost — Aggregate + Component + Recipe + Manifest + Release is more ceremony than "drop a YAML file, get a running service." The cost is the price of the four-domain authoring separation (Developer Intent / Platform Catalog / Platform Ops / Routing) that makes Aggrega different from raw Helm or raw Terraform. The Tier 1 tutorials walk through the five-entity setup explicitly.

Within Tier 3, the `spec.templates` / `$instantiate:` mechanic (parametric helpers in SchemaLibrary) is documented as an even-more-advanced sub-feature. Most Tier 3 adopters do not reach for `spec.templates` initially; the threshold is "when your library has 6+ schemas sharing parameterised structure."

## Reading order

1. [How to use this reference](01-getting-started.md)
2. [Naming Conventions](02-naming-conventions.md)
3. [Entity Reference Overview](03-entities.md)
   - **Tier 1**: [aggregate](entities/aggregate.md), [component](entities/component.md), [recipe](entities/recipe.md), [manifest](entities/manifest.md), [release](entities/release.md)
   - **Tier 2**: [feature](entities/feature.md), [featurerecipe](entities/featurerecipe.md), [plugin](entities/plugin.md)
   - **Tier 3**: [schemalibrary](entities/schemalibrary.md), [mappinglibrary](entities/mappinglibrary.md), [workloadlibrary](entities/workloadlibrary.md), [artifactlibrary](entities/artifactlibrary.md)
   - Cross-cutting: [workload](entities/workload.md) (platform-owned compiler kind consumed inside Recipe `workload:`)
4. [Vocabulary Overview](04-vocabulary.md)
   - Vocabulary reference: [topology-triad (provides, inject, uses)](vocabulary/topology-triad.md), [data-pillars (values, infra, parameters, locals)](vocabulary/data-pillars.md), [inheritance-and-interface (extends, implements)](vocabulary/inheritance-and-interface.md), [modifier-system (appliesTo, selectors)](vocabulary/modifier-system.md), [compact-form-authoring](vocabulary/compact-form-authoring.md), [cross-document-ref](vocabulary/cross-document-ref.md), [labels-and-annotations](vocabulary/labels-and-annotations.md), [publishing-surface](vocabulary/publishing-surface.md), [social-contracts](vocabulary/social-contracts.md), [validation-surface](vocabulary/validation-surface.md), [output-composition](vocabulary/output-composition.md), [uri-grammar](vocabulary/uri-grammar.md), [version-resolution](version-resolution.md)
5. [Templates Overview](05-templates.md)
   - Templates reference: [expansion-matrix](templates/expansion-matrix.md), [template-context-contract](templates/template-context-contract.md), [sprig-functions](templates/sprig-functions.md), [parameters-context](templates/parameters-context.md), [assertions-block](templates/assertions-block.md), [rendered-resource-names](templates/rendered-resource-names.md)
6. [Providers Overview](06-providers.md)
   - Providers reference: [architecture](providers/architecture.md), [well-known-annotations](providers/well-known-annotations.md), [reference-matrix](providers/reference-matrix.md), [helm](providers/helm.md), [helm-chart](providers/helm-chart.md), [compose](providers/compose.md), [terraform](providers/terraform.md), [cloudformation](providers/cloudformation.md), [arm](providers/arm.md)
7. [CLI Overview](07-cli.md)
   - CLI reference: [aggrega-build](cli/aggrega-build.md), [aggrega-inspect](cli/aggrega-inspect.md), [aggrega-pull](cli/aggrega-pull.md), [aggrega-lint](cli/aggrega-lint.md), [aggrega-auth](cli/aggrega-auth.md), [aggrega-cache](cli/aggrega-cache.md), [aggrega-config](cli/aggrega-config.md), [aggrega-deprecate](cli/aggrega-deprecate.md), [aggrega-edit-document](cli/aggrega-edit-document.md), [aggrega-explain](cli/aggrega-explain.md), [aggrega-get-schema](cli/aggrega-get-schema.md), [aggrega-import](cli/aggrega-import.md) and [the import answers file](import-answers.md), [aggrega-login](cli/aggrega-login.md), [aggrega-logout](cli/aggrega-logout.md), [aggrega-mcp](cli/aggrega-mcp.md), [aggrega-pin](cli/aggrega-pin.md), [aggrega-plugin](cli/aggrega-plugin.md), [aggrega-push](cli/aggrega-push.md), [aggrega-push-artifact](cli/aggrega-push-artifact.md), [aggrega-registry](cli/aggrega-registry.md), [aggrega-draft](cli/aggrega-draft.md), [aggrega-search](cli/aggrega-search.md), [aggrega-serve](cli/aggrega-serve.md), [aggrega-sign](cli/aggrega-sign.md), [aggrega-skills](cli/aggrega-skills.md), [aggrega-validate](cli/aggrega-validate.md), [aggrega-version](cli/aggrega-version.md), [global-flags](cli/global-flags.md), [configuration](cli/configuration.md), [environment-variables](cli/environment-variables.md), [workspace-boundary](cli/workspace-boundary.md)
8. [Errors Overview](08-errors.md)
   - Errors reference: [fatal-halts](errors/fatal-halts.md), [warnings](errors/warnings.md), [sentinels](errors/sentinels.md), [error-translation](errors/error-translation.md)
9. [Examples Overview](09-examples.md)
   - Examples reference: [01-getting-started](examples/01-getting-started.md), [02-data-model](examples/02-data-model.md), [03-features-and-policies](examples/03-features-and-policies.md), [04-secrets](examples/04-secrets.md), [05-credential-features](examples/05-credential-features.md), [06-composition](examples/06-composition.md), [07-input-kinds](examples/07-input-kinds.md), [08-advanced-patterns](examples/08-advanced-patterns.md), [09-cross-boundary-routing](examples/09-cross-boundary-routing.md); runnable workspaces: [Runnable Examples](examples/README.md)

## Plugin authoring reference

The Wasm plugin surface sits alongside the chapter sequence rather than inside it: a plugin author reads it independently of the entity-authoring path. The [plugin](entities/plugin.md) entity page covers the catalog authoring surface; the pages below cover the sockets, the payloads, and the author workflow.

- [plugin-contract](plugins/plugin-contract.md) — the sockets a plugin attaches to, their pipeline placement, and each socket's input and output shapes.
- [plugin-developer-guide](plugins/plugin-developer-guide.md) — the end-to-end author workflow: `describe()`, capability claims, runtime limits, the publish/pull/build lifecycle, signing, versioning.
- [policy-socket](plugins/policy-socket.md) — the governance socket in depth: its four roles, the verdict severities, the operator input channel, and writing a policy for either engine that ships inside the compiler.
- [governance-attachment-facts](plugins/governance-attachment-facts.md) — the per-attachment facts a governance policy reads off the build graph, including the three units of the sensitivity marking and why an absent marking is not permission.
- [when-to-use-a-pipeline-step](plugins/when-to-use-a-pipeline-step.md) — choosing between a pipeline step and a templated FeatureRecipe.
- [embedded-plugins](plugins/embedded-plugins.md) — the plugins that ship inside the compiler binary.
- [tagging-plugins](plugins/tagging-plugins.md) — the two built-in governance plugins that write labels without a policy, `governance/label-injector` and `governance/selector-tagger`: their settings and what each writes.
- [core-importers](plugins/core-importers.md) — the compiler's importers, from Langflow, Flowise and n8n to Compose, MCP, the agent frameworks, the resource-schema importers, Azure Resource Manager templates, AWS CloudFormation templates and Terraform configurations: what each reads and drafts, the target an import drafts for, their settings, and their publication with each compiler release.
- [authoring-a-provider-walkthrough](plugins/authoring-a-provider-walkthrough.md) — a worked walkthrough of authoring a provider guest, from an empty directory to a build that writes the files the provider rendered.
- [writing-a-governance-plugin](plugins/writing-a-governance-plugin.md) — writing a governance plugin of your own from the plugin kit's adapter skeleton: one rule, each role's export run by hand, a `Plugin` entity in the workspace's catalog, and a build it refuses.
- [compatibility](compatibility.md#plugin-kits) — how the plugin kits version: what a patch and a minor release of a kit may change, and what keeps a built plugin loading.
