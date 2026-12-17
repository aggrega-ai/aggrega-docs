# Run a graph application on Kubernetes with Aegra

Aggrega builds Kubernetes manifests that run your LangGraph application on
your own cluster with [Aegra](https://github.com/aegra/aegra), an open-source
server that serves the graphs an image carries over the API the LangGraph SDK
calls: assistants, threads and runs. Beside it run the PostgreSQL server Aegra
keeps its data in and the Redis server its runs are queued on. This guide goes
from a folder holding a graph to a server on your cluster answering a run,
then answers the questions a cluster raises: a PostgreSQL server you already
run, Redis and more than one replica, what each replica runs, and publishing
the API through an Ingress. Where the catalog writes what a question needs,
the section shows the Release and what its build writes; where it does not,
the section says what is missing and what the build does instead.

This guide is tested against Aegra 0.14.0, the version the example's
`graph/pyproject.toml` pins for the image;
[Aegra's licence at that version](https://github.com/aegra/aegra/blob/v0.14.0/LICENSE)
is the Apache License, Version 2.0, and [Licences](#licences) lists those of
the packages around it.

Every file and every block of build output below comes from the
[aegra-on-kubernetes](../../language-reference/examples/aegra-on-kubernetes/README.md)
example, whose check script builds each Release this guide shows and compares
the quoted blocks with what the builds write. To draft Aggrega files from the
configuration of an application you already have, see
[Import a LangGraph application](../import/langgraph.md), which runs the graph
in an image of your own as the catalog's `core/ai-agent/langgraph` Component,
on Docker Compose or Kubernetes.

## Write the files

Write the example into a new folder named after it:

<!-- quotes: command-draft -->
```bash
aggrega draft --example aegra-on-kubernetes
```

It then prints the commands to run next. The first changes into the new folder:

<!-- quotes: command-enter -->
```bash
cd aegra-on-kubernetes
```

The folder holds a sample graph in `graph/`, the files below, and the
Releases each section of this guide builds. You can also write them yourself,
in a folder holding an `.aggrega-config.yaml` that makes it a workspace
reading the catalog from the hub registry:

<!-- quotes: .aggrega-config.yaml -->
```yaml
# The workspace key marks this directory as the workspace root, so a build run
# here writes dist/ beside this file.
workspace: {}
# The hub registry supplies every catalog entity this workspace does not
# carry itself.
default_registry: hub.aggrega.ai
```

## Build the graph into an image

Aegra publishes no image of its own to run unchanged: the image is your
graph, built on Aegra. The sample graph has one node, which answers the last
message with the number of words it holds. It calls no model, so it runs with
no key:

<!-- quotes: graph/agent.py -->
```python
"""A graph with one node, which answers the last message with the number of
words it holds. It calls no model, so it runs with no key."""

from langchain_core.messages import AIMessage
from langgraph.graph import END, START, MessagesState, StateGraph


def count_words(state: MessagesState) -> dict:
    """Answers the last message with the number of words it holds."""
    messages = state["messages"]
    words = len(str(messages[-1].content).split()) if messages else 0
    return {"messages": [AIMessage(content=f"Words in your message: {words}.")]}


graph = (
    StateGraph(MessagesState)
    .add_node("count_words", count_words)
    .add_edge(START, "count_words")
    .add_edge("count_words", END)
    .compile()
)
```

`aegra.json`, Aegra's configuration file, names each graph the server serves,
under the id a client asks for it by, `agent`:

<!-- quotes: graph/aegra.json -->
```json
{
  "graphs": {
    "agent": {
      "path": "./agent.py:graph",
      "description": "Answers the last message with the number of words it holds."
    }
  }
}
```

`pyproject.toml` names what the image installs: Aegra, pinned to the tested
release, and LangGraph:

<!-- quotes: graph/pyproject.toml -->
```toml
[project]
name = "agent"
version = "1.0.0"
description = "A graph served by Aegra."
requires-python = ">=3.12"
dependencies = [
    # The Aegra release the image runs. aegra-cli provides the aegra command
    # and accepts any aegra-api of the same minor release, so both are pinned.
    "aegra-cli==0.14.0",
    "aegra-api==0.14.0",
    "langgraph>=1.2.16",
]
```

The `Dockerfile` follows the stages of the Dockerfile `aegra init` writes for
a new project
([Aegra's project template](https://github.com/aegra/aegra/blob/v0.14.0/libs/aegra-cli/src/aegra_cli/templates/__init__.py)),
for a folder holding the graph and `pyproject.toml` at its root. It copies no
lock file and builds no `src/` package: uv installs the dependencies
`pyproject.toml` names, and the image copies `agent.py` beside `aegra.json`:

<!-- quotes: graph/Dockerfile -->
```dockerfile
FROM python:3.12-slim-bookworm AS base
[… omitted: the environment, the working directory /app and the user app the server runs as]
FROM base AS builder

COPY --from=ghcr.io/astral-sh/uv:0.10.0 /uv /bin/uv
[… omitted: the build tools uv compiles packages with]
# pyproject.toml declares no build system, so uv installs the dependencies
# it names and nothing else.
COPY pyproject.toml ./
RUN uv sync --no-dev --compile-bytecode

FROM base AS final
[… omitted: the libraries the server needs at run time]
COPY --from=builder /app/.venv /app/.venv
COPY aegra.json agent.py ./

ENV PATH="/app/.venv/bin:$PATH"

EXPOSE 2026

USER app

CMD ["aegra", "serve"]
```

Build the image from the folder and push it to a registry your cluster pulls
from, under a name of your own in place of `ghcr.io/example/agent:1.0.0`, here
and in each Release:

<!-- quotes: command-image -->
```bash
docker build -t ghcr.io/example/agent:1.0.0 graph
docker push ghcr.io/example/agent:1.0.0
```

For your own application, put its graphs in the folder, name each in
`aegra.json`, add the packages they import to `pyproject.toml`, such as a
model provider's, and copy them into the image beside `agent.py`.

## The Aggrega files

`aggregate.yaml` declares three components: `agent`, Aegra running the image
the Release names; `db`, PostgreSQL; and `cache`, Redis. Aegra reaches the
database through its `database` connection and the cache through its `cache`
connection. The database password is a parameter, attached both to the
database, which starts with it, and to Aegra's connection to it, which
presents it, so the Release says where it comes from:

<!-- quotes: aggregate.yaml -->
```yaml
apiVersion: aggrega.ai/v1beta1
kind: Aggregate
metadata:
  name: aegra-on-kubernetes
[… omitted: the version and the description]
spec:
  parameters:
    [… omitted: the comment above the parameter]
    db_password:
      type: string
      required: true
      minLength: 1
      [… omitted: the description]
  components:
    db:
      type: core/datastore/postgres
      features:
        password:
          type: core/referenced-secret
          values:
            origin: "{{ .parameters.db_password }}"
            key: db-password
    cache:
      type: core/datastore/redis
    # The image the Release names runs the graph on Aegra.
    agent:
      type: core/ai-agent/aegra
      uses:
        database:
          db:
            target: db
            # The same password, presented by Aegra.
            features:
              credential:
                type: core/referenced-secret
                values:
                  origin: "{{ .parameters.db_password }}"
                  key: db-password
        cache:
          cache:
            target: cache
```

`manifest.yaml` maps each component to its Helm Recipe, and
`core/referenced-secret`, the Feature the password is attached through, to the
realization that reads it from a Secret already in the namespace. It also maps
the Feature the Ingress section attaches:

<!-- quotes: manifest.yaml -->
```yaml
apiVersion: aggrega.ai/v1beta1
kind: Manifest
metadata:
  name: aegra-on-kubernetes
[… omitted: the version and the description]
spec:
  mappings:
    components:
      type:
        core/ai-agent/aegra: helm/aegra
        core/datastore/postgres: helm/postgres
        core/datastore/redis: helm/redis
    features:
      type:
        core/referenced-secret: helm/k8s-existing-secret
        core/public-ingress: helm/public-ingress
```

`release.yaml` names the Secret the password is read from,
`aegra-credentials`, places the three components in a boundary, `platform`,
and names the image:

<!-- quotes: release.yaml -->
```yaml
apiVersion: aggrega.ai/v1beta1
kind: Release
metadata:
  name: aegra-on-kubernetes
  environment: production
  version: "1.0.0"
spec:
  aggregate: aegra-on-kubernetes
  manifest: aegra-on-kubernetes
  # The database password is read from the Secret aegra-credentials, under the
  # data key db-password.
  parameters:
    db_password: aegra-credentials
  boundaries:
    platform:
      components:
        db: {}
        cache: {}
        agent:
          infra:
            # The image built from graph/, in a registry the cluster pulls
            # from: name yours here.
            image: ghcr.io/example/agent:1.0.0
```

## Run it

The cluster needs a default storage class: the database claims a volume and
names no class. Create the namespace, and the Secret holding the database
password under the data key `db-password`, with a random value:

<!-- quotes: command-secret -->
```bash
kubectl create namespace aegra
kubectl create secret generic aegra-credentials -n aegra \
  --from-literal=db-password="$(openssl rand -hex 32)"
```

The value is generated inside the command and goes straight to the cluster,
so it is written in no file.

Build:

<!-- quotes: command-build-release -->
```bash
aggrega build --release release.yaml --auto-pull
```

<!-- quotes: output:release.txt -->
```text
Pull complete: release.lock (entities=12, source_artifacts=0, external_inputs=0)
  notice: LINT: Feature "core/referenced-secret" at core/referenced-secret:1.0.0 declares property "origin" in both values: and infra: pillars (path: origin)
[… omitted: the total build time, which differs per run]
Build completed: 7 files written to <workspace>/dist
```

`<workspace>` stands for your folder. `--auto-pull` resolves the catalog
entities the Release reaches and records them in `release.lock`, which later
builds read with no flag. The `notice` line is advisory: the secret Feature
accepts its `origin` from the Aggregate's `values` or the Release's `infra`,
and the notice reports that one leaf is declared in both. It changes no
verdict.

The build writes a workload and its Services for each of the three
components under `dist/boundaries/platform/helm/`. Aegra's Deployment runs the
image with `aegra serve`, the command Aegra's documentation gives a pod
("Use `aegra serve` as the container command in your pod spec", in its
[Deployment](https://github.com/aegra/aegra/blob/v0.14.0/docs/guides/deployment.mdx)
guide),
hands it the database's address, user and database, its password from
`aegra-credentials`, and the cache's address, and probes the two health
routes Aegra serves:

<!-- quotes: release:boundaries/platform/helm/agent-deployment.yaml -->
```yaml
spec:
  replicas: 1
[… omitted: the selector and the pod's labels]
    spec:
      containers:
        - name: main
          image: ghcr.io/example/agent:1.0.0
          command:
            - aegra
            - serve
          ports:
            - name: http
              containerPort: 2026
          env:
            - name: POSTGRES_PASSWORD
              valueFrom:
                secretKeyRef:
                  name: aegra-credentials
                  key: db-password
            - name: PORT
              value: "2026"
            - name: POSTGRES_HOST
              value: db-default
            - name: POSTGRES_PORT
              value: "5432"
            - name: POSTGRES_USER
              value: appuser
            - name: POSTGRES_DB
              value: appdb
            - name: REDIS_BROKER_ENABLED
              value: "true"
            - name: REDIS_URL
              value: redis://cache-default:6379/0
[… omitted: the container's CPU and memory, 500m and 1Gi]
          livenessProbe:
            httpGet:
              path: /live
              port: http
          readinessProbe:
            httpGet:
              path: /ready
              port: http
      terminationGracePeriodSeconds: 40
```

With one replica, Aegra applies its database migrations as it starts. Apply
into the namespace, then wait for each workload to report its pods ready:

<!-- quotes: command-apply -->
```bash
kubectl apply -n aegra -f dist/boundaries/platform/helm/
kubectl get deploy,sts -n aegra -o name | xargs -n1 kubectl rollout status -n aegra --timeout=15m
```

Forward a local port to Aegra's Service, `agent-default`, and leave the
command running in a terminal of its own:

<!-- quotes: command-forward -->
```bash
kubectl port-forward -n aegra svc/agent-default 2026:2026
```

Aegra answers `/info` with its name and the version it runs, under `version`:

<!-- quotes: command-info -->
```bash
curl -sS http://127.0.0.1:2026/info
```

Then run the graph. `assistant_id` names the graph by its id in `aegra.json`,
and a run that names no thread runs on a thread of its own, which Aegra
deletes once the run ends:

<!-- quotes: command-run -->
```bash
curl -sS -X POST http://127.0.0.1:2026/runs/wait -H 'Content-Type: application/json' \
  -d '{"assistant_id": "agent", "input": {"messages": [{"role": "user", "content": "How many words are in this message?"}]}}'
```

The answer holds the graph's messages, the last of them its reply:
`Words in your message: 7.`

## PostgreSQL

Aegra keeps its assistants, threads and runs, and the graphs' checkpoints, in
the database. In `release.yaml` the database runs in the cluster, as a
StatefulSet, started with the password from `aegra-credentials`, with the
PostgreSQL Component's default user, `appuser`, and database, `appdb`.

It can also be a server you already run. A second Manifest,
`manifest-external-postgres.yaml`, maps `core/datastore/postgres` to
`helm/postgres-external`, which runs no database:

<!-- quotes: manifest-external-postgres.yaml -->
```yaml
        # The referenced realization: it runs no database and points Aegra at
        # the server the Release names.
        core/datastore/postgres: helm/postgres-external
```

and its Release names that Manifest and the address the server answers on, on
the `db` component:

<!-- quotes: release-external-postgres.yaml -->
```yaml
  manifest: aegra-on-kubernetes-external-postgres
[… omitted: the parameters and the boundary, as in release.yaml]
        # The address the existing PostgreSQL server answers on.
        db:
          infra:
            overrides:
              host: postgres.example.com
```

<!-- quotes: command-build-release-external-postgres -->
```bash
aggrega build --release release-external-postgres.yaml --auto-pull
```

The build writes an `ExternalName` Service in place of the database:

<!-- quotes: release-external-postgres:boundaries/platform/helm/db-service.yaml -->
```yaml
spec:
  type: ExternalName
  externalName: postgres.example.com
  ports:
    - port: 5432
```

and Aegra reaches the server at that address, as `appuser`, with the password
read from `aegra-credentials`:

<!-- quotes: release-external-postgres:boundaries/platform/helm/agent-deployment.yaml -->
```yaml
            - name: POSTGRES_PASSWORD
              valueFrom:
                secretKeyRef:
                  name: aegra-credentials
                  key: db-password
            - name: PORT
              value: "2026"
            - name: POSTGRES_HOST
              value: postgres.example.com
            - name: POSTGRES_PORT
              value: "5432"
            - name: POSTGRES_USER
              value: appuser
            - name: POSTGRES_DB
              value: appdb
```

On the server, create the user `appuser` and the database `appdb` it owns, or
set `user` and `database` under the `db` component's `values` in the
Aggregate to name others, and put the user's password in `aegra-credentials`
under `db-password`. Aegra creates its tables in that database as it starts.

## Redis and more than one replica

Every Release here wires the cache, so Aegra queues its runs on Redis:
`REDIS_BROKER_ENABLED` is `true` and `REDIS_URL` names the cache's Service.
Aegra's Deployment guide says of Redis:

> For production workloads, add a managed Redis instance. This enables the
> worker job queue, cross-instance SSE streaming, and crash recovery.

and that without it runs execute as in-process asyncio tasks, which suits a
single instance.

More replicas of the server share that queue. `release-replicas.yaml` asks
for two:

<!-- quotes: release-replicas.yaml -->
```yaml
        agent:
          infra:
            # The image built from graph/, in a registry the cluster pulls
            # from: name yours here.
            image: ghcr.io/example/agent:1.0.0
            # Two Aegra servers, sharing the runs queued on the cache.
            replicas: 2
```

<!-- quotes: command-build-release-replicas -->
```bash
aggrega build --release release-replicas.yaml --auto-pull
```

With more than one replica, each pod applies the migrations before its
server starts, in an init container running `aegra db upgrade` from the same
image with the same database settings, and the server starts with its own
start-up migrations off:

<!-- quotes: release-replicas:boundaries/platform/helm/agent-deployment.yaml -->
```yaml
spec:
  replicas: 2
[… omitted: the selector, the pod's labels, and the server's image, command, port and the variables release.yaml gives it]
            - name: RUN_MIGRATIONS_ON_STARTUP
              value: "false"
[… omitted: the server's CPU, memory and probes]
      initContainers:
        - name: migrations
          image: ghcr.io/example/agent:1.0.0
          command:
            - aegra
            - db
            - upgrade
          env:
            - name: POSTGRES_PASSWORD
              valueFrom:
                secretKeyRef:
                  name: aegra-credentials
                  key: db-password
            - name: POSTGRES_HOST
              value: db-default
```

The same guide advises this for several pods: "Set
`RUN_MIGRATIONS_ON_STARTUP=false` and run `aegra db upgrade` once per release
from a Helm pre-upgrade Job or init container."

**What the catalog does not offer: a Redis server that asks for a password.**
Aegra's connection to the cache has no slot for a credential. A Release that
attaches one halts the build, saying that the socket declares no slots:

<!-- quotes: release-cache-credential.yaml -->
```yaml
          # The connection to the cache has no slot for a password.
          uses:
            cache:
              cache:
                features:
                  credential:
                    type: core/referenced-secret
                    infra:
                      origin: aegra-cache
```

<!-- quotes: command-build-release-cache-credential -->
```bash
aggrega build --release release-cache-credential.yaml --auto-pull
```

<!-- quotes: output:release-cache-credential.txt -->
```text
[OPS_ERROR E0315] .spec.boundaries.platform.components.agent.uses.cache.cache
  a connection carries an attachment under a name its socket declares no slot for (Release aegra-on-kubernetes-cache-credential, at .spec.boundaries.platform.components.agent.uses.cache.cache, "credential", on the connection "cache", through socket "cache", of component "agent"). The socket declares no slots, so no connection wired through it carries an attachment: remove the attachment, or declare the slot in the socket's featuresSchema on the Component.
connection attachment slots: 1 connection attachment(s) under a name no slot declares
```

So every Release here runs the Redis server the Aggregate declares with
nothing attached to its own password slot, which `core/datastore/redis`
describes as "unattached, the cache runs without authentication".

## What each replica runs

Each replica runs the API and its own worker loops, which take runs off the
queue. Aegra's worker architecture guide describes them
([Worker architecture](https://github.com/aegra/aegra/blob/v0.14.0/docs/guides/worker-architecture.mdx)):

> Each instance runs multiple worker loops (default 3), and each worker loop
> handles up to `N_JOBS_PER_WORKER` concurrent runs (default 10) via an
> asyncio semaphore.

and of adding capacity:

> Every instance is stateless — add more instances behind a load balancer to
> increase capacity. All instances share the same Redis and PostgreSQL
> backends.

The build sets neither `WORKER_COUNT` nor `N_JOBS_PER_WORKER`, so each
replica runs Aegra's defaults, and more capacity is more replicas, as in
`release-replicas.yaml`.

## Ingress

`core/public-ingress` publishes a server on a hostname through the cluster's
Ingress controller. `release-ingress.yaml` attaches it to Aegra:

<!-- quotes: release-ingress.yaml -->
```yaml
          features:
            ingress:
              type: core/public-ingress
              infra:
                control_plane_present: true
                host: aegra.example.com
                service_port_name: http
                tls_secret: aegra-tls
```

<!-- quotes: command-build-release-ingress -->
```bash
aggrega build --release release-ingress.yaml --auto-pull
```

The build halts:

<!-- quotes: output:release-ingress.txt -->
```text
[… omitted: the same refusal, reported while the pull records the entities]
Pull complete: release-ingress.lock (entities=12, source_artifacts=0, external_inputs=0)
[… omitted: a line on what the pull could not record, and the notice shown above]
[DEVELOPER_ERROR E0033]
  Component/Feature assertions
[… omitted: the start of the line, which names the template the refusal comes from]
```

and the end of its last line reads:

> "agent" publishes its routes through its core/public-ingress attachment
> ingress, and Aegra's routes answer any caller unless its aegra.json names an
> authentication handler: set infra.routes_authenticated to true on it in the
> Release, once Aegra authenticates every request its routes take, or remove
> the attachment

The sample's `aegra.json` names no authentication handler, so the build
writes nothing. Aegra's authentication is code of yours, named in
`aegra.json`; its documentation
([Authentication](https://github.com/aegra/aegra/blob/v0.14.0/docs/guides/authentication.mdx))
says:

> Aegra supports flexible authentication through configurable auth handlers.
> You write a Python function that verifies credentials and returns user data
> — Aegra handles the rest.

and of the handler:

> Your `authenticate` handler is the only gate.

Write a handler that rejects every request it does not trust, name it in
`aegra.json` under `auth`, build and push the image again, and then set
`routes_authenticated: true` under the `agent` component's `infra` in the
Release, beside `image`, as the refusal says. Until then, reach the API
through the port forward in [Run it](#run-it).

## Licences

Your graph is written with LangGraph, and the image runs it on Aegra.
[Aegra's licence](https://github.com/aegra/aegra/blob/v0.14.0/LICENSE) is the
Apache License, Version 2.0. PyPI's metadata for the packages the LangGraph
library is published in gives these licences:

| Package | PyPI's summary | Licence |
|---|---|---|
| [`langgraph` 1.3.4](https://pypi.org/pypi/langgraph/1.3.4/json) | "Building stateful, multi-actor applications with LLMs" | `MIT` |
| [`langgraph-cli` 0.5.2](https://pypi.org/pypi/langgraph-cli/0.5.2/json) | "CLI for interacting with LangGraph API" | `MIT` |
| [`langgraph-sdk` 0.4.17](https://pypi.org/pypi/langgraph-sdk/0.4.17/json) | "SDK for interacting with LangGraph API" | `MIT` |
| [`langgraph-checkpoint-postgres` 3.3.0](https://pypi.org/pypi/langgraph-checkpoint-postgres/3.3.0/json) | "Library with a Postgres implementation of LangGraph checkpoint saver." | `MIT` |
| [`langgraph-api` 0.20.4](https://pypi.org/pypi/langgraph-api/0.20.4/json) | none given | `Elastic-2.0` |
| [`langgraph-runtime-inmem` 0.39.1](https://pypi.org/pypi/langgraph-runtime-inmem/0.39.1/json) | "In-memory runtime for the LangGraph API server; installs langgraph-api[inmem]." | `Elastic-2.0` |

The first four give the licence as `license_expression`, the last two as
`license`.

LangChain's documentation for running its Agent Server on your own
infrastructure,
[Deploy standalone Agent Servers](https://docs.langchain.com/langsmith/deploy-standalone-server),
lists among the variables it needs "`LANGGRAPH_CLOUD_LICENSE_KEY`: LangSmith
license key. This will be used to authenticate ONCE at server start up.", and
among its requirements "Egress to `https://beacon.langchain.com` from your
network. This is required for license verification and usage reporting if not
running in air-gapped mode." Its
[Self-hosted LangSmith](https://docs.langchain.com/langsmith/self-hosted) page
says: "Self-hosted LangSmith is an add-on to the Enterprise plan designed for
LangChain’s largest, most security-conscious customers." Its
[data plane](https://docs.langchain.com/langsmith/data-plane) page says:
"Agent Server is automatically configured to perform license key validation."

The image built from `graph/` installs `aegra-cli` and `aegra-api` at the
tested version, and with them `langgraph`, `langgraph-sdk` and
`langgraph-checkpoint-postgres`, which `aegra-api` requires; it installs
neither `langgraph-api` nor `langgraph-runtime-inmem`. A package your own
graphs add to `pyproject.toml` carries its own licence.

## Moving to a newer Aegra

The image carries Aegra, at the release `graph/pyproject.toml` pins:

<!-- quotes: graph/pyproject.toml -->
```toml
    "aegra-cli==0.14.0",
    "aegra-api==0.14.0",
```

To run another release, change both pins to it, build and push the image
under a new tag, name that tag in the Release's `image`, then build and apply
as in [Run it](#run-it). The Recipe hands Aegra the variables, port and probes
the tested release reads; read a newer release's notes for any it changes.

## Remove it

Deleting the namespace removes the server, the database, the volume the
database claimed and the Secret:

<!-- quotes: command-remove -->
```bash
kubectl delete namespace aegra
```
