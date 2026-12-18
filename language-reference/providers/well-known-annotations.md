# Well-Known Annotations

Providers read specific annotations to configure platform-specific context — set on a Release boundary or a Release component entry, or declared in the Aggregate on a subsystem or a component instance. The compiler itself is agnostic to the *values* of these annotations — it passes them through as opaque strings. Each provider declares which annotations it reads, at which scope, and what default applies when the annotation is absent. That declaration lives on a provider-rendering Plugin's `spec.provider.wellKnownAnnotations`, and it is deliberately narrow: a provider lists a key only where it reads it. A provider that reads none of them declares `spec.provider.readsNoWellKnownAnnotations: true` instead.

The support matrix in this chapter is **generated from those declarations**, at the grain the declaration carries — per provider **per input kind**, because a provider can read a key when it synthesizes a deployment unit and have no way to read it when it renders a vendored artifact. Author against the matrix here: a cell says what that provider reads on that path, because a cell cannot say anything the provider did not declare. A declaration that names an input kind the provider's own render-behavior contract does not render is refused when the Plugin entity is read, so the two claims cannot disagree.

The **reserved vocabulary** is the wider set, and it lives in two places instead — this chapter, which names every reserved key including the ones no provider reads, and the reserved-prefix set the publishing lint checks.

## The Invariants

1. The compiler never interprets or validates the value of a provider well-known annotation: it carries the key and its value through the cascade, and warns where a target does not act on the key.
2. Each provider documents which annotations it reads and what defaults it applies.
3. Annotations apply uniformly within a boundary. If a value varies per component, it belongs in component-level annotations (overriding boundary annotations) or in component `infra`.
4. Provider well-known annotations never duplicate component labels. Component labels describe *what a component is*. Boundary annotations describe *where a component deploys*.
5. Recipes do not handle provider well-known annotations. The provider applies placement context (namespace, registry prefix, service account) automatically after the Recipe produces its content.
6. The `aggrega.ai/` prefix is reserved for the standard library. Custom enterprise annotations use their own prefix.
7. Component-level annotations in the Release override boundary-level annotations (deep-merge, component wins). Where a provider assembles the output of several boundaries into one artifact, it may require an annotation to resolve uniformly across them — the `helm-chart` provider takes the umbrella chart's name from `aggrega.ai/chart-name`, and when more than one boundary contributes to the same chart and they resolve that annotation to different values, the build halts naming the disagreeing boundaries, because one chart cannot carry two names.
8. Annotations the Aggregate declares reach the same keys beneath the Release's. A key declared on a subsystem or on a component instance — in the Aggregate itself, or in a module it imports, where it reaches the module's own components — applies to the component wherever the Release sets no value for that key; where the Release sets one, on the boundary or on the component's entry, the Release's value is the one applied. A catalog entity's own annotations never set one. `aggrega.ai/chart-name` is the exception to the Aggregate's reach: it names an assembly rather than a component, and is read from the Release boundaries that contribute to it.

## The Complete Annotation Matrix

### How to read this matrix

The six category tables below name every annotation in the reserved `aggrega.ai/` vocabulary, what it controls, and what the provider does when it is absent. Whether a given provider applies a given key is a finer question, because a provider renders more than one **input kind** — a vendored artifact (`sourced`), a Workload the provider synthesizes itself (`synthesized`), or a Recipe's `artifacts:` as a node's whole output (`artifacts-only`) — and a key can be read on one of those paths while being unreachable on another. Which provider renders which input kind is at [../../architecture/16-recipe-input-composition.md](../../architecture/16-recipe-input-composition.md); what each one applies is [Support by provider and input kind](#support-by-provider-and-input-kind) below, which is this page's authoritative statement.

Every cell in that grid carries one of three tiers:

- **Applied** — the provider applies the key on this input kind, and the rendered output changes deterministically as a result.
- **Applied conditionally** — the compiler emits an *additive* override beside the target artifact instead of editing the artifact, so whether the value takes effect depends on that artifact exposing a matching key of its own. Effective in practice, never a guarantee. **No provider implements a conditional cell**, and the declaration surface carries no way to express one, so the generated grid below emits only the other two tiers. The tier is named because the route genuinely exists for a vendored artifact, and a two-tier vocabulary would force the matrix either to claim a guarantee it cannot make or to deny that the route exists at all.
- **Not applied** — no provider applies the key on this path: the target has no render slot for it there, so the placement mechanism contributes nothing to what is rendered, and the category table's **Default** column says what you get instead. The value still passes through the build as an opaque string, untouched. The tier is named for the mechanism rather than for the fate of the value, because those are different questions and only the first is one a cell can answer: what a provider applies is a property of that target's render slots, which is exactly what the declaration behind each cell states.

Two scopes, and only one of them makes input kind a meaningful axis:

- **Node-scoped** — `aggrega.ai/namespace`, `aggrega.ai/image-registry`, `aggrega.ai/image-pull-secret`, `aggrega.ai/service-account` and `aggrega.ai/kubernetes-version` shape one component's own rendered output, which the path its input kind selects produces. These are the grid's columns.
- **Assembly- and reference-scoped** — `aggrega.ai/chart-name` is resolved once when an umbrella chart is assembled, `aggrega.ai/azure-deployment-scope`, `aggrega.ai/azure-subscription` and `aggrega.ai/azure-resource-group` when an `arm` template is assembled, and the `aggrega.ai/aws-*` and `aggrega.ai/azure-*` keys a provider reads when a reference crosses a boundary. Input kind is not an axis for any of them: the value is read at the assembly or at the reference, however each contributing node was rendered. They have their own table at [Keys resolved per assembly and per reference](#keys-resolved-per-assembly-and-per-reference).

### Category 1 — Placement

| Annotation | Applied by | Purpose | Default |
| --- | --- | --- | --- |
| `aggrega.ai/namespace` | `helm` (sourced, synthesized, artifacts-only); `compose` (sourced, synthesized) | Kubernetes namespace (helm); Docker network name (compose) | Not injected if absent (helm); a network named for the path of the compose file, shared by every node in that file without the annotation (compose) |
| `aggrega.ai/project-name` | reserved; no provider reads it | Reserved for a Docker Compose project name | — |
| `aggrega.ai/region` | reserved; no provider reads it | Reserved for a cloud region at placement scope | — |
| `aggrega.ai/account-id` | reserved; no provider reads it | Reserved for a cloud account identifier at placement scope | — |
| `aggrega.ai/kubernetes-version` | `helm` (sourced) | Kubernetes version of the cluster the component deploys to, which a chart rendered from source reads as `.Capabilities.KubeVersion` | The version the stock `helm template` of the same helm release renders for: that of the Kubernetes client library the provider is built with |

`aggrega.ai/namespace` is dual-purpose by design. It expresses the same logical-isolation intent — *"this boundary's resources live in their own addressable scope"* — in each target's native form: a Kubernetes `metadata.namespace` for helm, a Docker network name for compose. Recipe authors set one annotation; each provider materialises it appropriately for the target. For the compose case, the network name is resolved per node from the annotation on that node, falling back to the path of the compose file where the node carries no annotation — so unannotated boundaries that share one compose file share one network, and `aggrega.ai/namespace` is what separates them. Whichever of the two supplies the identity, it is then written into the characters a compose network name accepts — every other character is written out as an escape rather than substituted for, so two identities that differ at all stay on two networks, and the identity's case is kept as authored. [The compose provider reference](compose.md) documents the derivation in full, including how to read an encoded name and what a rename costs.

`aggrega.ai/kubernetes-version` states a property of the cluster a component deploys to rather than where in it the component lands: chart templates choose an API version, a field or a whole mechanism by the version they are rendered for, and the build has no cluster to ask. The helm provider reads the value the way `helm template --kube-version` reads its flag and halts the build on a value that is not a version; where none is named, a chart renders for the version `helm template` of the same helm release renders for. [The helm provider reference](helm.md#the-kubernetes-version-a-chart-is-rendered-for) documents the accepted forms and the default.

### Category 2 — Registry

| Annotation | Applied by | Purpose | Default |
| --- | --- | --- | --- |
| `aggrega.ai/image-registry` | `helm`, `compose` — synthesized only | Registry prefix for container images, applied to every synthesized container image reference | No prefix |
| `aggrega.ai/image-pull-secret` | `helm` — synthesized only | Kubernetes `imagePullSecrets` name, unioned into the synthesized pod's existing entries | None |

### Category 3 — Networking

| Annotation | Applied by | Purpose | Default |
| --- | --- | --- | --- |
| `aggrega.ai/cluster-domain` | reserved; no provider reads it | Reserved for a DNS suffix for cross-namespace service discovery | — |
| `aggrega.ai/ingress-class` | reserved; no provider reads it | Reserved for a Kubernetes IngressClass on Ingress resources | — |
| `aggrega.ai/service-mesh` | reserved; no provider reads it | Reserved for mesh sidecar injection annotations | — |

### Category 4 — Security

| Annotation | Applied by | Purpose | Default |
| --- | --- | --- | --- |
| `aggrega.ai/service-account` | `helm` — synthesized only | Kubernetes `ServiceAccount` for synthesized Pods; overrides the Recipe's `workload.serviceAccount` when both are set | The Recipe's `workload.serviceAccount`, or unset when the Recipe declares none |
| `aggrega.ai/pod-security-standard` | reserved; no provider reads it | Reserved for a Pod Security Standards level | — |
| `aggrega.ai/iam-role` | reserved; no provider reads it | Reserved for a cloud identity role bound to a workload | — |

### Category 5 — Packaging

| Annotation | Applied by | Purpose | Default |
| --- | --- | --- | --- |
| `aggrega.ai/chart-name` | `helm-chart` — per assembly | Umbrella chart name | Aggregate name and the umbrella's assembly path joined — see [Chart-name resolution](helm-chart.md#chart-name-resolution) |
| `aggrega.ai/chart-version` | reserved; no provider reads it | Reserved for a Helm chart version | — |
| `aggrega.ai/stack-name` | reserved; no provider reads it | Reserved for an explicitly named stack | — |
| `aggrega.ai/tf-backend` | reserved; no provider reads it | Reserved for a Terraform state backend identifier | — |

### Category 6 — Cloud target

| Annotation | Applied by | Purpose | Default |
| --- | --- | --- | --- |
| `aggrega.ai/aws-account` | `cloudformation` — per cross-boundary reference | AWS account the stack (boundary) deploys into | Same-account — a cross-stack reference resolves through a same-account stack-export import |
| `aggrega.ai/aws-region` | `cloudformation` — per cross-boundary reference | AWS region the stack (boundary) deploys into | Same-region — a cross-stack reference resolves through a same-region stack-export import |
| `aggrega.ai/aws-assume-role-arn` | `cloudformation` — per cross-boundary reference | IAM role ARN a cross-account stack read assumes to reach a peer stack's exported values | No role is supplied on a cross-account reference |
| `aggrega.ai/azure-subscription` | `arm` — per cross-boundary reference, and per assembly at management-group scope | Azure subscription the boundary's template deploys into; at management-group scope, the subscription its subscription and resource-group content deploys to | The producer is taken to be in the consuming deployment's own subscription |
| `aggrega.ai/azure-resource-group` | `arm` — per cross-boundary reference, and per assembly at subscription and management-group scope | Azure resource group the boundary's template deploys into | The producer is taken to be in the consuming deployment's own resource group; a subscription-scope or management-group-scope template with resource-group content halts |
| `aggrega.ai/azure-management-group` | `arm` — per cross-boundary reference to a producer at management-group scope | Azure management group the boundary's template deploys to | The producer is taken to be in the consuming deployment's own management group, which only a consuming template deployed at management-group scope has; a reference from any other scope halts |
| `aggrega.ai/azure-deployment-scope` | `arm` — per assembly and per cross-boundary reference | Scope the boundary's template deploys at: `resourceGroup`, `subscription` or `managementGroup` | Resource-group scope |

Each CloudFormation boundary renders into one stack. When a `uses` edge crosses
from one boundary to another, the `cloudformation` provider needs to know where the
peer stack lives to shape the reference: two stacks in the same account and region
exchange values through a stack export and import; a peer in a different account or
region needs a cross-account stack-output read, optionally under an assumed role.
These annotations carry that placement context. Each is read at the moment the
provider shapes such a reference, and resolved through the ordinary annotation
cascade at that moment — a value set on the component wins over a value set on
the boundary, and a value the Release sets wins over one the Aggregate declares.
A boundary-level value is therefore the common way to express
them, not the only one. They are opaque scalar pointer
strings — the provider pipes them into the reference it builds and never resolves
them against live AWS state; the account, region, and role are supplied by the
Release or declared in the Aggregate, and the runtime environment resolves the final physical read. When every
annotation is absent, the provider treats the peer as same-account and same-region
and supplies no role.

The `arm` provider reads its placement annotations in the same way. Each Azure boundary renders
into one deployment. When a `uses` edge crosses from one boundary to another,
`aggrega.ai/azure-subscription` and `aggrega.ai/azure-resource-group` name where the
producing deployment lives, and the provider builds that deployment's resource ID from
them. They resolve through the same annotation cascade and are opaque scalar strings;
the provider never resolves them against live Azure state. When one is absent, the
producer is taken to be in the consuming deployment's own subscription, resource group
or management group; where the consuming level has none of its own, the build halts
naming the annotation.

`aggrega.ai/azure-deployment-scope` chooses the scope an `arm` boundary's template
deploys at: `resourceGroup`, the default, `subscription` or `managementGroup`. At
subscription scope, the content the boundary's components write for a resource
group is deployed as one nested deployment into the resource group
`aggrega.ai/azure-resource-group` names, so that annotation is then required. At
management-group scope, the content written for a subscription and the content
written for a resource group are deployed as two nested deployments to the
subscription `aggrega.ai/azure-subscription` names, the second into the resource
group `aggrega.ai/azure-resource-group` names, so both annotations are then
required. A value naming no scope halts the build. A `uses` edge reads a producer
deployed at resource-group, subscription or management-group scope; the
resource ID the consumer reads it by takes `aggrega.ai/azure-subscription`,
`aggrega.ai/azure-resource-group` or `aggrega.ai/azure-management-group`, as the
producer's scope requires. The arm provider
reference documents the templates for [subscription](arm.md#deploying-at-subscription-scope)
and [management-group](arm.md#deploying-at-management-group-scope) scope.

### Support by provider and input kind

The node-scoped keys, per provider per input kind. Column headers drop the `aggrega.ai/` prefix every key carries. `applied` and `—` carry the tiers defined above, `—` being *not applied*; `n/a` means the provider does not render that input kind at all, so no path exists there for the key to be applied on or missed on.

<!-- BEGIN GENERATED: well-known-annotation-support -->
| Provider | Input kind | `namespace` | `image-registry` | `image-pull-secret` | `service-account` | `kubernetes-version` |
| --- | --- | --- | --- | --- | --- | --- |
| `helm` | sourced | applied | — | — | — | applied |
| `helm` | synthesized | applied | applied | applied | applied | — |
| `helm` | artifacts-only | applied | — | — | — | — |
| `compose` | sourced | applied | — | — | — | — |
| `compose` | synthesized | applied | applied | — | — | — |
| `compose` | artifacts-only | — | — | — | — | — |
| `helm-chart` | sourced | — | — | — | — | — |
| `helm-chart` | synthesized | n/a | n/a | n/a | n/a | n/a |
| `helm-chart` | artifacts-only | n/a | n/a | n/a | n/a | n/a |
| `terraform` | sourced | — | — | — | — | — |
| `terraform` | synthesized | n/a | n/a | n/a | n/a | n/a |
| `terraform` | artifacts-only | — | — | — | — | — |
| `cloudformation` | sourced | — | — | — | — | — |
| `cloudformation` | synthesized | n/a | n/a | n/a | n/a | n/a |
| `cloudformation` | artifacts-only | — | — | — | — | — |
| `arm` | sourced | — | — | — | — | — |
| `arm` | synthesized | n/a | n/a | n/a | n/a | n/a |
| `arm` | artifacts-only | — | — | — | — | — |

*Every provider distributed with the compiler has rows here, including one that reads no placement annotation at all — an empty row set would be indistinguishable from a provider nobody has described yet. A provider supplied separately declares what it reads in the same way and is not listed here, because a published page cannot enumerate providers it has never seen.*
<!-- END GENERATED: well-known-annotation-support -->

A Recipe may declare more than one input kind at once — a `workload:` with `artifacts:` alongside it, for instance. Read the grid per kind: the synthesized output of such a node is the `synthesized` row, and its artifact files are the artifacts case. The `artifacts-only` row is the input kind where a Recipe declares `artifacts:` and nothing else.

**You do not have to consult the grid to find out.** Setting a key that the target of one of your renders reads on none of that render's input kinds produces a warning naming the key, the target and every input kind that render declares, so a cell you landed in by accident announces itself at the moment you build rather than waiting for you to think of looking here:

```text
warning: node "frontend" (provider "helm-chart"): target "helm-chart" does not support annotation aggrega.ai/namespace on sourced input and ignored it
```

**On a render declaring more than one input kind the warning is about that render as a whole, not about one of its halves.** Because the kinds compose by addition, a target reading the key on any one of them does apply it, and that render's output carries the result — so no warning is raised. A warning appears only when every kind that render declares misses the key, and it names them all:

```text
warning: node "backend" (provider "helm"): target "helm" does not support annotation aggrega.ai/cluster-domain on sourced or synthesized input and ignored it
```

So a `workload:` alongside a `source:` is enough to make `aggrega.ai/service-account` take effect on that node, and the build stays quiet about it — which is the honest report, because the value reaches the synthesized half and appears in the emitted manifests.

**Read the grid per render, not per component.** A feature attached to a node generates its resources through the target its own FeatureRecipe names, at the input kinds that FeatureRecipe declares — so it lands in its own row of this grid, which need not be the row its host component lands in. A component synthesizing its Workload while an attached feature contributes `artifacts:` alongside it reads the `synthesized` row for the component's own manifests and the `artifacts-only` row for the attachment's files, and a key applied on the first can be missed on the second. The warning follows the same split and tells you about each separately, because they are different files. A feature attached to a boundary rather than to a named component reads the grid the same way.

The value still passes through untouched — the build does not halt, because a boundary spanning components on heterogeneous targets will always have some render that cannot act on a given key, and that is an ordinary Release rather than a mistake. A boundary annotation cascades, so one authored line yields one warning per render that cannot act on it, which is how you see *which* parts of your output are affected. It belongs to the `unsupported-field` class and is silenced with that class's flag; [Warnings](../errors/warnings.md) has the detail. Two limits worth knowing: only the bare `aggrega.ai/` keys are checked, since a sub-prefixed key is your own vocabulary, and a provider that declares no support claim at all produces no warning, because there is nothing to compare what you authored against. A provider declaring that it reads none of these keys is not silent in that way: `readsNoWellKnownAnnotations: true` on its Plugin entity is a claim covering no key, so every bare key reaching one of its renders draws the warning. The `terraform` provider declares it.

**Why a vendored artifact applies fewer keys.** A node-scoped annotation is applied where the provider has a render slot for it. When the provider synthesizes the resources itself it owns every field of the result, so a registry prefix, a pull secret and a service account all have somewhere to land. A vendored artifact — a Helm chart, a compose file, a Terraform module — carries its own configuration interface instead, and the compiler does not read that interface, so it cannot know which of the artifact's own keys a registry prefix or a service account would correspond to. Placement that the surrounding render call controls still applies, which is why `aggrega.ai/namespace` is applied to a chart rendered from source, and to the files a Recipe or Feature adds as `artifacts:`. Placement that would mean deciding where inside someone else's artifact a value belongs does not, and an author supplies it through that artifact's own values. This is why the sourced rows are sparse where the synthesized rows are full, and it is the shape to expect of any key added later.

### Keys resolved per assembly and per reference

The assembly- and reference-scoped keys are not node-scoped, so they sit outside the grid above rather than being folded into it: input kind is not a meaningful axis for them, and giving each one a row per input kind would repeat a single cell three times and imply a distinction that does not exist. Each declares the boundary scope, and the table below is generated from those declarations.

<!-- BEGIN GENERATED: well-known-annotation-boundary-scope -->
| Annotation | Applied by | Purpose | Default |
| --- | --- | --- | --- |
| `aggrega.ai/chart-name` | `helm-chart` | Name of the assembled umbrella Helm chart. | The Aggregate name and the umbrella's assembly path — its output directory under dist/, such as boundaries/data/helm-chart — are used, each encoded and joined. |
| `aggrega.ai/aws-account` | `cloudformation` | The AWS account the stack (boundary) deploys into. A cross-boundary reference reads it to decide whether a peer stack sits in the same account. | The peer is treated as same-account, and a cross-stack reference resolves through a same-account stack-export import rather than a cross-account stack-output read. |
| `aggrega.ai/aws-region` | `cloudformation` | The AWS region the stack (boundary) deploys into. A cross-boundary reference reads it to decide whether a peer stack sits in the same region. | The peer is treated as same-region, and a cross-stack reference resolves through a same-region stack-export import. |
| `aggrega.ai/aws-assume-role-arn` | `cloudformation` | The IAM role ARN a cross-account stack read assumes to reach a peer stack's exported values. | No role is supplied, and a cross-account reference carries no assume-role. |
| `aggrega.ai/azure-subscription` | `arm` | The Azure subscription the boundary's template deploys into. A cross-boundary reference to a boundary deployed at resource-group or subscription scope reads it to build the producing deployment's resource ID, and a boundary deployed at management-group scope deploys its subscription and resource-group content to it. | The producer is taken to be in the consuming deployment's own subscription; a boundary deployed at management-group scope with subscription or resource-group content halts naming the annotation, and so does a read at management-group scope of a producer at resource-group or subscription scope. |
| `aggrega.ai/azure-resource-group` | `arm` | The Azure resource group the boundary's template deploys into. A cross-boundary reference to a boundary deployed at resource-group scope reads it to build the producing deployment's resource ID, and a boundary deployed at subscription or management-group scope deploys its resource-group content into it. | The producer is taken to be in the consuming deployment's own resource group; a boundary deployed at subscription or management-group scope with resource-group content halts naming the annotation. |
| `aggrega.ai/azure-management-group` | `arm` | The Azure management group the boundary's template deploys to. A cross-boundary reference to a boundary deployed at management-group scope reads it to build the producing deployment's resource ID. | The producer is taken to be in the consuming deployment's own management group, which only a consuming template deployed at management-group scope has; a reference from any other scope halts naming the annotation. |
| `aggrega.ai/azure-deployment-scope` | `arm` | The scope the boundary's template deploys at, resourceGroup, subscription or managementGroup. At subscription scope the template's resource-group content deploys as one nested deployment into the resource group aggrega.ai/azure-resource-group names; at management-group scope the subscription content and the resource-group content deploy as two nested deployments, to the subscription aggrega.ai/azure-subscription names. | The template deploys at resource-group scope. |
<!-- END GENERATED: well-known-annotation-boundary-scope -->

**When each is resolved**, which the declaration itself does not carry. `aggrega.ai/chart-name` is resolved once per umbrella-chart assembly, from the boundary annotation cascade; every contributor to one assembly must resolve it to the same value, and disagreement halts the build naming the boundaries. The `aggrega.ai/aws-*` keys and the `aggrega.ai/azure-*` keys the `arm` provider reads are resolved per cross-boundary reference from the producing component's own annotation set, in which a component's Release entry wins over its boundary's and a value the Release writes wins over one the Aggregate writes; Category 6 above describes the reference each one shapes. `aggrega.ai/azure-deployment-scope`, `aggrega.ai/azure-subscription` and `aggrega.ai/azure-resource-group` are also resolved once per `arm` template, from the annotation set of each component assembling into it: every component must resolve the scope to the same value, and every component writing resource-group content into a subscription-scope or management-group-scope template the resource group, and every component writing subscription or resource-group content into a management-group-scope template the subscription, or the build halts naming two that disagree. A Feature attached to the whole boundary carries no annotations of its own and takes each of these the boundary's components resolve to one value.

### Reserved names no provider reads

These keys in the matrix above are marked *reserved; no provider reads it*:
`aggrega.ai/project-name`, `aggrega.ai/region`, `aggrega.ai/account-id`,
`aggrega.ai/cluster-domain`, `aggrega.ai/ingress-class`,
`aggrega.ai/service-mesh`, `aggrega.ai/pod-security-standard`,
`aggrega.ai/iam-role`, `aggrega.ai/chart-version`, `aggrega.ai/stack-name` and `aggrega.ai/tf-backend`.

Setting one of these on a Release or in an Aggregate has **no effect on rendered output**. No
provider reads them, and no default is applied on their behalf — in
particular, no DNS suffix is applied for `aggrega.ai/cluster-domain`, so a Recipe
that needs a cluster domain must supply it as an ordinary value rather than rely
on this annotation. A Recipe author who needs one of these behaviours
expresses it as a Recipe value or a component `infra` field.

**No provider declares these.** A provider's `wellKnownAnnotations` lists
only what it reads, so none of them appears there — a reader opening the
helm, helm-chart, compose, cloudformation or arm Plugin sees the keys that work and
nothing else. That is the point of the narrow declaration: a declared key is a
working key, and the scope beside it says on which path.

Two of the reserved names sit close to live keys and are not
interchangeable with them. `aggrega.ai/region` and `aggrega.ai/account-id` name a
region and an account at placement scope and reach no provider; the keys the
`cloudformation` provider reads are the cloud-namespaced `aggrega.ai/aws-region`
and `aggrega.ai/aws-account` in Category 6. When you mean the CloudFormation
cross-stack placement context, author the `aws-` form — the unprefixed pair is
held against collision, not wired to anything. Two further reserved names are
covered by other surfaces rather than by an annotation:
`aggrega.ai/stack-name` is reserved, while the stack name a `cloudformation`
boundary renders into is derived deterministically from the release and
boundary identity; and a workload's cloud identity role is supplied as an
ordinary operator-set field on the Feature that emits the binding, not through
`aggrega.ai/iam-role`.

The names remain reserved, and remain listed *here*, because the `aggrega.ai/`
prefix is reserved: an enterprise catalog must not reuse one of these keys for its
own meaning, because the platform holds the key for a meaning of its own. This
matrix and the reserved-prefix set the publishing lint checks are together the
reservation register, and the two are held to the same set of names by a check
that reads both and fails when they diverge. Authoring one of them
therefore neither fails validation nor trips the "do not use the bare
`aggrega.ai/` prefix" rule — it simply has no effect.

The umbrella chart version a `helm-chart` boundary emits is always
`0.1.0`; it is a fixed value rather than an `aggrega.ai/chart-version` default.

> Note: Manifest `features.annotations` bindings using the `aggrega.ai/`
> prefix are rejected at load time; the prefix is reserved exclusively
> for the provider well-known annotations documented in this chapter.
> Authors of annotation-driven Feature bindings use `feature.aggrega.ai/`
> for standard-library shortcuts or a custom domain for enterprise
> shortcuts.
>
> Note: explicit `null` on a Release annotation removes the inherited
> binding from the overriding boundary or component (annotation-driven
> Feature opt-out). Sibling components in the same boundary that did
> not opt out retain the inherited binding; absent keys continue to
> inherit from the parent cascade as normal.

## Catalog-authored annotations the compiler reads

Everything above is a *provider* annotation: authored on the Release or declared in the Aggregate, passed through by the compiler as an opaque string, read by a provider. A second, much smaller vocabulary runs the other way — authored by the Architect on a **catalog entity's own** `metadata.annotations`, read by the **compiler**, and never seen by a provider. Invariant 1 above is about the provider vocabulary and does not extend to these; the compiler reads exactly the keys listed here and no others.

These keys sit under a `<scope>.aggrega.ai/` sub-prefix, not the bare `aggrega.ai/` prefix, so they are outside the reservation register the matrix above carries and outside the reserved-prefix rule the publishing lint applies to bare-prefix keys.

| Annotation | Authored on | Read by | Purpose |
| --- | --- | --- | --- |
| `features.aggrega.ai/requiredType.<label>` | Component `metadata.annotations` | the compiler, over the finalised graph | Declares a **presence mandate**: every instance of this Component must carry at least one attachment whose type equals the annotation's value. `<label>` is an author-chosen suffix that names the requirement in the diagnostic; it is not a slot name and nothing dereferences it. Repeat the key with different labels to declare several mandates. |

The mandate is satisfied by an attachment at any scope — a component-level or subsystem-level `features:` block, a Release boundary-level or component-level block, or annotation-driven expansion — because it tests the instance's final attachment set rather than where each attachment came from. An unmet mandate halts the build naming the label and the required type; a value that is not a Feature type URI, or a key with no label after the prefix, halts with a distinct malformed-declaration diagnostic. Full authoring treatment, and how a mandate differs from a `featuresSchema` slot, is at [`entities/component.md`](../entities/component.md) "Presence mandates".

## Provenance labels emitted by providers

The annotations above flow *into* the build — the Release or the Aggregate authors them, providers consume them. Providers also emit a parallel set of labels *out of* the build, attaching them to the rendered output so downstream tooling can attribute runtime resources back to the catalog content that produced them. These provenance labels are not authored on the Release; they are derived from the build's own state (Recipe identity, boundary path, aggregate name, environment, sync wave, compiler version) and emitted by the provider at render time.

The set the providers emit, attached to every Kubernetes manifest the helm provider renders, to every `$import:`-loaded artifact the helm-chart provider adds to a sub-chart, and to every emitted service by compose — a helm-chart sub-chart's own templates are copied as their author wrote them, so they carry whatever that author wrote:

| Label | Source | Emission |
| --- | --- | --- |
| `app.kubernetes.io/name` | Node ID (or, for a resource a FeatureRecipe emits, the identifier derived for that attachment — see below) | helm and helm-chart only — Kubernetes-standard label, not emitted on compose services |
| `aggrega.ai/component-id` | Node ID (or, for a resource a FeatureRecipe emits, the identifier derived for that attachment — see below) | All three providers |
| `aggrega.ai/recipe-uri` | `<recipe-name>:<recipe-version>` of the producing Recipe (or producing FeatureRecipe for FR-emitted resources) | All three providers, when the producing entity has both name and version set; an annotation on helm and helm-chart |
| `aggrega.ai/boundary-path` | Boundary path the component was routed into | All three providers, when the boundary path is non-empty; an annotation on helm and helm-chart |
| `aggrega.ai/aggregate-name` | Aggregate `metadata.name` | All three providers, when set |
| `aggrega.ai/compiler-version` | Compiler version stamped at build time | All three providers, when set |
| `aggrega.ai/provider` | The provider that rendered the resource | All three providers |
| `aggrega.ai/provider-version` | The version of that provider | All three providers |
| `aggrega.ai/environment` | Release `metadata.environment` | All three providers — every Release declares it |
| `aggrega.ai/sync-wave` | Per-boundary `syncWave` integer | All three providers, when non-zero; an annotation on helm and helm-chart |

The `aggrega.ai/aggregate-name`, `aggrega.ai/environment`, `aggrega.ai/compiler-version`, `aggrega.ai/provider` and `aggrega.ai/provider-version` values come from strings the build does not hold to the Kubernetes label-value rules — an Aggregate named `imported/flow`, an environment named `eu/prod`, the `(devel)` version of a development build. On helm and helm-chart each of these labels carries its value as written when the value is already a valid label value: letters, digits, `-`, `_` and `.`, a letter or digit at both ends, at most 63 characters. Otherwise the label carries the value rewritten into that form — every other character becomes `-`, runs of `-` collapse to one, the ends are trimmed to a letter or digit, and the result is cut to at most 63 characters — and the verbatim value is added as an annotation under the same key. An Aggregate named `imported/flow` is therefore labelled `aggrega.ai/aggregate-name: imported-flow` and annotated `aggrega.ai/aggregate-name: imported/flow`; a value with no character a label keeps is carried by the annotation alone. A selector matches the label value as it appears in the rendered output, and tooling that needs the exact name reads the annotation when one is present. Compose, whose label values are unconstrained, carries the verbatim value as the label.

### Per-provider emission notes

- **`helm`** — labels land in `metadata.labels` on every rendered Kubernetes resource (Deployment, Service, PVC, etc.), and the keys a label value cannot carry — `aggrega.ai/recipe-uri`, `aggrega.ai/boundary-path`, `aggrega.ai/sync-wave`, and the verbatim value of any label rewritten as described above — in `metadata.annotations`. The sourced-mode (Helm SDK render with post-render label injection), synthesized-mode (workload synthesis) and `artifacts:` paths produce the same set.
- **`helm-chart`** — the same labels and annotations land on each `$import:`-loaded artifact the provider adds to a sub-chart's `templates/`. The source chart's own templates, and an inline-content artifact placed at the sub-chart root, carry none of them — see [helm-chart.md](helm-chart.md).
- **`compose`** — labels land in `services.<name>.labels` on every emitted compose service. Sourced-mode (post-merge label injection on the merged base + valuesMapping document) and synthesized-mode (workload synthesis directly setting the service's labels block) both produce the same set. The Kubernetes-specific `app.kubernetes.io/name` is omitted from compose output.

For resources a FeatureRecipe emits, the `aggrega.ai/component-id` value is built from the attachment rather than from the host component's name — for every way a FeatureRecipe can deliver those resources, so an attachment's resources are never indistinguishable by label from the host component's own. Whether that identity is also what those resources are **named** after depends on the delivery: a workload Aggrega synthesizes is named after the identity, while a chart or fragment the attachment's author supplied keeps the host component's Helm release name and output-file prefix, because the author's own templates render against that name. How the value is composed — the two openings, the parts and their `--` join, how a character a label cannot carry is written out, how a value too long for its target is shortened, and which names it is and is not the basis for — is provider-independent, so it is stated once at [`vocabulary/labels-and-annotations.md`](../vocabulary/labels-and-annotations.md) "Provenance labels emitted on rendered output" rather than repeated here. This page owns the other half: where on each provider's rendered output the labels land.

The `aggrega.ai/recipe-uri` resolves to the FeatureRecipe's own `name:version`, not the consuming Recipe's identity — downstream tooling reading the label to identify the producing entity gets the correct provenance for both component-emitted and FR-emitted output.

## Sync-wave annotations

The `aggrega.ai/sync-wave` key above is paired with a sync-wave annotation that downstream tooling reads to order what it applies. On compose the key is a label, which exposes the wave value for selector queries; on helm and helm-chart it is an annotation, and the paired annotation surfaces the value where each tool conventionally reads it.

| Annotation | Emission | Consumed by |
| --- | --- | --- |
| `argocd.argoproj.io/sync-wave` | helm, on every Kubernetes resource it renders, and helm-chart, on each `$import:`-loaded artifact — where `syncWave` is non-zero on the contributing boundary | ArgoCD's sync-wave ordering |
| `helm.sh/hook-weight` | helm only, on chart-templated manifests that already carry a `helm.sh/hook` annotation when `syncWave` is non-zero | Helm's hook-weight ordering within a hook phase |

### `helm.sh/hook-weight` emission is path-dependent

A subtlety worth flagging for chart authors: `helm.sh/hook-weight` is emitted only on manifests rendered through the chart-templating path — the chart's `templates/` directory rendered via the Helm SDK. Manifests produced through the artifacts path — on the helm provider every entry of the Recipe's `artifacts:` block, inline content or `$import:`-loaded, and on helm-chart an `$import:`-loaded entry — carry the `argocd.argoproj.io/sync-wave` annotation and the full provenance label set, but they do **not** receive `helm.sh/hook-weight` — even when the artifact carries a `helm.sh/hook` annotation.

The distinction is structural: `helm.sh/hook` and `helm.sh/hook-weight` are Helm-runtime ordering primitives that apply to chart-templated hook resources. Recipe-author artifacts are extra resources declared at the Recipe layer; they do not participate in Helm's hook lifecycle by default.

If you need Helm hook-weight ordering on a hook resource, author the resource as a chart template under the `source:` directory of a Recipe the helm provider renders, rather than as an `artifacts:` entry; a helm-chart sub-chart's templates are copied as written and receive neither annotation. The chart template will receive both `argocd.argoproj.io/sync-wave` and `helm.sh/hook-weight` matching the contributing boundary's `syncWave` value.

## Authoring examples

Boundary-level placement and registry configuration:

```yaml
# release.yaml
spec:
  boundaries:
    production:
      annotations:
        aggrega.ai/namespace: prod-east
        aggrega.ai/image-registry: registry.corp.com
        aggrega.ai/image-pull-secret: corp-registry-creds
      components:
        api: {}
        worker: {}
```

Per-component override (component wins over boundary on the same annotation key):

```yaml
# release.yaml
spec:
  boundaries:
    production:
      annotations:
        aggrega.ai/namespace: prod-east
      components:
        api: {}
        legacy-thing:
          annotations:
            aggrega.ai/namespace: legacy-east   # override — this component deploys elsewhere
```

## Aggregate-side annotation cascade

Annotations also live on the Aggregate authoring surface — at the subsystem scope (`spec.subsystems.<name>.annotations`) and at the component-instance scope (`spec.subsystems.<name>.components.<name>.annotations` or `spec.components.<name>.annotations` for top-level components). The Aggregate-side cascade carries Developer-authored annotations down through the subsystem tree to contained components.

### The cascade rule

A subsystem-level annotation propagates to every nested subsystem and every contained component in the subsystem's subtree. Closer-level annotations override outer-level annotations at per-key granularity: a component-level annotation overrides any inherited subsystem-level annotation for the same key without affecting sibling keys or sibling components.

An annotation key at a scope is in one of three states:

- **Absent key** — the scope declares no value for this annotation. Nested subsystems and contained components inherit any binding from an ancestor scope.
- **A string value** — the scope declares a value. Nested subsystems and contained components inherit this value unless they declare their own value or opt out.
- **Explicit YAML `null`** — the scope removes any inherited binding for this key from its subtree. Sibling components and siblings subsystems retain their independent inheritance; only the opting-out scope's subtree loses the binding.

```yaml
spec:
  subsystems:
    data:
      annotations:
        feature.myco/db-pool: "shared-pool"   # propagates to api and worker
      components:
        api:
          # inherits feature.myco/db-pool: "shared-pool"
        worker:
          annotations:
            feature.myco/db-pool: null         # opts out for this component only
        special:
          annotations:
            feature.myco/db-pool: "vip-pool"   # closer-level override
```

### Provider annotations declared in the Aggregate

The keys in the matrix above cascade through the Aggregate too, and a provider applies what the cascade leaves on each component. A subsystem's `aggrega.ai/namespace` places every component beneath it; a component instance's own value places that component instead. A module the Aggregate imports carries its own cascade: its subsystems and component instances reach the module's own components, and nothing the importing Aggregate declares reaches into a module.

The Release sits above the Aggregate on every key. Where the Release sets a key for a component — on its boundary or on the component's own entry — the Release's value is applied; where it sets none, the Aggregate's is. The two sides layer key by key, so a Release that sets only `aggrega.ai/namespace` leaves an `aggrega.ai/image-registry` the Aggregate declared in force.

An explicit `null` in the Release withdraws only the Release's own value. A component entry writing `aggrega.ai/namespace: null` removes the namespace its Release boundary would have handed it, and the component then takes the value its Aggregate declares — or none, where the Aggregate declares none too. A Release cannot remove a value the Aggregate declares; it can only set one of its own over it.

```yaml
# Aggregate
spec:
  subsystems:
    billing:
      annotations:
        aggrega.ai/namespace: billing                # api and worker render into billing
      components:
        api:
          type: core/server:1.0.0
        worker:
          type: core/server:1.0.0
          annotations:
            aggrega.ai/namespace: billing-batch     # worker renders into billing-batch
```

```yaml
# Release
spec:
  boundaries:
    production:
      components:
        api:
          annotations:
            aggrega.ai/namespace: prod-billing      # the Release's value wins: api renders into prod-billing
        worker: {}
```

`aggrega.ai/chart-name` is the one key outside this reach: it names an umbrella chart assembled from several components, so it is read from the Release boundaries contributing to that chart, never from a component's annotations.

A Recipe or FeatureRecipe template reads the annotation buckets by name — `.context.annotations.aggregate`, `.context.annotations.release` and `.context.annotations.catalog` each hold what that side wrote — so a template that reads a placement key from one bucket sees that side's value only.

### The side-vs-pillar partition

The Aggregate-as-Authoring-Surface invariant restricts Aggregate-side annotations to the values pillar. A Manifest annotation binding declares routing paths under either `maps.infra` (Release-side routing) or `maps.values` (Aggregate-side routing); an Aggregate-side annotation whose binding declares only `maps.infra` paths halts the build with a clear diagnostic naming the annotation key, the routed pillar, and the authoring side. The symmetric rule applies to the Release side: Release-side annotations may only route through `maps.infra`; a Release-side annotation against a values-only binding fires the parallel error. Each diagnostic is filed under the domain of the document the annotation value was authored in — `[DEVELOPER_ERROR]` from an Aggregate, `[OPS_ERROR]` from a Release — so the head names the surface to open.

Bindings that declare paths in both pillars route the side-compatible subset on each pass: an Aggregate-side annotation fires the values-pillar paths only, and a Release-side annotation fires the infra-pillar paths only. Cross-side composition — values from the Aggregate, infra from the Release — produces one Feature attachment per (Component, Feature) pair with both pillars populated and per-leaf provenance recording which side contributed each leaf.

### Authoring example — subsystem annotation routes to values

```yaml
# Manifest binding
spec:
  mappings:
    features:
      type:
        core/db-pool: db-pool-helm:1.0.0
      annotations:
        feature.myco/db-pool:
          feature: core/db-pool:1.0.0
          maps:
            values:
              - pool                            # routes to values.pool
```

```yaml
# Aggregate
spec:
  subsystems:
    data:
      annotations:
        feature.myco/db-pool: "shared-pool"
      components:
        api:
          type: core/server:1.0.0
        worker:
          type: core/server:1.0.0
```

After annotation expansion, both `api` and `worker` carry a synthetic `feature.myco/db-pool` Feature attachment whose `values.pool` field reads `"shared-pool"`. The build graph (`aggrega validate --release <release> --ir-graph`) records each leaf with `origin: annotation`, `side: aggregate` and `annotation_source: aggregate.yaml:subsystems.data.annotations.feature.myco/db-pool`.

## Structured annotation values

A Feature with multiple configurable fields invites a single annotation key that carries values for several of them at once. The structured annotation form lets one key route to multiple binding paths in one declaration:

```yaml
# Aggregate Subsystem — Developer's intent for db-pool (values-pillar subkeys)
subsystems:
  data:
    annotations:
      feature.myco/db-pool:
        db_name: "prod-db"
        read_replicas: 5
```

```yaml
# Release Boundary — Operator's sizing for db-pool (infra-pillar subkeys)
boundaries:
  prod:
    annotations:
      feature.myco/db-pool:
        pool_size: 20
        max_connections: 100
```

The Manifest binding declares all four subkeys' routing in pillar-grouped `maps:` lists:

```yaml
# Manifest
spec:
  mappings:
    features:
      annotations:
        feature.myco/db-pool:
          feature: core/db-pool:1.0.0
          maps:
            values:
              - db_name
              - read_replicas
            infra:
              - pool_size
              - max_connections
```

The annotation value's shape is one of three forms:

- **Scalar string** — a single value. The binding must declare exactly one path total; the scalar routes to that path.
- **Structured object** — a map of subkey to subvalue. Each subkey's path must appear in the binding's `maps.infra` or `maps.values` list; the subvalue routes to the named Feature schema field at the declared pillar.
- **Explicit YAML `null`** — opts out of the inherited binding wholesale for this cascade scope.

Each subkey within a structured value resolves against the binding's `maps` list independently. A subkey absent from both `maps.infra` and `maps.values` halts the build with a clear error naming the offending subkey and the declared paths.

### Cascade merge for structured values

Structured annotations cascade with per-subkey deep merge. A child cascade scope's annotation merges with the parent's annotation per subkey; closer-level overrides parent at subkey granularity:

```yaml
subsystems:
  data:
    annotations:
      feature.myco/db-pool:
        db_name: "data-default"
        read_replicas: 3
    components:
      api:
        annotations:
          feature.myco/db-pool:
            db_name: "api-override"     # overrides parent at this subkey only
            # read_replicas not listed → inherits 3 from parent
      analytics:
        annotations:
          feature.myco/db-pool:
            read_replicas: null         # per-subkey opt-out: removes inherited subkey
            # db_name not listed → inherits "data-default" from parent
```

Effective annotations after the cascade:

- Component `api`: `{ db_name: "api-override", read_replicas: 3 }`
- Component `analytics`: `{ db_name: "data-default" }` — `read_replicas` opted out at this scope

A child cascade level whose value is a scalar (against a structured parent) replaces wholesale rather than merging. Shape mismatches between cascade levels resolve in favour of the closer-level value; the compiler does not warn on shape mismatch.

### Whole-value null vs per-subkey null

The cascade carries two opt-out mechanisms at different granularities:

```yaml
# Whole-value null — opts out wholesale at this scope
components:
  api:
    annotations:
      feature.myco/db-pool: null
```

The entire annotation binding is suppressed at this component; no synthetic Feature attachment synthesizes from this annotation key at this scope. Sibling components retain their inherited binding.

```yaml
# Per-subkey null — opts out just one subkey
components:
  api:
    annotations:
      feature.myco/db-pool:
        db_name: "api-db"
        read_replicas: null
```

The annotation continues to contribute at this scope, but the `read_replicas` subkey is suppressed. Other subkeys (declared at this scope or inherited from parent cascade levels) stand.

Authoring guidance: use whole-value null to disable an annotation-driven Feature attachment at a scope. Use per-subkey null when you want to keep most of an annotation's contribution but suppress one or more specific fields.

### Side-vs-pillar partition per subkey

The Aggregate-as-Authoring-Surface invariant applies per subkey when an annotation value is structured. Each subkey's pillar (per the binding's `maps` declaration) must be compatible with the authoring side:

- Aggregate-side annotation may carry only subkeys routing to `maps.values`.
- Release-side annotation may carry only subkeys routing to `maps.infra`.

A subkey routing to an incompatible pillar halts the build with a clear error citing the specific subkey and pillar. The error chain collects all incompatible subkeys per annotation before halting — operators see every problem per build cycle rather than fix-rebuild-fix-rebuild cycling.

### Per-subkey type validation

Each subkey's runtime value is validated against the target Feature's `spec.schema` declared type at the routed pillar. The supported declared types are `string`, `integer`, `number`, `boolean`, `object`, `array`, `null`. A subvalue whose YAML type does not match the schema's declared type halts the build with a clear error naming the subkey, the actual type, and the declared type.

Type matching is strict — no coercion. A string `"20"` against an integer-typed schema field halts; authors declare types correctly on the Feature schema or use scalar annotations that pass through as strings.

**Authoring lever for strict validation.** Properties without a declared `type` in the Feature's `spec.schema` accept any runtime value shape including nested maps. When the schema does not declare a constraint, the build does not invent one. Authors who want strict per-subkey type validation declare `type` on every property in `spec.schema`. The FeatureRecipe rendering layer downstream handles whatever shape the annotation contribution carries.

### Cross-side composition

When both an Aggregate-side annotation (values subkeys) and a Release-side annotation (infra subkeys) target the same Feature attachment on the same Component, the build merges the contributions into a single Feature attachment with both pillars populated. Per-leaf provenance records each subkey's source — the synthesized attachment carries `values.db_name` attributed to the Aggregate authoring site and `infra.pool_size` attributed to the Release authoring site.

The cross-side composition pattern is the canonical authoring shape for Features with mixed Developer-intent and Operator-sizing fields: the Aggregate declares the cognitive choices (which database, how many replicas at the application level); the Release declares the physical sizing (how big the pool, how many connections at the infrastructure level). One Manifest binding ties them together with a single set of `maps` declarations.

## Related references

- [Provider architecture](architecture.md) — the provider-plugin architecture and the provider-rendering Plugin's role.
- [../entities/release.md](../entities/release.md) — the Release authoring surface where boundary and component annotations live.
- [../entities/aggregate.md](../entities/aggregate.md) — the Aggregate authoring surface where subsystem and component-level annotations live.
- [../entities/manifest.md](../entities/manifest.md) — the Manifest's `mappings.features.annotations` map where annotation bindings declare their `maps:` routing.
- [../../architecture/11-governance-and-compliance.md](../../architecture/11-governance-and-compliance.md) — the compile-time provenance stamping story that complements author-controlled annotations.
