---
example:
  level: authoring
  tier: authoring
  position: 13
  products: []
  shows: [catalog-authoring]
---

# A source read from disk, with a field written as a template

A Recipe's `source:` can be a structured block instead of a single path. This
example reads a Compose file that sits beside the Recipe, and writes one of the
block's other fields as a template over the Recipe's `locals:`. The source is
read from disk, so nothing is fetched for it.

The developer's Aggregate declares one `core/compute/server` and says nothing
about where its packaging comes from. The Manifest binds that type to the Recipe
in this example's own catalog.

## The source block

```yaml
# catalog/recipe/compose/web-from-file/1.0.0/recipe.yaml
locals:
  image_tag: '{{ last (splitList ":" .infra.image) }}'

source:
  url: ./compose.base.yaml
  image_tag: "{{ .locals.image_tag }}"
```

- **`url`** carries no transport scheme, so it names a path inside the Recipe's
  own directory. It is read from disk, and `aggrega pin` recorded the digest of
  `compose.base.yaml` in the `entity.lock` beside the Recipe, which a build
  compares before the file is read.
- **`image_tag`** is a field the block carries for the Recipe's own templates.
  Its template is evaluated against the Recipe's `locals:`, and the result reaches
  `valuesMapping:` as `.source.image_tag`.

The `valuesMapping:` writes that value into the service's labels, so the rendered
file, `dist/compose/docker-compose.yaml`, shows what the block's template produced
for this Release:

<!-- quotes: compose/docker-compose.yaml -->
```yaml
services:
  web:
    image: nginx:1.27.3
    labels:
      [… omitted: the labels every rendered document carries]
      example.source-image-tag: 1.27.3
    [… omitted: the network, the health check and the restart policy]
```

Change `infra.image` in `release.yaml` and the label follows it.

## Draft the example

You can build this example with the commands below, or [have your AI assistant build it for you](#with-an-ai-assistant).

Write the example into a new folder named after it:

```sh
aggrega draft --example offline-structured-source
```

It then prints the commands to run next. The first changes into the new folder:

```sh
cd offline-structured-source
```

## Build

```bash
aggrega build --release release.yaml --auto-pull
```

`--auto-pull` fills the lockfile the first build needs. The Recipe's source is
local, so the fill reaches no registry for it.

## Files

- `aggregate.yaml` — one `core/compute/server`.
- `manifest.yaml` — the server to the Recipe of this example.
- `release.yaml` — the image the server runs.
- `catalog/recipe/compose/web-from-file/1.0.0/recipe.yaml` — the Recipe with the
  structured source.
- `catalog/recipe/compose/web-from-file/1.0.0/compose.base.yaml` — the Compose
  file the source reads.
- `catalog/recipe/compose/web-from-file/1.0.0/entity.lock` — the pin of that file.
- `.aggrega-config.yaml` — the catalog search stack and the registry.
- `build-release.sh` — builds the Release, echoing the equivalent `aggrega build`
  command.

## With an AI assistant

An AI assistant [set up with Aggrega's tools](../../../ai-assistants/set-up.md)
can do the same: paste this prompt into it.

<!-- copyable -->

> Use the Aggrega tools only, and create no folder yourself. If the Workspace folder holds no `offline-structured-source` folder yet, call the `draft` tool once with `example` set to `offline-structured-source` and no `dir`: it writes the example into a new `offline-structured-source` folder. Then call the `build` tool with `workspace_root` set to `offline-structured-source`, `release` set to `release.yaml`, `auto_pull` set to true and `write` set to true. Tell me which files the build wrote; they are under `offline-structured-source/dist/`.
