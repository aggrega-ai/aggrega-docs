# The Verified Core — What Is Proved, Of What, and How It Is Checked

Three of the [architectural invariants](05-invariants.md) are stated as theorems about a model of the compiler's shared core: deterministic output, No Ghost Infrastructure and the String Pipe. The model is written in Lean, a proof assistant, and lives in the `verification/` folder of the `aggrega-cli` repository. A differential test ties the model to the compiler: it builds Releases with the compiler, captures what the build computed, and holds the model to the same answers. This chapter states what the theorems say, what they are proved of, what ties them to the compiler, and what none of it covers.

The claim is exactly this: theorems about a model, plus a test that compares the model to the compiler over a corpus and over generated inputs. It is not a proof about the Go code.

## What Is Proved Of

The theorems are proved of a **model of the shared core**: the part of the compiler that every build runs whatever the target. The model computes, from a record of what a build captured:

- the flattened composition: which components the documents hold, each with its identity, which a false `active` toggle pruned, the export table, each component's scope features, and the verdict on the halts flattening raises (`Flatten.flatten`, `Flatten.verdict`);
- the connections, derived whole from the documents and the Release's boundary tree, and the edges they draw, each reaching a component or one of the components its Component exports (`Cascade.connections`, `Emission.edgeLoop`);
- each component's attachment cascade: the contributions its declaration, its subsystems, the Release's boundaries and the Release's entries write, merged leaf by leaf with each leaf's value and origin, then the defaults its Feature declares (`Cascade.ofComposition`);
- who produced each output path (`Emission.producersVerdict`);
- each component's inject pipe and its `uses` view (`Wiring.nodePipes`, `Wiring.uses`).

Its inputs are the composition's documents as flattening reads them, where each component is placed, the Release's boundary tree, the annotation side table, each Feature type's declared defaults, and the [components each Component exports](../language-reference/entities/component.md#exported-components-exportedcomponents) with the keys each lists under `provides`. The record is a JSON document whose layout and reader live in `verification/AggregaModel/Record.lean`. Every ordered map in it is an array of `[key, value]` pairs, so author order survives the encoding. The list of theorems has one home, `verification/AggregaModel/Audit.lean`; building the model fails if a listed theorem is unproven, rests on an axiom beyond Lean's standard three (`propext`, `Classical.choice`, `Quot.sound`), or if the model declares an axiom of its own.

## The Theorems

The groups below follow the invariants. Each name is a theorem the audit lists; [How to Re-run](#how-to-re-run) prints every statement in full.

### Identical output

[Invariant 8](05-invariants.md#8-deterministic-output) says identical input gives byte-identical output. The model states the parts of that which depend on order:

- `Order.build_enumeration_independent`: the composition's graph does not depend on the order in which any finite map the edge pass reads by key is enumerated.
- `Flatten.enumeration_independent`, `Cascade.enumeration_independent`: the flattened composition does not depend on the order in which the tables flattening reads or merges by key are enumerated, and the cascade's result does not depend on the order in which the annotation side table and the defaults table are enumerated.
- `Order.edge_order`: the composition's edges come in one explicit order, per component the edges of its own dependency block, then those of its attachments, then those of its subsystems' and its boundaries' attachments, then the Release's own entries.
- `Order.resolve_perm_invariant`: the file kept at each output path, and the producers named there, do not depend on the order the placements arrived in, where no two placements of one path, producer and format differ in content.
- `Order.encode_eq`, `Order.encode_injective`, `Order.read_encode`: the pairs encoding of an ordered map depends on its keys, their order and their values alone; it tells two maps apart; it reads back as the map it wrote.
- `Wiring.mechanism_order`, `Wiring.all_order`: the order of an inject pipe's mechanisms, and the order and values of its merged `.all` view (first position, last writer).

Stated for readers who rely on it: identical input, built from the same workspace location relative to its sources, gives identical output. An outside source's path depends on where the workspace sits, so the location is part of the input.

The inject pipe's custom mechanisms keep author order: within one connection as its mapping names them, and across connections in the order the consumer's connections first name them. A component's own block delivers a custom mechanism's keys in the order the author wrote them, as it does for env, file and arg. `.all` merges the custom mechanisms in that same order, after arg, env and file, so where two of them deliver one key the one written later gives its value. The model computes that order and the theorems state it.

### Nothing undeclared is emitted

[Invariant 4](05-invariants.md#4-no-ghost-infrastructure-the-compiler-never-invents-compute-or-features) says nothing is injected that the author did not declare.

- `Flatten.nodes_exactly_active_authored`: where the verdict names no halt, the composition's components are exactly the authored component instances whose own toggle and every enclosing import's toggle keep them, each once, with its qualified id, Component type, subsystem path, module prefix and source file.
- `Flatten.pruned_exactly_inactive`: the pruned set is exactly the components a false toggle removed from the documents that were loaded; a module whose own toggle is false contributes nothing and is in neither set.
- `Flatten.author_order`: components come in walk order: each document's subsystems depth first in author order, then its imports in author order.
- `Flatten.ids_distinct`, `Flatten.components_once`: no two components share an id, so the edge theorems below hold of the connections the model derives.
- `Flatten.exports_resolved`: every export value is where following the alias through its module's own export list and the aliases of the modules below it ends: a component id, the name of an alias that names itself, or a target that names neither a component nor an alias and is left standing for the rules over the graph; a chain that revisits an alias halts with `reexport-cycle` (E0070).
- `Flatten.scope_features`: a component's scope features are the attachments of the subsystems on its path in the document that declares it, outer to inner, in author order.
- `Flatten.verdict_exact`: the verdict names `active-toggle-not-a-boolean` (E0067), `sub-aggregate-nesting-depth-exceeded` (E0068), a circular import under `sub-aggregate-not-loadable` (E0072), `sub-aggregate-name-collision` (E0073), `reexport-cycle` (E0070) or `subsystem-component-identity-collision` (E0294) exactly when its condition holds, in the order the build meets them.
- `Cascade.contributions_declared`: every contribution to a component comes from a declaration that reaches it (its own block, a subsystem on its path in its declaring document, a boundary on its boundary path, or a Release entry keyed by its id), and is an annotation's expansion only where the side table holds its key.
- `Cascade.leaf_traces`: every leaf of a merged attachment holds the value some contribution to that attachment writes at that path and carries that contribution's provenance, or a default the attached Feature declares, which carries none; no other leaf exists.
- `Cascade.leaf_precedence`: the narrowest declaring tier wins. A contribution's leaf is missing from the merged attachment only where another contribution writing a related leaf outranks it, or ranks alike and comes later; where every contribution writes a leaf in one shape, a leaf's value and provenance come from the last contribution, in tier order, among those writing it whose rank is greatest. The rank is origin (explicit above annotation expansion), then authority (the composing document above a module it composes), then reach (one component above a scope).
- `Cascade.origin_exact`, `Cascade.order_first_sight`, `Cascade.inject_last_writer`: an attachment's origin is explicit when every leaf is explicit, annotation when every leaf comes from one expansion, and mixed otherwise; the attachments list each name once, where a contribution first names it; an attachment's inject block holds, per mechanism and key, the last contribution's entry.
- `Cascade.type_mismatch_exact`: the cascade halts with `feature-type-mismatch` (E0013) exactly when two contributions to one attachment write different non-empty Feature types.
- `Emission.edges_bijection`: the edges are in one-to-one correspondence with the connection entries that draw one; each edge's source, socket, alias and written target come from its entry. The component it reaches, and the exported component where it reaches one, are that address resolved through the table of export aliases and then, where what is left ends in `.<name>`, as a component and one its Component exports, cut as the entry's document wrote it.
- `Emission.resolveTarget_exported`: a target resolved to an exported component names a component the composition holds and a name that component's Component exports.
- `Emission.resolveTarget_no_exports`, `Emission.edgeLoop_no_exports`: where no Component exports anything, every target resolves as through the table of export aliases alone.
- `Emission.addressed_of_direct_exported`: a target that is no export alias and reaches an exported component records what precedes its last dot as the target it addressed.
- `Flatten.exports_inside`, `Emission.resolveTarget_inside`, `Emission.edges_inside`: a name written in a module's document, and the edge drawn for it, reach nothing outside the module.
- `Emission.release_never_retargets`: a Release entry never changes the target, or the exported component reached, of a connection an authored block draws.
- `Emission.attachments_declared`: every attachment on a component is contributed by a declaration at some tier or by an annotation binding, and its origin (explicit, annotation or mixed) names which; it is proved over the cascade the model computes.
- `Emission.verdict_unproduced`, `Emission.verdict_foreign`, `Emission.outputs_produced`: an output path is clean exactly when it has at least one producer and every producer is one the build's declarations admit.
- `Emission.link_keeps_paths`: the cross-boundary link pass keeps the set of output paths.

### Connection values reach exactly their consumers

[Invariant 3](05-invariants.md#3-the-string-pipe-the-compiler-cannot-infer-meaning) says a `provides` scalar is piped to its consumer and the compiler infers nothing from it. For each of the three sources of a component's inject pipe (its own injection block, its connections, its attachments):

- `Wiring.selfPipe_sound`, `Wiring.edgePipe_sound`, `Wiring.attachmentPipe_sound`: the pipe holds a value under a mechanism and key only where an entry of that source maps the key to a provides key whose value is that value.
- `Wiring.selfPipe_complete`, `Wiring.edgePipe_complete`, `Wiring.attachmentPipe_complete`: under the no-collision condition, every value an entry reads is in the pipe.
- `Wiring.selfPipe_every_entry_delivered`, `Wiring.edgePipe_every_entry_delivered`, `Wiring.attachmentPipe_every_entry_delivered`: under the no-collision and published-key conditions, every entry is delivered.
- `Wiring.noninterference`: a component's pipe and its `uses` read the provides of no component but itself and the targets of its connections, where two builds agree on what each target declares and exports.
- `Wiring.uses_projection`: `uses` holds the component's connections to nodes, each under its alias, with the exported component it reaches, where it reaches one, and the target's provides narrowed to the keys the connection may read.
- `Wiring.readable_iff`, `Wiring.mayRead_whole`, `Wiring.mayRead_unlisted`, `Wiring.mayRead_listed`, `Wiring.readable_empty_list`: a connection reads a key exactly where it may read it and the target publishes it. It may read the keys the target's Component declares. A connection to an exported component that lists keys may read only those of them on its list, and none where the list is empty.
- `Wiring.edgePipe_reads_allowed`, `Wiring.noninterference_readable`: where every entry of a connection reads a key it may read, a component's pipe and its `uses` take nothing from a target beyond those keys.
- `Wiring.stamp_only_delivered`, `Wiring.stamp_replaces_delivered`: the cross-boundary placeholder stamp changes only a value the pipe holds under a key a firing connection names.

Underneath, `OMap.*` states the laws of the ordered map and `Tree.*` the laws of the value trees attachments carry, which every other theorem uses.

## Named Exceptions

`Wiring.noninterference` covers the routes by which a component's own connections carry provides. Four further routes carry a component's provides, or rewrite what a pipe holds, and each stands as follows.

- **Declared route.** A FeatureRecipe rendering once for its boundary, attached on a connection, reads the target's whole provides, or the keys the exported component the connection reaches lists, and the connection reads its evaluation over them. The author declares the route by attaching the FeatureRecipe, and `noninterference` covers it.
- **Named exception: a Feature attached to the target.** A Feature attached to a component reads the provides of each component that connects to it. The theorems do not cover it.
- **Named exception: the provider's link exports.** They receive the provides of each connection the cross-boundary link pass wires. The theorems do not cover them.
- **Named exception: `injectMapping`.** An attached FeatureRecipe's `injectMapping` may rewrite the pipe after the three deliveries. `Wiring.nodePipes` is the pipe before those overlays, and the stamp runs after them.

The flattening and cascade models take the following as given, each a named exception to what their theorems state. Each is an input the record carries or a check the build runs after the model's answer.

- **Templates and Parameter Hoisting.** The model reads the documents after resolution interpolated the parameter values the Release fulfils; it evaluates no template.
- **The module loader.** Which document a type reference names, its parameters and why a load fails are outside the model; the build halts on every failed load with `sub-aggregate-not-loadable` (E0072), and the model names E0072 alone.
- **Normalisation.** The documents arrive in the canonical form the compiler gives them; the model does not normalise. A loader that returns neither a document nor a failure breaks an invariant the compiler checks (`aggregate-not-in-canonical-form`, E0075), which is outside the model.
- **The `active` literal's reading.** The record carries a toggle as absent, a boolean, or the literal as written; how the compiler reads a document's text into one of those is outside the model, which halts on a literal that is not a boolean.
- **Placement.** Each component's boundary path is an input the record carries; the model does not derive which boundary a component sits under.
- **Annotation expansion and transforms.** The side table is an input: the model reads what the expansion and any transform wrote, the documents and the table, as the build hands them to the cascade.
- **The facts the catalog gives.** Each Feature type's declared defaults, the type a contribution names, and the components each Component exports, with the keys each lists, are inputs the record carries.
- **The checks over the merged attachments.** The model gives the attachments the cascade assembles; the build then checks each against the schema its Feature declares, the slot-shape rule over fills a broader scope contributed and the attachment socket rule over inherited dependency blocks, and the model asks none of them.

The re-run report prints the same list from the model's own source.

## Preconditions

Several theorems hold under a stated condition. A condition is enforced by a check, or it is stated here as one no check enforces.

| Condition | Where it matters | What enforces it |
| --- | --- | --- |
| No two connections of a component name one key under one mechanism | `Wiring.edgePipe_complete` | `inject-key-collision` (E0155) |
| A connection names no key the component's own injection block already delivers | `Wiring.edgePipe_complete` | `self-inject-key-collision` (E0059) |
| An attachment's block names no key a source before it holds | `Wiring.attachmentPipe_complete` | `attachment-inject-key-collision` (E0034) |
| Every `from:` entry reads a key its source publishes | the `_every_entry_delivered` theorems | `invalid-inject-key` (E0156) for a component's own block, a connection's and an attachment's, with `provides-contract-unfulfilled` (E0055) for a declared key the Recipe does not publish. E0156 does not refuse an entry where the attachment's FeatureRecipe reads its own `inject` entries itself: **no check enforces the condition in that case.** An attachment rendering once for its boundary with no evaluation for the component does not arise: `boundary-scope-attachment-not-declared-at-a-boundary` (E0259) halts when no boundary holding the component declares it, and `feature-type-mismatch` (E0013) halts when the declarations of one attachment disagree on its Feature type. |
| Every entry of a connection reads a key the connection may read (`Wiring.EdgesReadable`) | `Wiring.edgePipe_reads_allowed`, `Wiring.noninterference_readable` | `invalid-inject-key` (E0156) |
| No name a module exports a component under holds a `.` (`Flatten.PlainAliases`) | `Flatten.exports_inside`, and through it `Emission.resolveTarget_inside` and `Emission.edges_inside` | **No check enforces it** |
| A boundary-scope attachment is declared at a boundary that holds the component | the attachment theorems | `boundary-scope-attachment-not-declared-at-a-boundary` (E0259) |
| Contributions to one attachment name agree on its Feature type | `Emission.attachments_declared` | `feature-type-mismatch` (E0013) |
| A component's `inject` entry names a key | all inject theorems | `inject-entry-names-no-key` (E0396) |
| The record lists each component once (`Emission.ComponentsOnce`) | `Emission.edges_bijection`, `Order.edge_order`, `Order.build_enumeration_independent` | Proved of the model's flattening (`Flatten.components_once`); the comparison holds the captured connections to it |
| No component, subsystem, module import or boundary name holds a `.` (a boundary name also holds no `/`) | the comparison: the model splits a component's subsystem path and boundary path back into names at those characters | `entity-envelope-invalid` (E0215), which refuses a name outside letters, digits, `-` and `_` as the document is read, before flattening |
| Each mapping in an attachment's `values` or `infra` holds each key once (`Cascade.TreesWellFormed`) | the attachment theorems | `document-not-loadable` (E0175), which refuses a repeated key in a mapping of an authored document as it is read |
| One leaf of an attachment is not written both as a key holding a `.` and as the nested path that key spells, among the contributions to the attachment and the defaults its Feature declares (`Cascade.SpelledOnce`, `Cascade.DefaultsSpelledOnce`) | `Cascade.leaf_traces`, `Cascade.leaf_precedence` | `attachment-leaf-spelled-two-ways` (E0397) halts a build that writes both spellings, in two blocks or one, or against a default the Feature declares |
| No contribution to an attachment writes a value at a path where another contribution writes one beneath it (`Cascade.ShapesAgree`) | the second half of `Cascade.leaf_precedence`: that a leaf comes from the last contribution among those of greatest rank. The first half holds unconditionally: no contribution of a lower rank displaces one of a higher rank | **No check enforces it** |

## What Ties the Model to the Compiler

A theorem about a model says nothing about the compiler until the two are compared. The comparison is a differential test:

1. A build run with the `verification` build tag captures a record of what the compiler computed: the documents flattening read and the composition it built, where each component is placed, the Release's boundary tree, the annotation side table, each Feature type's declared defaults, the components each Component exports, each component's contributions in merge order and its merged attachments, the connection entries of the five authoring surfaces after templates, the attachments' inject blocks, each component's provides, the output paths with their producers.
2. The model reads the record and computes its own answer: the flattened composition, the connections derived whole, each component's attachment cascade, the verdict on flattening's and the cascade's halts, the node list, the edge list, each inject pipe and `uses` view, the verdict on the output paths.
3. The test compares the two section by section and fails on the first difference, naming the Release.

The inputs are the corpus of example Releases, which includes nested imports, a module switched off and a re-export chain, and generators of random inputs: random wiring, random compositions, random nested compositions and random attachment cascades. A Release whose build halts compares only the sections its build reached; a build whose outcome differs from the one recorded for its row fails.

The comparison runs in two places:

- the `lean-model` job of the repository's full-checks workflow, which runs nightly when `main` has moved;
- the full test run before each release, which builds the proofs and runs the same tests.

### Scope of the comparison

The comparison bridges the **composition**, the **connections**, the **attachment cascade**, the **edges** and the **String Pipe**: the model flattens the documents, derives the connection entries, assembles each component's attachments and computes the edge list and the inject pipes, and the compiler must agree on each. A build that halts with a code the model computes compares the verdict.

The comparison cannot exercise which of authority and reach the cascade compares first. On every record the compiler produces, the contributions to one leaf share one authority: a module's component reads only its module's document, a component of the root Aggregate reads only the root Aggregate, and the Release supplies only infrastructure. The theorem still states and proves the order.

The `pgregory.net/rapid` property tests in the `internal/compiler/ir` package are among the core's tests. A property test samples inputs; it is not a proof.

## Property Tests for the Built-in Plugins

Every built-in plugin has property tests, by kind.

| Kind | Properties | Tool |
| --- | --- | --- |
| Providers | rendering is identical across fresh instances and after interleaved calls; the render context rebuilds from its own record unchanged | Go, `rapid` |
| Parsers | parse, print, parse is stable; arbitrary bytes never panic | Go, `rapid` |
| Label transforms | a transform changes only labels, and is identical across fresh instances | Go, `rapid` |
| Governance, `cel` and `rego` | a verdict reports a verdict and nothing else; the same input gives the same bytes, also after an unrelated input; no byte sequence panics | Rust, `proptest` |
| Publishing linter | linting is repeatable, never panics, and reports only findings in the declared shape | Rust, `proptest` |

The same Go property tests exercise the compiler's core: the String Pipe, the assembled file set and the composition and the cascade each have one beside the model.

## What Is Not Covered

- **The Go code itself.** The model is a separate statement of the core's behaviour; the differential test compares outputs, not code.
- **The named exceptions.** What the flattening and cascade models take as given, listed under Named Exceptions, is outside the model.
- **Rendered bytes.** The theorems are about the graph, the pipes, the attachments and which producer placed each path, not the content of a rendered file.
- **A guest's internal translation.** What a provider's Wasm guest produces from its input is covered by the property tests above and by each guest's own tests, not by the theorems.
- **Templates.** Evaluating a Go template over a context is outside the model; the model covers the context.
- **Third-party plugins.** The property tests cover the built-in plugins only.
- **The corpus and the generators.** They sample the input space. A Release that no input reaches is not compared.

## How to Re-run

One script builds the proofs, prints every theorem with its statement and axioms, runs the comparison and summarises what it compared:

```bash
scripts/verification-report.sh
```

Run it from the `aggrega-cli` repository root; `scripts/verification-report.sh --help` states the contract. It runs, in order:

1. `lake build` in `verification/`, which checks every proof and runs the audit;
2. `lake exe aggrega-model-report`, which prints each listed theorem, its statement, its axioms, and the routes above;
3. `go test -tags verification -run '^TestDifferentialModel' -count=1 -timeout 120m -json ./cmd/aggrega`, the comparison, which takes tens of minutes;
4. a summary of the records and sections each comparison covered.

The report starts with the commit and the Lean toolchain, prints the Markdown to standard output, and exits with the code of the first failed step. The counts in a report are those of its run; they vary as the corpus and the generators change.

Lean comes from the pinned installer in the same repository: `scripts/pinned-elan.sh install <dir>` installs elan at a pinned release checked against its digest, and `scripts/pinned-elan.sh toolchain <dir> verification/lean-toolchain` installs the Lean toolchain the folder names. Put `<dir>/bin` on the `PATH` and set `ELAN_HOME=<dir>` before running the script.
