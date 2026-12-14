# The Verified Core — What Is Proved, Of What, and How It Is Checked

Three of the [architectural invariants](05-invariants.md) are stated as theorems about a model of the compiler's shared core: deterministic output, No Ghost Infrastructure and the String Pipe. The model is written in Lean, a proof assistant, and lives in the `verification/` folder of the `aggrega-cli` repository. A differential test ties the model to the compiler: it builds Releases with the compiler, captures what the build computed, and holds the model to the same answers. This chapter states what the theorems say, what they are proved of, what ties them to the compiler, and what none of it covers.

The claim is exactly this: theorems about a model, plus a test that compares the model to the compiler over a corpus and over generated inputs. It is not a proof about the Go code.

## What Is Proved Of

The theorems are proved of a **model of the shared core**: the part of the compiler that every build runs whatever the target. The model computes, from a record of what a build captured:

- which components the composition holds and which edges connect them (`Emission.nodesOf`, `Emission.edgeLoop`);
- each component's attachments as the cascade assembles them (`Emission.cascade`);
- who produced each output path (`Emission.producersVerdict`);
- each component's inject pipe and its `uses` view (`Wiring.nodePipes`, `Wiring.uses`).

The record is a JSON document whose layout and reader live in `verification/AggregaModel/Record.lean`. Every ordered map in it is an array of `[key, value]` pairs, so author order survives the encoding. The list of theorems has one home, `verification/AggregaModel/Audit.lean`; building the model fails if a listed theorem is unproven, rests on an axiom beyond Lean's standard three (`propext`, `Classical.choice`, `Quot.sound`), or if the model declares an axiom of its own.

## The Theorems

The groups below follow the invariants. Each name is a theorem the audit lists; [How to Re-run](#how-to-re-run) prints every statement in full.

### Identical output

[Invariant 8](05-invariants.md#8-deterministic-output) says identical input gives byte-identical output. The model states the parts of that which depend on order:

- `Order.build_enumeration_independent`: the composition's graph does not depend on the order in which any finite map the edge pass reads by key is enumerated.
- `Order.edge_order`: the composition's edges come in one explicit order, per component the edges of its own dependency block, then those of its attachments, then those of its subsystems' and its boundaries' attachments, then the Release's own entries.
- `Order.resolve_perm_invariant`: the file kept at each output path, and the producers named there, do not depend on the order the placements arrived in, where no two placements of one path, producer and format differ in content.
- `Order.encode_eq`, `Order.encode_injective`, `Order.read_encode`: the pairs encoding of an ordered map depends on its keys, their order and their values alone; it tells two maps apart; it reads back as the map it wrote.
- `Wiring.mechanism_order`, `Wiring.all_order`: the order of an inject pipe's mechanisms, and the order and values of its merged `.all` view (first position, last writer).

Stated for readers who rely on it: identical input, built from the same workspace location relative to its sources, gives identical output. An outside source's path depends on where the workspace sits, so the location is part of the input.

The inject pipe's custom mechanisms keep author order: within one connection as its mapping names them, and across connections in the order the consumer's connections first name them. A component's own block delivers a custom mechanism's keys in the order the author wrote them, as it does for env, file and arg. `.all` merges the custom mechanisms in that same order, after arg, env and file, so where two of them deliver one key the one written later gives its value. The model computes that order and the theorems state it.

### Nothing undeclared is emitted

[Invariant 4](05-invariants.md#4-no-ghost-infrastructure-the-compiler-never-invents-compute-or-features) says nothing is injected that the author did not declare.

- `Emission.nodes_exactly_authored`: a component is a node exactly when it is an authored component with `active` true.
- `Emission.edges_bijection`: the edges are in one-to-one correspondence with the connection entries that draw one; each edge's source, socket, alias and target come from its entry, and the target is the entry's address resolved through the boundary's exports.
- `Emission.release_never_retargets`: a Release entry never changes the target of a connection an authored block draws.
- `Emission.attachments_declared`: every attachment on a component is contributed by a declaration at some tier or by an annotation binding, and its origin (explicit, annotation or mixed) names which.
- `Emission.verdict_unproduced`, `Emission.verdict_foreign`, `Emission.outputs_produced`: an output path is clean exactly when it has at least one producer and every producer is one the build's declarations admit.
- `Emission.link_keeps_paths`: the cross-boundary link pass keeps the set of output paths.

### Connection values reach exactly their consumers

[Invariant 3](05-invariants.md#3-the-string-pipe-the-compiler-cannot-infer-meaning) says a `provides` scalar is piped to its consumer and the compiler infers nothing from it. For each of the three sources of a component's inject pipe (its own injection block, its connections, its attachments):

- `Wiring.selfPipe_sound`, `Wiring.edgePipe_sound`, `Wiring.attachmentPipe_sound`: the pipe holds a value under a mechanism and key only where an entry of that source maps the key to a provides key whose value is that value.
- `Wiring.selfPipe_complete`, `Wiring.edgePipe_complete`, `Wiring.attachmentPipe_complete`: under the no-collision condition, every value an entry reads is in the pipe.
- `Wiring.selfPipe_every_entry_delivered`, `Wiring.edgePipe_every_entry_delivered`, `Wiring.attachmentPipe_every_entry_delivered`: under the no-collision and published-key conditions, every entry is delivered.
- `Wiring.noninterference`: a component's pipe and its `uses` read the provides of no component but itself and the targets of its connections.
- `Wiring.uses_projection`: `uses` holds the component's connections to nodes, each under its alias, with the target's provides narrowed to the keys the target's Component declares.
- `Wiring.stamp_only_delivered`, `Wiring.stamp_replaces_delivered`: the cross-boundary placeholder stamp changes only a value the pipe holds under a key a firing connection names.

Underneath, `OMap.*` states the laws of the ordered map every other theorem uses.

## Named Exceptions

`Wiring.noninterference` covers the routes by which a component's own connections carry provides. Four further routes carry a component's provides, or rewrite what a pipe holds, and each stands as follows.

- **Declared route.** A FeatureRecipe rendering once for its boundary, attached on a connection, reads the target's whole provides, and the connection reads its evaluation over them. The author declares the route by attaching the FeatureRecipe, and `noninterference` covers it.
- **Named exception: a Feature attached to the target.** A Feature attached to a component reads the provides of each component that connects to it. The theorems do not cover it.
- **Named exception: the provider's link exports.** They receive the provides of each connection the cross-boundary link pass wires. The theorems do not cover them.
- **Named exception: `injectMapping`.** An attached FeatureRecipe's `injectMapping` may rewrite the pipe after the three deliveries. `Wiring.nodePipes` is the pipe before those overlays, and the stamp runs after them.

The re-run report prints the same list from the model's own source.

## Preconditions

Several theorems hold under a stated condition. A condition is enforced by a check, or it is stated here as one no check enforces.

| Condition | Where it matters | What enforces it |
| --- | --- | --- |
| No two connections of a component name one key under one mechanism | `Wiring.edgePipe_complete` | `inject-key-collision` (E0155) |
| A connection names no key the component's own injection block already delivers | `Wiring.edgePipe_complete` | `self-inject-key-collision` (E0059) |
| An attachment's block names no key a source before it holds | `Wiring.attachmentPipe_complete` | `attachment-inject-key-collision` (E0034) |
| Every `from:` entry reads a key its source publishes | the `_every_entry_delivered` theorems | `invalid-inject-key` (E0156) for a component's own block, a connection's and an attachment's, with `provides-contract-unfulfilled` (E0055) for a declared key the Recipe does not publish. E0156 does not refuse an entry where the attachment's FeatureRecipe reads its own `inject` entries itself: **no check enforces the condition in that case.** An attachment rendering once for its boundary with no evaluation for the component does not arise: `boundary-scope-attachment-not-declared-at-a-boundary` (E0259) halts when no boundary holding the component declares it, and `feature-type-mismatch` (E0013) halts when the declarations of one attachment disagree on its Feature type. |
| A boundary-scope attachment is declared at a boundary that holds the component | the attachment theorems | `boundary-scope-attachment-not-declared-at-a-boundary` (E0259) |
| Contributions to one attachment name agree on its Feature type | `Emission.attachments_declared` | `feature-type-mismatch` (E0013) |
| A component's `inject` entry names a key | all inject theorems | `inject-entry-names-no-key` (E0396) |
| The record lists each component once (`Emission.ComponentsOnce`, field `ids_distinct`) | `Emission.edges_bijection`, `Order.edge_order`, `Order.build_enumeration_independent` | **No check enforces it.** The capture writes the keys of the ordered map flattening builds, so it holds by how the record is written; where two declarations would take one identity, `subsystem-component-identity-collision` (E0294) and `sub-aggregate-name-collision` (E0073) halt flattening before the record exists |

A condition that holds by construction of the record is not a check; if the capture were written differently, the theorem would no longer apply.

## What Ties the Model to the Compiler

A theorem about a model says nothing about the compiler until the two are compared. The comparison is a differential test:

1. A build run with the `verification` build tag captures a record of what the compiler computed: the components, the connection entries of the five authoring surfaces after templates, the attachments' inject blocks, each component's provides, the output paths with their producers.
2. The model reads the record and computes its own answer: the node list, the edge list, each inject pipe and `uses` view, the verdict on the output paths.
3. The test compares the two section by section and fails on the first difference, naming the Release.

The inputs are the corpus of example Releases and two generators of random inputs, one of random wiring and one of random compositions. A Release whose build halts compares only the sections its build reached; a build whose outcome differs from the one recorded for its row fails.

The comparison runs in two places:

- the `lean-model` job of the repository's full-checks workflow, which runs nightly when `main` has moved;
- the full test run before each release, which builds the proofs and runs the same tests.

### Scope of the comparison

The comparison bridges the **edges** and the **String Pipe**: the model computes the edge list from the connection entries and the inject pipes from the provides, and the compiler must agree. Two parts of the composition are not bridged and are covered by Go property tests instead:

- **flattening**: which component instances a composition holds, including how sub-aggregates and `active` resolve;
- **the Feature cascade**: which attachments each component carries, with their origins.

Their properties (every node is an authored active component; every edge is an authored connection, in author order; every attachment comes from an authored tier or a binding; a graph's bytes do not depend on map enumeration) are checked by `pgregory.net/rapid` tests over generated Aggregates and Releases, in the `internal/compiler/ir` package. A property test samples inputs; it is not a proof.

## Property Tests for the Built-in Plugins

Every built-in plugin has property tests, by kind.

| Kind | Properties | Tool |
| --- | --- | --- |
| Providers | rendering is identical across fresh instances and after interleaved calls; the render context rebuilds from its own record unchanged | Go, `rapid` |
| Parsers | parse, print, parse is stable; arbitrary bytes never panic | Go, `rapid` |
| Label transforms | a transform changes only labels, and is identical across fresh instances | Go, `rapid` |
| Governance, `cel` and `rego` | a verdict reports a verdict and nothing else; the same input gives the same bytes, also after an unrelated input; no byte sequence panics | Rust, `proptest` |
| Publishing linter | linting is repeatable, never panics, and reports only findings in the declared shape | Rust, `proptest` |

The same Go property tests exercise the compiler's core: the String Pipe, the assembled file set and the composition each have one beside the model.

## What Is Not Covered

- **The Go code itself.** The model is a separate statement of the core's behaviour; the differential test compares outputs, not code.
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
