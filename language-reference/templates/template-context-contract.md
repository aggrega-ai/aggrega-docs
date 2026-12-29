# Template Context Contract

This page documents the runtime view the compiler injects into Recipe and FeatureRecipe Go templates: the shape of the template context, the per-field availability across the compilation pipeline, and the canonical contract advanced authors need when writing templates that consume cross-component state. Per-template-site availability (which fields are present at which evaluation site) lives at [expansion-matrix.md](expansion-matrix.md); this page documents the field shapes and their semantics.

## Overview

The compiler assembles a template context per node during rendering and injects it into every Go template the renderer evaluates for that node. The context is in-memory only — it never persists to disk and never crosses the Wasm ABI as a single payload. Each template site receives a view of the same context object; some fields are populated late (`.workload` arrives at workload synthesis; `.source` at source resolution; `.steps` is populated by `pipeline:` execution as each step completes, see [Status of the Language → Compilation pipeline phases](../10-status.md#compilation-pipeline-phases)).

The schema for the runtime shape is `template-context-v1beta1.schema.json` (shipped with the Aggrega schema distribution).

## Top-level fields

The top-level fields live at the root of the template context — accessed as `.field` from inside a template.

- **`.values` (map).** Developer-authored cognitive payload from the Aggregate. Per-component values flow through to the rendered Recipe at this field. Validated by the Catalog's `schema:` (the Component's or Feature's JSON Schema 2020-12 declaration) at resolution. When a field's authored zero / empty / false is semantically distinct from the field being absent, use `optional` (see [`sprig-functions.md`](sprig-functions.md#optional--presence-aware-fallback)) rather than `default`.
- **`.infra` (map).** Ops-authored physical sizing from the Release. Validated by the Catalog's `schema:` (the Component's or Feature's JSON Schema 2020-12 declaration) at resolution. The same `optional`-vs-`default` guidance as for `.values` applies — prefer `optional` when an authored zero or false is a legitimate intent (scale-to-zero, no-retries, feature-flag-off).
- **`.locals` (string-valued map).** Recipe-private state — names declared in the Recipe's `locals:` block, resolved in the locals preamble and published onto this pillar at source resolution. Entries resolve in author order and an entry may read a sibling defined above it, so order is load-bearing wherever one entry reads another. Accessible only within the Recipe's own templates; never exposed to callers.
- **`.provides` (string-valued map).** The Recipe's public output strings — the contract callers' `inject:` blocks resolve `from:` references against. Populated at provides evaluation.
- **`.features` (map of attachments).** Iterates the Features attached to this Component (Aggregate-level + subsystem-level + Release-level + Manifest-annotation-driven, per the 5-Tier Onion Model), keyed by the instance name the author gave the attachment. Every entry carries the same fields — see [the attachment shape](#the-attachment-shape) below. An attachment written on one of the Component's connections is not among them: it is read under that connection, at [`.context.uses.<alias>.features.<slot>`](#a-connections-attachments--contextusesaliasfeatures), so a template ranging `.features` meets only the Component's own attachments.
- **`.metadata` (struct).** Release identity for deterministic naming: `release_name`, `release_version`, `environment`, `aggregate_name`. Populated for every render; values originate in the Release's `metadata:` block.
- **`.source`.** The Recipe's `source:`, resolved by the source-resolution template evaluation. `nil` for sourceless Recipes; `nil` before source resolution runs. On a FeatureRecipe's templates it is that FeatureRecipe's own `source:`, never the host component's — see [Attachment FeatureRecipe surface](#attachment-featurerecipe-surface).
- **`.workload`.** The parsed Workload object, populated once the rendered `workload:` document has been decoded and has passed the validation that gates it: the Workload schema, the Component's `featuresSchema` for every attachment its containers declare, and the resolvability of what each attachment references. `nil` for non-synthesized Recipes; `nil` before workload synthesis runs.
- **`.steps` (map of step outputs).** Populated by `pipeline:` execution as Wasm plugins run, exposing a completed step's returned outputs to subsequent steps via `.steps.<id>.outputs`. A step reads a preceding step's outputs from its own `with` template; a step's `outputs` become visible only to steps declared after it. Empty when the node declares no pipeline, and before the node's first step completes.

A top-level field that holds nothing for this node — `.workload` on a Recipe that synthesizes none, `.source` on a sourceless Recipe, `.features` on a Component with no attachments — reads as empty in a value template, exactly as an unset key under `.values` does: `{{ .workload }}` renders nothing, a `default` over it supplies its fallback, and an `if` or `with` over it takes its false branch. A `range` over it iterates nothing. A read beneath it — `{{ .workload.containers }}` — still halts, because there is nothing to descend into. And a template that both prints such a field where it always runs — outside every `if`, `with` and `range` — and ranges it halts naming the field, as it does for any path holding nothing that is read both ways, because no one value prints as nothing and iterates as nothing: see [A template reads and iterates a path that holds nothing](../errors/fatal-halts.md#a-template-reads-and-iterates-a-path-that-holds-nothing).

## The attachment shape

`.features.<name>` and `.features.<slot>` are the same shape — one attachment, read one way:

- **`.type` (string).** The attached Feature's catalog URI.
- **`.resolved_version` (string).** The attached Feature's version after Manifest resolution — the version actually bound for this build, rather than a pin restated on the consuming side. Mirrors `.context.uses.<alias>.resolved_version`. Empty when the attachment's `type` resolves to no catalog entity.
- **`.labels` (string-valued map).** The attached Feature's catalog labels, carried verbatim in the order the Feature declares them — nothing is filtered, renamed or prefix-stripped, so a template reads exactly what the Feature's author wrote. Mirrors `.context.uses.<alias>.labels`. Absent when the Feature declares no labels, and when the attachment's `type` resolves to no catalog entity.
- **`.values` (map).** The attachment's own developer-intent pillar, authored on the attachment declaration in the Aggregate. Distinct from the host component's top-level `.values`.
- **`.infra` (map).** The attachment's own operational-sizing pillar, authored on the attachment declaration in the Release. Distinct from the host component's top-level `.infra`.
- **`.provides` (string-valued map).** The resolved public contract of the FeatureRecipe bound to this attachment — the emitted resource's name, its data key, a cloud identity, and any additional keys the FeatureRecipe publishes. Read as `.features.<name>.provides.<key>`, mirroring `.context.uses.<alias>.provides`: the consumer reads what the producer published instead of re-deriving it. An attachment whose bound FeatureRecipe publishes nothing carries no `provides` key at all rather than an empty map, so guard before addressing an individual key.

`.provides` is what makes an attachment consumable rather than merely present. A Feature that declares a `schema.provides` contract has that contract enforced against the FeatureRecipe realizing it — the FeatureRecipe must publish every declared key — and the consumer reads the result here. So an identity Feature that emits a ServiceAccount and publishes its name lets the consuming Recipe bind to it:

```yaml
workload: |
  serviceAccount: "{{ .features.identity.provides.name }}"
```

The emitted name is stated once, by the producer, and consumed — never restated on the consuming side where the two could disagree. The [`workload-identity-binding`](../examples/workload-identity-binding/README.md) example renders this end-to-end.

`.labels` is what lets a template adapt to *what* an attachment is without matching on its name or parsing its URI. The compiler reads none of them — it carries the strings, and the template author decides what they mean.

A Feature that declares no labels carries no `.labels` at all rather than an empty map, so guard before addressing an individual label — reaching through a key that is not there halts the build. Read a label the Feature may not declare through `optional`, because `index` halts naming the key when the map does not hold it:

```yaml
{{ if .features.db.labels }}
{{ if eq (optional .features.db.labels "feature.aggrega.ai/kind" "") "secret" }}...{{ end }}
{{ end }}
```

Because the labels arrive verbatim, a catalog author's own namespace reaches the template unchanged, and a Recipe reads the same key the Feature declares.

## The `.context` block

`.context` is the compiler-assembled execution context for a single node — the identity, topology, and delivery-pipe data the renderer threads through every template site. Its fields:

- **`.context.instance_id` (string).** The node's identity **as a name** — the value the build itself uses to name and label what it emits, so a template composing a resource name or an in-cluster address from it predicts the name the build actually produces. It is the name you wrote for a node your own Aggregate declares. For a node an imported Aggregate contributes it is the flattened identity with the module separator written out (`data-layer.main-db` becomes `data-layer-zdmain-db`), because a dot is not a character a resource name can hold and, inside a cluster address, it separates a service from its namespace. The dotted form is what your documents and the build's diagnostics use to address that node; see [Naming conventions](../02-naming-conventions.md).
- **`.context.rendered_name` (string).** The name the node's provider gives the resources it renders for the node — from source you supplied, such as the release name a chart reads, and from a workload it synthesizes where it names that workload's resources after a name of its own, as `helm` does with the same release name. Present only where that provider derives one. On a Feature attachment's templates it is the host component's name, as `.context.instance_id` there is the host's identity; see [Naming a Rendered Resource](rendered-resource-names.md).
- **`.context.labels` (string-valued map).** Catalog-authored labels plus any `label-transform` additions made at topology construction.
- **`.context.annotations` (three buckets, see below).** Cascaded annotations grouped by origin.
- **`.context.inject` (map of mechanisms, see below).** The pre-hydrated, intercepted delivery pipe — the standard surface Recipe templates read for cross-component values.
- **`.context.uses` (map of connections, see below).** The JOIN projection over outbound topological edges.
- **`.context.self_inject` (map of mechanisms, see below).** For each name the developer wrote in the component's own `inject:` block, the own provides key that entry delivers or the one own value its template reads.
- **`.context.used_by` (list, see below).** The components whose `uses` entries point at this one. Read by a FeatureRecipe attached to the component, on the templates that produce the attachment's own resources; empty everywhere else.
- **`.context.render_facts` (map of lists, see below).** What the component's provider reported about the output it rendered, keyed by fact name. Read by a FeatureRecipe attached to the component, on every one of its templates that runs after the component has rendered; absent everywhere else.
- **`.context.components` (map, [see below](#the-recipes-components--contextcomponents)).** The components the Recipe declares under `components:`. Read by a FeatureRecipe attached to the component, where `.context.render_facts` is; absent where the Recipe declares none.

### `.context.annotations` — three buckets

Annotations cascade into three buckets keyed by origin:

- **`.context.annotations.release`** — Release boundary annotations (Domain 4). Used to govern physical realities; renderers route these into `infra:` fields where appropriate. The `aggrega.ai/*` well-known annotations live in this bucket.
- **`.context.annotations.catalog`** — Component-metadata annotations from Domain 2. Immutable intrinsic traits authored by the Architect; primarily consumed by Wasm policy plugins.
- **`.context.annotations.aggregate`** — Aggregate subsystem annotations from Domain 1. Cognitive metadata; renderers route these into `values:` payloads where appropriate.

Each bucket is a flat string-to-string map. Per the architecture's separation rules, the buckets are intended for distinct uses; the engine does not enforce the separation, so authoring discipline keeps the buckets aligned with their intended semantics. See [chapter 6 §2 Flow 5](../../architecture/06-data-taxonomy-and-composition.md) for the cascading-annotation design.

### `.context.inject` — the delivery pipe

The pipe is the compiler's pre-resolved delivery map. By the time a Recipe template runs at base rendering, every inject source (developer-authored self-inject literals, self-inject `from:` references resolved against own `provides`, cross-component `uses[].inject` references resolved against target `provides`, FeatureRecipe `injectMapping` interceptions) has been resolved into a final string value and merged into this map.

Fields:

- **`.context.inject.env`** — string-valued map of environment-variable-name → resolved value.
- **`.context.inject.file`** — string-valued map of file-path → resolved value.
- **`.context.inject.arg`** — string-valued map of arg-flag → resolved value.
- **`.context.inject.all`** — string-valued map combining `env`/`file`/`arg`/custom mechanisms into one flat dictionary; useful for whole-pipe serialization (`{{ toJson .context.inject.all }}`).

A mechanism is in the pipe only when something delivers through it. A template reading one that nothing delivers — `.context.inject.file` with no file delivery — reads it as empty, as a value template reads any absent key, and a `range` over it renders nothing; that read supplies the empty value for the whole template, so a `{{ toJson .context.inject }}` in the same template shows `"file": ""`. `hasKey .context.inject "file"` tells whether anything delivers through it.
- **Custom mechanisms** (e.g., `ssm_param`) — readable under their own field name, `.context.inject.<mechanism>.<key>`, exactly as the core three are. A custom mechanism's values reach the pipe from component-level self-inject, from a `uses[].inject` edge, from a Feature attachment's `inject:` mapping, and from a FeatureRecipe's `injectMapping` output. For component-level self-inject the Component's `spec.inject` allowlist must name the mechanism, and a mechanism the allowlist does not name halts the build. A custom mechanism's entries also appear in `.context.inject.all` alongside the core three. A custom mechanism may take any name except `all`: that name is the merged view itself, so a mechanism of that name could never be read on its own. An inject block naming a mechanism `all`, and a Component or Feature allowlist (`spec.inject`, a socket's `inject`) listing it, halt the build as the document loads, and the refusal explains that the name belongs to this merged view. Names are case-sensitive, so `ALL` is an ordinary custom mechanism.

The pipe is the post-interception state — FeatureRecipe `injectMapping` blocks have already deep-merged their overrides over this pipe during inject mapping, by the time Recipe templates read it. A mapping may replace a key the component's own `inject:` block, one of its connections' `inject:` blocks or its own attachment's `inject:` block delivered; a key two attached Features both deliver, through their `inject:` blocks or their mappings, halts the build instead of reaching this pipe with one of the two values. A Feature attached to a Release boundary reaches the component the same way, through its FeatureRecipe's `injectMapping`, which runs in the component's own context whatever the FeatureRecipe's `executionScope` — the compose bridge's rewrite of a consumer's host variable is one such mapping, held to the same rule.

### `.context.self_inject` — which own value each of the developer's names delivers

Where a Component declares `spec.inject`, the developer may write an `inject:` block on the component itself and choose the names the component's own values and provides are delivered under. `.context.inject` holds what those entries resolved to and `.inject_raw` holds them as written; `.context.self_inject` says, for each one, the component's own provides key it delivers or the one own value its template reads. It has the shape a connection's [`.context.uses.<alias>.inject`](#contextuses--join-projection) has — mechanism, then the developer's name, then a key — with the key naming one of the component's own provides or values:

- **`provides.<key>`** — an entry written with `from: <key>`, delivering one of the component's own provides.
- **`values.<key>`** — an entry whose `value:` template reads exactly one of the component's own values and nothing else, `<key>` being that value's top-level key. Text or functions around the read do not matter, and neither does how deeply the template reads into the value: `'{{ .values.role }}'`, `'role={{ .values.role | upper }}'` and `'{{ with .values.role }}{{ . }}{{ end }}'` all map to `values.role`, and `'{{ .values.config.port }}'`, `'{{ index .values.config "port" }}'` and `'{{ (default dict .values.config).port }}'` all map to `values.config`.
- **an empty string** — every other entry: a literal, a template reading two values, a template reading anything besides the values (`.infra`, `.metadata`, `.context`), and a template whose read of the values the text does not attribute to one top-level key — the values handed to a function by their root (`index .values "role"`), the values read whole (`toJson .values`, or a field read inside `{{ with .values }}` or through a variable bound to `.values`), or the whole context handed on (`toJson .`).

```yaml
# The developer's block on the component, in the Aggregate
inject:
  env:
    - { in: SERVICE_HOST, from: host }
    - { in: AGENT_ROLE, value: '{{"{{"}} .values.role }}' }
    - { in: MODE, value: batch }
    - { in: ROLE_AND_GOAL, value: '{{"{{"}} .values.role }}-{{"{{"}} .values.goal }}' }
  ssm_param:
    - { in: /app/goal, value: '{{"{{"}} .values.goal }}' }

# What the Recipe reads at .context.self_inject
env:
  SERVICE_HOST: provides.host
  AGENT_ROLE: values.role
  MODE: ""
  ROLE_AND_GOAL: ""
ssm_param:
  /app/goal: values.goal
```

In the Aggregate, each `value:` template opens with `{{"{{"}}` rather than `{{`, because the Aggregate's whole text is read once as a template, for parameter interpolation, before the block's own templates are evaluated; the templates quoted in the list above are shown as they read after that escape. See [Text that carries its own double braces](parameters-context.md#text-that-carries-its-own-double-braces).

This is what lets a Recipe that runs the developer's own image treat its own variable names for the component's own values as defaults — the standard-library catalog's convention, which an enterprise catalog may choose otherwise. Before delivering an own value under a name of its own, such a Recipe asks whether the developer's block already delivers that value, and skips its default when it does — so a developer who renames one value keeps every other default:

```yaml
workload: |
  containers:
    main:
      variables:
        {{- range $name, $value := .context.inject.env }}
        {{ $name }}: {{ $value | quote }}
        {{- end }}
        {{- $named := dict }}
        {{- with .context.self_inject.env }}{{ range $name, $key := . }}{{ $_ := set $named $key true }}{{ end }}{{ end }}
        {{- if not (hasKey $named "values.role") }}
        APP_ROLE: {{ .values.role | quote }}
        {{- end }}
```

`.context.self_inject` is present on every render and empty where the developer wrote no block. A mechanism appears only when the block names it, so guard a read of one the block may not name, as the `with` above does. A template meets the names sorted however it reads them, as it meets every map. The map is read from the text the developer wrote; nothing in it is a resolved value, and the compiler attaches no meaning to the names or the keys.

### `.context.uses` — JOIN projection

`.context.uses` is the compiler's enriched view of every outbound topological edge from the current node. Each map entry is keyed by the local socket alias (e.g., `databases.primary` becomes `.context.uses.primary` when the Aggregate authored `uses: { databases: { primary: { target: ... } } }`) and carries a JOIN projection of the target's resolved state plus the caller-side delivery contract:

- **`.target` (string)** — target node's instance ID.
- **`.socket` (string)** — caller-side socket name (the `usesSchema` key).
- **`.exported_component` (string)** — the [exported component](../entities/component.md#exported-components-exportedcomponents) of the target that the connection names; `.target` is then the whole component. Absent for a connection to the whole component.
- **`.provides` (string-valued map)** — target's resolved `provides:` keys (the public output strings the target Recipe exported at provides evaluation), narrowed to the exported component's keys where the connection names one.
- **`.inject` (map of mechanism → map of key → value)** — caller-side inject directives for this edge (the `inject:` block on the `uses[].inject` declaration). Mechanism keys are `env`/`file`/`arg`/custom; per-mechanism map entries are local-key → target-provides-key references.
- **`.labels` (string-valued map)** — the **target's** labels, never the consuming component's: the set the target's own `.context.labels` carries, its catalog-authored labels plus any `label-transform` additions made at topology construction.
- **`.annotations` (three buckets)** — target's `release`/`catalog`/`aggregate` annotation buckets.
- **`.component` (string)** — target's Component type URI.
- **`.resolved_version` (string)** — target's Component version after Manifest resolution.
- **`.boundary_path` (string)** — target's Release boundary path, set whether the target lives in the caller's boundary or in another.
- **`.origin_feature` (string)** — set when the edge was synthesized by a Feature attachment (e.g., a sidecar Feature contributing a `uses` edge to a credential Feature).
- **`.values` (map)** — resolved per-edge developer configuration for this connection, authored on the Aggregate's `uses` entry. Present only when the edge carries per-edge values.
- **`.infra` (map)** — resolved per-edge operator configuration for this connection, authored on the Release's `uses` entry. Present only when the edge carries per-edge infra.
- **`.origin_release` (boolean)** — `true` when the Release wired this connection rather than the Aggregate declaring it; absent for a connection the Aggregate declares.
- **`.features` (map of attachments)** — the attachments written on this connection, keyed by the slot name the socket declares; see [below](#a-connections-attachments--contextusesaliasfeatures). Present only when the connection carries one.
- **`.render_facts` (map of lists)** — what the target's renders reported about the output they emitted, keyed by fact name, in the same shape as a caller's [`.render_facts`](#the-components-that-use-this-one--contextused_by) on `.context.used_by`: every fact a list, the target's own provider calls first and then each of its Features in the order they rendered, the lists one name gets from each joined into one. Present only for a FeatureRecipe that sets [`readsTargetRenderFacts: true`](../entities/featurerecipe.md#rendering-after-the-targets--specreadstargetrenderfacts) — its attachments render once every component has rendered, so every target's render is complete — and then on every connection, empty for a target whose providers report nothing. Read only in that FeatureRecipe's `valuesMapping:`, `workload:` and `artifacts:`; absent from the component's own Recipe templates, from an `injectMapping:`, from a `pipeline:` step's `with:` and `when:`, and from every FeatureRecipe that does not set the key — a template of one that reads it halts the build before anything renders.

Both per-edge config maps are consumer-scoped: they land in the consuming node's render context only, never the target's.

A provided value is read at `.provides.<name>` — the provided names nest under `.provides` rather than sitting directly on the edge, so `.context.uses.<alias>.<name>` addresses no field and yields nothing.

**On a connection whose two ends render into different outputs, `.provides` holds stand-ins rather than the values.** Where the provider wires such a connection with a reference of its own once both outputs are assembled — a CloudFormation stack reading another stack's value, for one — each value `.context.uses.<alias>.provides` carries is a placeholder the provider later replaces, with a cross-stack reference or with the value itself, as [its own page](../providers/cloudformation.md#a-value-read-off-the-connection-rather-than-injected) describes. Such a value is to be **copied, not compared** — the same rule the value such a connection delivers on the inject pipe follows, which is a placeholder of the same kind. Write it whole, inside a larger string, or through a function that leaves it as it is, such as `quote`. A template that compares a value it reads off `.provides`, branches on it, measures it or changes it would be deciding against the placeholder, so the build halts instead, naming the template and each value it read; branch on a value of the consuming component's own. The halt covers every template that reads the connection's `.provides`, an attached FeatureRecipe's `injectMapping:` included, and a boundary-scope FeatureRecipe reading the same connections under `.boundary`. A connection whose two ends render into one output carries its values as they are.

**One alias names one connection, so the map holds an entry for every connection the component makes.** The map is keyed by alias alone, whatever socket a connection is wired into, and no two connections of one component share an alias — not on one socket and not on two, whichever document or attachment drew each. The build refuses such a pair, naming both connections and where each was written, before anything renders. A list naming one target twice is such a pair, since a list entry's alias is its target; so is a `local` connection on a `models` socket beside a `local` connection on a `databases` socket.

Recipe templates consume this projection to look up target-side state without walking the IR graph. FeatureRecipe `injectMapping` templates use it to reach into target annotations for cross-boundary routing decisions (the K8s DNS resolver pattern documented in [entities/featurerecipe.md](../entities/featurerecipe.md) is the canonical worked example).

**A template that ranges `.context.uses` sees the connections in key order — sorted by alias — not in the order the Aggregate wrote them.** Every map a template ranges is visited that way, `.features` and a connection's `.features` included, so a template never recovers authored order by ranging a map; where order carries meaning, the authoring surface models it as a list. Either way the rendered output is byte-identical across builds of the same input.

### A connection's attachments — `.context.uses.<alias>.features`

An attachment written on a connection — under `features:` on a component's `uses` entry in the Aggregate, or on the Release's entry for that connection — fills a slot the socket declares. It is an attachment of the **consuming** component for everything the build does with it: the Manifest binds its realization, its FeatureRecipe renders on the consumer's side, its provides contract is enforced. A template reads it under the connection it was written on:

```yaml
{{- range $alias, $edge := .context.uses }}
- name: {{ $alias }}
  api_base: {{ $edge.provides.endpoint }}
  {{- with $edge.features }}{{ with .credential }}
  api_key_secret: {{ .provides.name }}
  api_key_key: {{ .provides.key }}
  {{- end }}{{ end }}
{{- end }}
```

- **Keyed by slot.** `.context.uses.<alias>.features.<slot>` names the slot the connection's socket declares — `credential` above — so a consumer reaching several targets reads each target's own credential under that target's alias. A connection carrying no attachment has no `.features`, which is why the read is guarded.
- **The attachment shape.** Each entry carries exactly what `.features.<name>` carries for one of the component's own attachments — `.type`, `.resolved_version`, `.labels`, `.values`, `.infra`, and the resolved `.provides` of the FeatureRecipe bound to it — see [the attachment shape](#the-attachment-shape). The provides read here are the ones the attachment's own FeatureRecipe renders against, so the name a consumer references and the name of the resource that FeatureRecipe emits are one evaluated value.
- **Never in `.features`.** The component's own `.features` holds only the attachments written on its own block. A Recipe that ranges `.features` and picks attachments out by type — `{{ range $name, $f := (default dict .features) }}{{ if eq $f.type "core/referenced-secret" }}…` — therefore never meets a connection's credential, even one of the same Feature: a template reaches a connection's attachment through its connection, never through `.features`. The same holds on every surface that shows a component's attachments, the `assertions` context included.

### The components that use this one — `.context.used_by`

`.context.uses` looks outward, at the connections a component makes. `.context.used_by` looks inward, at the components whose `uses` entries point at this one. A FeatureRecipe attached to the component reads it, which is where a resource describing or restricting those connections belongs — a network policy admitting only the components declared to call this one, for example:

```yaml
artifacts:
  callers.yaml: |
    apiVersion: v1
    kind: ConfigMap
    metadata:
      name: {{ .context.rendered_name }}-{{ .attachment_name }}
    data:
      callers: |
        {{- range .context.used_by }}
        - component: {{ .component_id }}
          socket: {{ .socket }}
          selector: {{ .provides.selector }}
          {{- with .source_namespace }}
          namespace: {{ . }}
          {{- end }}
        {{- end }}
```

Each entry carries:

- **`.component_id` (string)** — the connecting component's instance ID in its flattened form (`frontend`, `data-layer.etl`), the value a `subDirectory:` path template reads as `.component_id`.
- **`.socket` (string)** — the socket the connection fills on the connecting component (its `usesSchema` key).
- **`.exported_component` (string)** — the exported component of **this** component that the connection names. Absent for a connection to the whole component.
- **`.provides` (string-valued map)** — what the connecting component publishes, narrowed to the keys its Component declares: the same values a consumer of the whole of that component reads at `.context.uses.<alias>.provides`. A key the component's Recipe publishes without its Component declaring it is not among them.
- **`.source_namespace` (string)** — the namespace the connecting component is placed in: the `aggrega.ai/namespace` annotation that applies to it, cascaded down its boundaries, with its own entry in the Release taking precedence. A component whose Release entry sets the namespace, or clears it with `null`, carries its own setting rather than its boundary's, so the value names the namespace the component's own resources render into. Absent when no namespace applies to the component; read it through `with` or `if`, as the example does, rather than printing it bare.
- **`.source_boundary_path` (string)** — the path of the Release boundary that holds the connecting component, with nested boundaries joined by `/` (`edge`, `edge/inner`).
- **`.render_facts` (map of lists)** — what the connecting component's renders reported about the output they emitted, keyed by fact name, in the same shape as [`.context.render_facts`](#what-a-provider-reported-about-a-render--contextrender_facts). Every fact is a list, so a template always ranges over it, even when it holds one entry. Its entries can come from the connecting component's own render and from the renders of the Features attached to it: the lists one name gets from each are joined into one, the component's own provider calls first, then each of its Features in the order they rendered. Present only for a FeatureRecipe that sets [`readsCallerRenderFacts: true`](../entities/featurerecipe.md#rendering-after-the-callers--specreadscallerrenderfacts) — its attachments render once every component has rendered, so every caller's render is complete — and then on every entry, empty for a caller whose providers report nothing. A FeatureRecipe that does not set the key sees no `.render_facts` on any entry, and a template of it that reads them halts the build before anything renders.

The two placement values are the ones a boundary-scope FeatureRecipe reads as `source_namespace` and `source_boundary_path` on the same connection's entry in its `.boundary` edge lists: both views read where a component is placed the same way, so they never disagree about it. An edge in those lists also carries each endpoint's assembly path — `source_assembly_path` and `target_assembly_path`, the directory under the build's output directory that the endpoint's provider assembles it into — which a `.context.used_by` entry does not carry.

A FeatureRecipe that sets `readsCallerRenderFacts: true` reads each caller's facts the same way it reads the host's. For a provider documenting a fact named `ports` whose entries each carry a `port`:

```yaml
artifacts:
  callers.yaml: |
    callers:
    {{- range .context.used_by }}
      - component: {{ .component_id }}
        ports:
        {{- range .render_facts.ports }}
          - {{ .port }}
        {{- end }}
    {{- end }}
```

A caller whose provider reports no `ports` renders an empty `ports:` rather than failing, because a name nobody reported reads as nothing.

How the list behaves:

- **In the order written.** Entries follow the order the connecting components are written in, then the order of each one's own `uses` entries. A component connecting twice appears twice, once per connection. Because it is a list rather than a map, a `range` meets the callers in that order — nothing is sorted.
- **Only where the attachment renders its own resources.** The FeatureRecipe's `valuesMapping:`, `workload:` and `artifacts:` read it. It is empty in the component's own Recipe templates, in an `injectMapping:`, and in a `pipeline:` step's `with:` and `when:`, because what each of those produces can land in the component's own rendered output: an `injectMapping:` writes the component's delivery pipe, and a pipeline step may rewrite the component's documents. That is what keeps a component's own output the same whoever uses it — wiring one more caller to a component changes the output of a Feature attached to it that reads its callers, and nothing the component itself renders.
- **Nothing about the connection itself.** An entry carries no per-connection `values` or `infra` and none of the connection's attachments; those stay with the consuming component, under its `.context.uses.<alias>`.
- **Empty when nothing uses the component.** A `range` over it then renders nothing.
- **Piped, never interpreted.** The identity, the socket, the published values and the placement are strings the compiler passes through, and the render facts are what each caller's providers reported, keyed by name. It infers nothing from a name, fetches nothing, and decides nothing about which callers a resource should admit; the template decides.

### What a provider reported about a render — `.context.render_facts`

A component's provider can report facts about the output it rendered — properties of the documents it wrote that only its own knowledge of its format can see. Which facts a provider reports, under which names and with what in each entry, is that provider's own documented contract; see [Reporting facts about what a guest emitted](../plugins/plugin-contract.md#reporting-facts-about-what-a-guest-emitted) for the provider's side. The helm provider, for one, reports the labels of the pod templates it emitted, the selectors of its controllers and Services, and the ports of its containers — see its [render facts](../providers/helm.md#render-facts). A FeatureRecipe attached to the component reads what the component's provider reported at `.context.render_facts`, keyed by fact name. For a provider documenting a fact named `ports` whose entries each carry a `name` and a `port`:

```yaml
artifacts:
  ports.yaml: |
    ports:
    {{- range .context.render_facts.ports }}
      - name: {{ .name }}
        port: {{ .port }}
    {{- end }}
```

- **Every fact is a list.** A provider reports every fact as a list, even when it holds one entry, so a template always ranges over it — there is no single value to read on its own.
- **One list per name, joined across the component's render.** Rendering a component can take more than one call of its provider — a chart render and an artifacts placement, for instance — and each call reports for itself. The lists one name gets from those calls are joined into one, in the order the calls ran. What the component's attached Features rendered is not among them here: a Feature reads only the component's own render at `.context.render_facts`, whatever the component's other Features emitted.
- **On every template of an attached FeatureRecipe.** Its `valuesMapping:`, `workload:` and `artifacts:` read it, and so do its `pipeline:` steps' `with:` and `when:` — the facts come from the component's own render, so reading them makes nothing depend on who connects to the component. It is absent from the component's own Recipe templates and from an `injectMapping:`, which run before the component has rendered.
- **Empty rather than missing.** Where the component's provider reports nothing, `.context.render_facts` is an empty map, and a name nobody reported reads as nothing, so a `range` over it renders nothing rather than failing.
- **Order.** A list keeps its entries in the order the provider reported them. An object entry is a keyed map like every other on the context, so a template that ranges one meets its keys in key order.
- **Piped, never interpreted.** The compiler checks only that each fact's value is a list. It reads nothing of what a name or an entry means; the template decides what to do with it.

### The Recipe's components — `.context.components`

Where the component's Recipe declares [`components:`](../entities/recipe.md#the-components-field--naming-the-parts-of-one-render), an attached FeatureRecipe reads them at `.context.components.<name>`, on the same templates that read `.context.render_facts`:

- **`.exported` (boolean)** — whether the Component exports the name, so that a connection may target it.
- **`.uses` (list)** — what the component connects to, as the Recipe lists it: sockets and other components. Empty where it lists nothing.
- **`.render_facts` (map of lists)** — what the provider reported about this component's part of the output, keyed by fact name, as `.context.render_facts` is for the whole. A component whose `when` is false is still listed, with no key at all here; a rendered one has the names its provider reports, with empty lists for what it emitted none of. So `hasKey` tells the two apart, unless the same template also writes that path in full; see [Reading a host's components](../entities/featurerecipe.md#reading-a-hosts-components).

A range over `.context.components` meets them in key order. The facts of the whole component stay at `.context.render_facts`.

**Which facts a connection carries**, for a FeatureRecipe that [reads callers' or targets' facts](../entities/featurerecipe.md#reading-a-hosts-components):

- On `.context.uses.<alias>`, a connection to an exported component carries the facts of that component alone. A connection to a whole component carries what the component and its attached Features reported.
- On `.context.used_by[]`, a caller whose Recipe declares components carries, from its own render, the facts of those whose `uses` names the connection's socket, joined in the order the Recipe declares them, and then what its Features reported as for any caller. Where no component's `uses` names the socket, or an attached Feature drew the connection, it carries the caller's whole render facts.

### An assertion's `.uses` — keyed by socket, then by alias

An `assertions:` template reads the same connections through a narrower view of its own: `.uses` at the root rather than under `.context`, and carrying nothing a connection's target published, because both assertion phases evaluate before rendering. It mirrors the authoring form `uses: <socket>: <alias>: { target: … }` — keyed by **socket**, and under each socket by the **alias** of every connection on it, a connection written as a list entry taking its target as its alias. Each connection's entry carries `target` and `alias`; `origin_feature` for a connection a Feature attachment drew; `exported_component` for one naming a component its target exports, `target` being then the whole component; and three of the facts [`.context.uses`](#contextuses--join-projection) carries, under the same names and holding the same values: `.labels`, the **target's** labels; `.values`, the values written on the connection; and `.features`, the attachments written on it, keyed by slot. Each of the three is present on every entry, empty where the connection carries none. An attachment under `.features` carries its `type`, `resolved_version` and `values` only — the shape an assertion reads every attachment in, a component's own included, since an attachment's FeatureRecipe has not resolved its `provides` when an assertion runs.

A socket holding one connection and a socket holding several have the same shape, so an assertion reads either the same way. For a component whose Aggregate entry writes `uses: { models: { local: { target: llama }, fast: { target: turbo } } }`:

```yaml
assertions:
  two-models-wired: |
    {{- if lt (len (optional .uses "models" dict)) 2 -}}
      {{- fail "wire two models to the models socket" -}}
    {{- end -}}
  local-is-llama: |
    {{- if and (hasKey .uses "models") (hasKey .uses.models "local") (ne .uses.models.local.target "llama") -}}
      {{- fail (printf "the local connection must point at llama; it points at %s" .uses.models.local.target) -}}
    {{- end -}}
```

`hasKey .uses "models"` asks whether the socket is wired, `len` counts its connections, a `range` over it visits each in alphabetical order of their aliases, and `.uses.models.local.target` reads one connection. `.uses.models.target` addresses no connection, and halts under the assertions surface's `missingkey=error`. Each connection has an entry of its own, for the reason the render context's map does: two connections of one component never share an alias, because the build refuses that before any assertion runs. The full assertion context is documented at [assertions-block.md](assertions-block.md#the-template-context).

## The inject-related surfaces

The template context carries these inject-shaped fields, each with its own semantics. Recipe and FeatureRecipe authors should know which surface to read.

| Surface | Type | Populated when | Use |
| --- | --- | --- | --- |
| `.context.inject` | map of mechanisms (always present) | Every render | The standard pre-hydrated delivery pipe — read this in `valuesMapping:`/`workload:`/`artifacts:` templates and in any FeatureRecipe template site. |
| `.inject` (top-level) | map of mechanisms (nullable) | Rendering an attachment's FeatureRecipe, where the attachment authors an `inject:` block | The attachment's own `inject:` entries, under each mechanism its block names — `env`, `file`, `arg`, or a custom one such as `vault_ref` — each local name mapped to the key its `from:` names. That key is one the FeatureRecipe publishes in its `provides:`, which the compiler also delivers into the component's `.context.inject`, or a key a FeatureRecipe reading `.inject` consumes itself: an entry naming a key the FeatureRecipe does not publish halts the build unless a template the FeatureRecipe evaluates against this context — its `valuesMapping:`, `workload:`, `artifacts:`, `omits:` or a pipeline step's `with:` or `when:` — reads `.inject` by a path the template names: `.inject`, `.inject.env`, `{{ with .inject }}` and the like, not a whole-context hand-off such as `toJson .`. Its `injectMapping:` does not count, because it is evaluated against the component's context, where `.inject` is absent. An attachment's block carries no literal: a `value:` entry there halts the build, and a literal the component needs is written in the component's own `inject:` block. A custom mechanism is read at `.inject.<mechanism>` exactly as `.inject.env` is, and its entries appear in `.inject.all` beside the core three. A dotted read of a mechanism the attachment does not author halts as an unknown key, even inside an `if` or a `with`, where `.context.inject.<mechanism>` reads empty; read one the attachment may not author through `{{ with .inject }}{{ if hasKey . "<mechanism>" }}{{ index . "<mechanism>" "<key>" }}{{ end }}{{ end }}`, which builds whether or not the attachment authors the mechanism or any `inject:` block. Absent from a base Recipe's templates and from an attachment that authors no `inject:` block. |
| `.inject_raw` (top-level) | map of mechanisms (nullable) | Set when the developer authored an `inject:` block on the parent component | The unmutated Developer intent before any inject-mapping interception. Every mechanism the block names — `env`, `file`, `arg`, or a custom one such as `ssm_param` — is under its own name, holding the entries exactly as written (`in` with `from` or `value`), in the order written: `.inject_raw.ssm_param` reads a custom mechanism the way `.inject_raw.env` reads the core one. Use for "did the developer originally request this delivery key?" logic checks; immune to FeatureRecipe `injectMapping` rewriting. `nil` if the developer omitted the `inject:` block. |
| `.context.self_inject` | map of mechanisms (always present) | Every render; empty where the developer authored no `inject:` block on the component | Each name in the component's own `inject:` block mapped to the own key its entry delivers — `provides.<key>`, `values.<key>`, or empty. Use to skip a default name for an own value the developer already delivers; see [above](#contextself_inject--which-own-value-each-of-the-developers-names-delivers). |

Authors needing the resolved post-interception delivery should read `.context.inject`. Authors needing the immutable original intent (e.g., to detect interception or to emit fallback behaviour when the developer omitted an inject block) should read `.inject_raw`. Authors needing to know which of the component's own values the developer has already named should read `.context.self_inject`.

## Attachment FeatureRecipe surface

When the renderer evaluates an attachment FeatureRecipe's templates, an additional top-level field is set:

- **`.attachment_name` (string)** — the attachment's instance name: the slot it fills in the owning entity's `featuresSchema`, or the free name the author gave it. A FeatureRecipe's `locals:`, `provides:`, `injectMapping:`, `valuesMapping:` and `artifacts:` read it to derive a deterministic resource identifier — `{{ .context.rendered_name }}-{{ .attachment_name | replace "_" "-" }}` where the host's provider reports a rendered name, as `helm` does, and `{{ .context.instance_id }}-{{ .attachment_name }}` where it reports none — and to name the attachment being processed.

A base Recipe's own templates are not resolving an attachment, so the field is not part of their context: a Recipe `provides:`, `locals:` or `source:` template that references it halts naming the reference rather than rendering an empty value. A FeatureRecipe with `executionScope: boundary` renders once for the boundary rather than once per component, so the field is not available to the templates that run for the boundary either; its `injectMapping:` runs for each component the attachment reaches and reads it there.

On the templates that produce the attachment's own resources — its `valuesMapping:`, `workload:` and `artifacts:` — the attachment's context also lists the components that use its host, at [`.context.used_by`](#the-components-that-use-this-one--contextused_by), and, where its FeatureRecipe sets `readsTargetRenderFacts: true`, carries what each component its host is wired to rendered, at [`.context.uses.<alias>.render_facts`](#contextuses--join-projection). Those templates and its `pipeline:` steps also read what its host's provider reported about the host's render, at [`.context.render_facts`](#what-a-provider-reported-about-a-render--contextrender_facts). A boundary-scope FeatureRecipe renders its resources for no host component and with no `.context`; it reads every connection into its boundary under `.boundary.internal_uses_edges` and `.boundary.incoming_cross_boundary_uses_edges` instead. Its `injectMapping:` is the one template it writes that runs in a component's context — each component's the attachment reaches, `.context.*` included — and a reference to `.boundary` there halts the build.

The field is the **only** route to the attachment's instance name. `.context.instance_id` is the **host component** the attachment is resolving for — it denotes the host on every template surface the compiler evaluates, including a FeatureRecipe's own `locals:` — so the two names are not interchangeable, and neither stands in for the other.

`.source` is the attachment's own. A FeatureRecipe's `source:` template is evaluated before its `valuesMapping:`, as a Recipe's is before its own, and what it produced is what `.source` holds on the templates that produce the attachment's resources — its `valuesMapping:`, `omits:`, `workload:` and `artifacts:` — and on its `pipeline:` steps. It is never the host component's source: a FeatureRecipe that declares no `source:`, or whose template produces nothing, reads nothing there, even on a host whose Recipe declares one. A boundary-scope FeatureRecipe reads its own source on the same templates. The one exception is the `injectMapping:`, which runs before the attachment's source is evaluated and reads `.source` as the host component's own Recipe does.

`.context.rendered_name` is the host component's too: on every template of a per-component attachment it carries the name the host's own provider reports for the host — the value the host's own Recipe reads — so an attachment names a resource after its host with `{{ .context.rendered_name }}-{{ .attachment_name }}` and gets a name the platform accepts even where the host's identity carries an underscore or a capital letter. It is present wherever the host's provider reports a name and absent where it reports none, and reading it on such a host halts the build from any template the FeatureRecipe writes inline other than its `injectMapping:`; see [Naming a Rendered Resource](rendered-resource-names.md#on-a-feature-attachments-own-templates).

## Per-site availability

Field availability varies by template site. Recipe `provides:` templates run at provides evaluation with self-contained context (no `.context.inject`/`.context.uses`); Recipe `valuesMapping:` runs at base rendering with the full template context; FeatureRecipe `injectMapping:` runs at inject mapping with the full template context including the inject pipe being intercepted. The complete site-by-site availability table is at [expansion-matrix.md](expansion-matrix.md); this page documents the field shapes that the matrix's "available references" column points at.

## Cross-references

- [`05-templates.md`](../05-templates.md) — templating overview.
- [`expansion-matrix.md`](expansion-matrix.md) — per-template-site evaluation matrix.
- [`sprig-functions.md`](sprig-functions.md) — Sprig helpers wired into the template engine.
- [`../entities/recipe.md`](../entities/recipe.md) — Recipe authoring surface.
- [`../entities/featurerecipe.md`](../entities/featurerecipe.md) — FeatureRecipe authoring surface (including the K8s DNS resolver worked example for `.context.uses` traversal).
- [`../vocabulary/topology-triad.md`](../vocabulary/topology-triad.md) — Injection Contract specification (covers the dual-state context, key-collision rules, worked examples).
- [`../10-status.md#compilation-pipeline-phases`](../10-status.md#compilation-pipeline-phases) — current readiness of the inject-mapping, base-rendering and plugin-pipeline surfaces.
