---
example:
  level: start
  tier: catalog-only
  position: 48
  products: [core/ai-agent/aegra, core/datastore/postgres, core/datastore/redis]
  shows: [connections, credentials, recipe-selection, features, guardrails]
---

# A graph application on Kubernetes with Aegra: PostgreSQL, Redis, replicas and an existing database

A graph application served by Aegra, built for Kubernetes with the PostgreSQL
server Aegra keeps its data in and the Redis server its runs are queued on,
the database password read from a Secret; then with two replicas, with a
PostgreSQL server that already exists, and two Releases that halt: an Ingress
in front of a server whose configuration authenticates no request, and a
password on the connection to the cache.

[Run a graph application on Kubernetes with Aegra](../../../authoring/kubernetes/aegra.md)
walks this example: it builds the sample graph in `graph/` into an image,
runs it on a cluster from these files, and says, for each of the other
Releases, what the catalog writes and what it does not.

## What it builds

The Aggregate declares three components: `agent`, Aegra running the image the
Release names; `db`, PostgreSQL; and `cache`, Redis. Aegra reaches the
database and the cache through its two connections, and presents the same
database password PostgreSQL starts with, read from the Secret
`aegra-credentials` under the data key `db-password`. Every Release places the
three components in the boundary `platform`.

| Release | Manifest | what it adds | the build |
|---|---|---|---|
| `release.yaml` | `manifest.yaml` | Aegra, PostgreSQL and Redis, reached through a port forward | completes |
| `release-replicas.yaml` | `manifest.yaml` | two Aegra replicas, which apply the database migrations before they start | completes |
| `release-external-postgres.yaml` | `manifest-external-postgres.yaml` | the database as an existing server, through `helm/postgres-external` | completes |
| `release-ingress.yaml` | `manifest.yaml` | `core/public-ingress` on Aegra, whose sample configuration authenticates no request | halts |
| `release-cache-credential.yaml` | `manifest.yaml` | a password credential on the connection to the cache, which has no slot for it | halts |

The folder `graph/` holds the sample graph and what builds it into an image:
`agent.py`, a graph with one node that calls no model; `aegra.json`, which
names it to Aegra; `pyproject.toml`, which pins the Aegra release the image
runs; and the `Dockerfile`.

## Draft the example

You can build this example with the commands below, or [have your AI assistant build it for you](#with-an-ai-assistant).

Write the example into a new folder named after it:

```sh
aggrega draft --example aegra-on-kubernetes
```

It then prints the commands to run next. The first changes into the new folder:

```sh
cd aegra-on-kubernetes
```

## Build

The workspace reads the standard-library catalog from the hub registry
`.aggrega-config.yaml` names.

```bash
aggrega build --release release.yaml --auto-pull
```

Each other Release builds the same way, named in place of `release.yaml`.

In a checkout of the documentation repository, which holds the shared build
helper a copy written by `aggrega draft --example` does not carry,
`./check.sh` builds every Release, checks each outcome, checks that
`graph/pyproject.toml` pins the Aegra version the guide names, and compares
the blocks the guide quotes with what the builds wrote. It prints one line per
Release, one for the pinned version and one for the guide, and exits 0 only
when each ended as the guide describes:

```text
RELEASE                              EXIT  EXPECTED  VERDICT
----------------------------------------------------------------------------------------------------
release.yaml                         0     complete  OK: completed, as the guide shows
release-replicas.yaml                0     complete  OK: completed, as the guide shows
release-external-postgres.yaml       0     complete  OK: completed, as the guide shows
release-ingress.yaml                 1     halt      OK: halted with the expected refusal
release-cache-credential.yaml        1     halt      OK: halted with the expected refusal
graph/pyproject.toml                 -     version   OK: pins aegra-cli and aegra-api to the version the guide names
authoring/kubernetes/aegra.md        -     quotes    OK: names the tested version and quotes what it marks

check: every build ended as expected, graph/pyproject.toml pins the tested Aegra, and the guide quotes what it marks.
```

## With an AI assistant

An AI assistant [set up with Aggrega's tools](../../../ai-assistants/set-up.md)
can do the same: paste this prompt into it.

<!-- copyable -->

> Use the Aggrega tools only, and create no folder yourself. If the Workspace folder holds no `aegra-on-kubernetes` folder yet, call the `draft` tool once with `example` set to `aegra-on-kubernetes` and no `dir`: it writes the example into a new `aegra-on-kubernetes` folder. Then call the `build` tool with `workspace_root` set to `aegra-on-kubernetes`, `release` set to `release.yaml`, `auto_pull` set to true and `write` set to true. Tell me which files the build wrote; they are under `aegra-on-kubernetes/dist/`.
