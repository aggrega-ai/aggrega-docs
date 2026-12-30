# Embedded plugins

_Generated reference. Do not edit by hand — regenerate from the CLI's plugin listing._

Aggrega ships a set of Wasm plugins compiled directly into the CLI binary. These embedded built-ins resolve with no filesystem, cache, or network access, so a fresh binary has a working plugin set with nothing to install. Each row's Type is the socket the plugin implements, and its Capabilities are what it serves within that socket — the render targets a provider renders, or the source formats a parser reads, written `parse:<format>`. A socket that carries no capability axis, such as the linter and governance sockets, serves none and shows an em dash. Run `aggrega plugin list` to see this set in your own binary, or `aggrega plugin list -o json` for the full per-plugin detail.

The Version column is the version the build in front of you reports for each plugin: a tagged release build reports the release version, and a development build reports a development version with the commit it was built from. The catalog entity committed for a core plugin is a separate record, written when a release is cut and taken into the hub by the release sync, so between releases it names the previous release's version and agrees with the build again at the next one.

| Type | Name | Capabilities | Version |
| --- | --- | --- | --- |
| governance | `governance/cel` | — | `0.10.10 (commit 86b9a4a48)` |
| governance | `governance/label-injector` | — | `0.10.10 (commit 86b9a4a48)` |
| governance | `governance/rego` | — | `0.10.10 (commit 86b9a4a48)` |
| governance | `governance/selector-tagger` | — | `0.10.10 (commit 86b9a4a48)` |
| linter | `linter/publishing` | — | `0.10.10 (commit 86b9a4a48)` |
| parser | `parser/hcl` | parse:hcl | `0.10.10 (commit 86b9a4a48)` |
| parser | `parser/json` | parse:json | `0.10.10 (commit 86b9a4a48)` |
| parser | `parser/jsonc` | parse:jsonc | `0.10.10 (commit 86b9a4a48)` |
| parser | `parser/toml` | parse:toml | `0.10.10 (commit 86b9a4a48)` |
| parser | `parser/yaml` | parse:yaml | `0.10.10 (commit 86b9a4a48)` |
| provider | `provider/arm` | arm | `0.10.10 (commit 86b9a4a48)` |
| provider | `provider/cloudformation` | cloudformation | `0.10.10 (commit 86b9a4a48)` |
| provider | `provider/compose` | compose | `0.10.10 (commit 86b9a4a48)` |
| provider | `provider/helm` | helm | `0.10.10 (commit 86b9a4a48)` |
| provider | `provider/helm-chart` | helm-chart | `0.10.10 (commit 86b9a4a48)` |
| provider | `provider/terraform` | terraform | `0.10.10 (commit 86b9a4a48)` |
