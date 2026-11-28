---
example:
  level: advanced
  tier: importers
  position: 13
  products: [core/datastore/postgres, core/compute/function]
  shows: [import, cloud-infrastructure, connections]
---

# Import a Terraform configuration — a PostgreSQL module, a Lambda function module and a mail configuration set

A Terraform configuration for AWS — the published RDS module declaring a
PostgreSQL instance, the published Lambda module declaring a function that reads
the instance's address, an Amazon SES configuration set, and a VPC the others
are meant to run in — drafted into Aggrega files by `aggrega import`: the two
modules mapped to the standard library's Components, the configuration set,
which no catalog Component stands for, drafted from the configuration, and the
VPC left to the operator. The build writes one Terraform root configuration that
composes each component as a child module. The two Recipes that run the
published modules fetch their sources, so the pull needs network access to
`github.com` as well as the catalog.

[Import a Terraform configuration](../../../authoring/import/terraform.md) walks
it step by step: the command, the files it writes and why each line is there,
the values the draft leaves for you, the build, and the configuration it writes.
This folder holds each stage of that walkthrough:

| folder or file | what it holds |
|---|---|
| `source/` | the `.aggrega-config.yaml` that makes the folder a workspace, and `orders/`: the configuration `main.tf`, its variable file `terraform.tfvars`, the dependency lock file `.terraform.lock.hcl`, and `import-answers.yaml`, which answers the two values the import owes, the function's runtime and image |
| `draft/` | the files `aggrega import orders` wrote, unchanged, `release.lock` left out, and what it printed: `stdout.txt` on standard output, `import.txt` on standard error. The drafted Release validates and builds as it is, with the answers written into it |

The lock file is written by hand for this example and holds no hashes; a lock
file `terraform init` writes holds them, and the import reads only the version
and the constraint.

In a checkout of the documentation repository, `check.sh` runs the import
again, compares what it writes and prints with `draft/`, compares the blocks
the walkthrough quotes with these files, and validates and builds the drafted
Release. It needs the standard-library catalog
([where to get one](../../../authoring/import/README.md#how-an-import-runs))
checked out beside this repository, or its directory named in
`AGGREGA_CATALOG_DIRS`.

## Draft the example

You can run this example's import with the commands below, or
[have your AI assistant run it for you](#with-an-ai-assistant).

Write the example into a new folder named after it:

```sh
aggrega draft --example import-terraform
```

It then prints the commands to run next. The first changes into the new folder:

```sh
cd import-terraform
```

## Build

The import drafts the Aggrega files beside the configuration, in `source/`. It
weighs the configuration against the standard-library catalog and drafts for the
`terraform` target, the importer's default, so the Release names the Manifest it
needs. It reads the two answers in `orders/import-answers.yaml`, the function's
runtime and image, and then pulls what the drafted Release depends on:

```sh
cd source
aggrega import orders
```

The drafted Release validates and builds as it is:

```sh
aggrega build --release release.yaml --auto-pull
```

The build writes `dist/terraform/aggrega.modules.tf` and one directory under
`dist/terraform/modules/` for each component; applying them is in the
walkthrough linked above.

## With an AI assistant

An AI assistant [set up with Aggrega's tools](../../../ai-assistants/set-up.md)
can do the same: paste this prompt into it.

<!-- copyable -->

> Use the Aggrega tools only, and create no folder yourself. If the Workspace folder holds no `import-terraform` folder yet, call the `draft` tool once with `example` set to `import-terraform` and no `dir`: it writes the example into a new `import-terraform` folder. Then call the `import` tool with `workspace_root` set to `import-terraform/source` and `source` set to `orders`: it writes its drafts into `import-terraform/source` and pulls what they need. Then call the `build` tool with `workspace_root` set to `import-terraform/source`, `release` set to `release.yaml`, `auto_pull` set to true and `write` set to true. Tell me which files the build wrote; they are under `import-terraform/source/dist/`.
