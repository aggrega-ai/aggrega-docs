---
example:
  level: start
  tier: importers
  position: 14
  products: [core/datastore/postgres, core/datastore/redis]
  shows: [import, connections, credentials]
---

# Import a Compose project for Kubernetes — the file three tools convert

A Compose file running an API, the PostgreSQL database it keeps its notes in
and a Redis cache, imported with `aggrega import --target helm` and built into
Kubernetes files. Every image it names is published, so Aggrega, Kompose and
Docker's Compose Bridge can each read it.

[What Aggrega, Kompose and Compose Bridge write from one Compose file](../../../authoring/import/compose-compared.md)
shows what each of the three writes from it. This folder holds Aggrega's side:

| folder or file | what it holds |
|---|---|
| `source/` | the Compose project, `compose.yaml`, the `.aggrega-config.yaml` that makes the folder a workspace, and `import-answers.yaml`, the name of the Kubernetes Secret the database's password is read from |
| `draft/` | the files `aggrega import compose.yaml --target helm` wrote, unchanged, and what it printed: `stdout.txt` on standard output, `import.txt` on standard error |

In a checkout of the documentation repository, `check.sh` runs the import
again, compares what it writes and prints with `draft/`, compares the blocks
the page quotes with these files, and validates and builds what the import
wrote. It needs the standard-library catalog
([where to get one](../../../authoring/import/README.md#how-an-import-runs))
checked out beside this repository, or its directory named in
`AGGREGA_CATALOG_DIRS`.

## Draft the example

Write the example into a new folder named after it:

```sh
aggrega draft --example import-compose-compared
```

It then prints the commands to run next. The first changes into the new folder:

```sh
cd import-compose-compared
```

## Build

The import drafts the Aggrega files beside the project, in `source/`, and pulls
what the drafted Release depends on, so the build follows at once:

```sh
cd source
aggrega import compose.yaml --target helm
aggrega build --release release.yaml
```

The build writes the Kubernetes files under `dist/helm/`.
