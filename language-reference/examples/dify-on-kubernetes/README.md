---
example:
  level: start
  tier: catalog-only
  position: 47
  products: [core/ai-agent/dify, core/ai-agent/dify-worker, core/ai-agent/dify-worker-beat, core/ai-agent/dify-web, core/ai-agent/dify-sandbox, core/ai-agent/dify-plugin-daemon, core/ai-agent/dify-ssrf-proxy, core/ai-agent/dify-reverse-proxy, core/datastore/postgres, core/datastore/redis, core/datastore/weaviate, core/storage/s3-object-store]
  shows: [modules, boundaries, credentials, parameters, features, recipe-selection, guardrails]
---

# Dify on Kubernetes: the installation, with network policies, routes and an existing PostgreSQL

The Dify installation the catalog's `core/dify` module composes and an object
store for its files, built for Kubernetes with its five credentials read from
one Secret, then with network policies, one hostname through Dify's reverse
proxy with a Gateway API route or an Ingress, a PostgreSQL server that already
exists and two plugin runtimes.

[Run a Dify installation on Kubernetes](../../../authoring/kubernetes/dify.md)
walks this example: it runs the installation on a cluster from these files,
and says, for each of the other Releases, what the catalog writes and what it
does not.

## What it builds

The Aggregate imports `core/dify` whole and passes down its five credentials,
so each Release says where they come from: here, the Secret `dify-credentials`,
which holds all five, each under the data key `core/dify` names for it. Beside
the module it composes an object store, `core/storage/s3-object-store`, which
every Release wires to the API server and the worker: uploaded files, the
documents of a knowledge base and each workspace's private key are written by
one and read by the other. Every Release places the installation in the
boundary `platform`, in the namespace `dify`.

| Release | Manifest | what it adds | the build |
|---|---|---|---|
| `release.yaml` | `manifest.yaml` | the installation, reached through a port forward | completes |
| `release-marketplace.yaml` | `manifest.yaml` | `marketplace_enabled` on the API server, the worker and the scheduler, so the console installs plugins from Dify's marketplace | completes |
| `release-network-policies.yaml` | `manifest.yaml` | `core/caller-allowlist` and `core/egress-allowlist` on the module's components | completes |
| `release-one-hostname.yaml` | `manifest-one-hostname.yaml` | Dify's reverse proxy, which `aggregate-one-hostname.yaml` composes beside the module, wired to the API server, the console and the plugin runtime; `core/http-route` on the proxy alone, so the whole installation answers on one hostname | completes |
| `release-one-hostname-ingress.yaml` | `manifest-one-hostname.yaml` | the same, with `core/public-ingress` on the proxy | completes |
| `release-gateway-api.yaml` | `manifest-one-hostname.yaml` | `core/http-route` on the proxy for the API's hostname and on the console for the console's | completes |
| `release-ingress.yaml` | `manifest-one-hostname.yaml` | `core/public-ingress` on the same two | completes |
| `release-external-postgres.yaml` | `manifest-external-postgres.yaml` | the database as an existing server, through `helm/postgres-external` | completes |
| `release-external-redis.yaml` | `manifest-external-redis.yaml` | the cache as an existing server with a password, through `helm/redis-external`, and the credential on the four connections to it | completes |
| `release-external-redis-image.yaml` | `manifest-external-redis.yaml` | a container image on the cache, which an existing server does not take | halts |
| `release-plugin-replicas.yaml` | `manifest.yaml` | two plugin runtimes, with the object store wired to their `package_store` connection too | completes |
| `release-worker-callers.yaml` | `manifest.yaml` | a caller allowlist on the worker, which serves no port | halts |

## Draft the example

You can build this example with the commands below, or [have your AI assistant build it for you](#with-an-ai-assistant).

Write the example into a new folder named after it:

```sh
aggrega draft --example dify-on-kubernetes
```

It then prints the commands to run next. The first changes into the new folder:

```sh
cd dify-on-kubernetes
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
`./check.sh` builds every Release, checks each outcome, and compares the
blocks the guide quotes with what the builds wrote. It prints one line per
Release and one for the guide, and exits 0 only when each ended as the guide
describes:

```text
RELEASE                              EXIT  EXPECTED  VERDICT
----------------------------------------------------------------------------------------------------
release.yaml                         0     complete  OK: completed, as the guide shows
release-marketplace.yaml             0     complete  OK: completed, as the guide shows
release-network-policies.yaml        0     complete  OK: completed, as the guide shows
release-one-hostname.yaml            0     complete  OK: completed, as the guide shows
release-one-hostname-ingress.yaml    0     complete  OK: completed, as the guide shows
release-gateway-api.yaml             0     complete  OK: completed, as the guide shows
release-ingress.yaml                 0     complete  OK: completed, as the guide shows
release-external-postgres.yaml       0     complete  OK: completed, as the guide shows
release-external-redis.yaml          0     complete  OK: completed, as the guide shows
release-external-redis-image.yaml    1     halt      OK: halted with the expected refusal
release-plugin-replicas.yaml         0     complete  OK: completed, as the guide shows
release-worker-callers.yaml          1     halt      OK: halted with the expected refusal
authoring/kubernetes/dify.md         -     quotes    OK: names the tested versions and quotes what it marks

check: every build ended as expected, and the guide quotes what it marks.
```

## With an AI assistant

An AI assistant [set up with Aggrega's tools](../../../ai-assistants/set-up.md)
can do the same: paste this prompt into it.

<!-- copyable -->

> Use the Aggrega tools only, and create no folder yourself. If the Workspace folder holds no `dify-on-kubernetes` folder yet, call the `draft` tool once with `example` set to `dify-on-kubernetes` and no `dir`: it writes the example into a new `dify-on-kubernetes` folder. Then call the `build` tool with `workspace_root` set to `dify-on-kubernetes`, `release` set to `release.yaml`, `auto_pull` set to true and `write` set to true. Tell me which files the build wrote; they are under `dify-on-kubernetes/dist/`.
