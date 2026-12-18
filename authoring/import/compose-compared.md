# What Aggrega, Kompose and Compose Bridge write from one Compose file

Aggrega, Kompose and Docker's Compose Bridge each start from a Compose file and
write files for Kubernetes. This page runs all three on the same Compose file
and lists what each one reads, what it writes, and what it does with the file's
password, its volume and its published port. Every statement about a tool comes
from the run shown here, or from the tool's own documentation, quoted and linked.

Docker, Docker Compose and Kubernetes are marks of their owners; they name the
tools and formats here and imply nothing else.

## The Compose file

The file is in the
[import-compose-compared](../../language-reference/examples/import-compose-compared/README.md)
example: an API, the PostgreSQL database it keeps its notes in and a Redis
cache. Every image it names is published.

<!-- quotes: source/compose.yaml -->
```yaml
# A small notes service: its API, the PostgreSQL database it keeps the notes in,
# and the Redis cache in front of it.
name: notes

services:
  api:
    image: hub.aggrega.ai/tools/quickstart-web:1.1.0
    ports:
      - "8080:8080"
    environment:
      PGHOST: db
      PGPORT: "5432"
      PGUSER: notes
      PGDATABASE: notes
      PGPASSWORD: ${POSTGRES_PASSWORD}
      REDIS_HOST: cache
      REDIS_PORT: "6379"
    depends_on:
      - db
      - cache
  db:
    image: postgres:16
    environment:
      POSTGRES_USER: notes
      POSTGRES_DB: notes
      POSTGRES_PASSWORD: ${POSTGRES_PASSWORD}
    volumes:
      - db-data:/var/lib/postgresql/data
  cache:
    image: redis:7

volumes:
  db-data:
```

Three things in it are compared below: the password both the API and the
database read from `${POSTGRES_PASSWORD}`, the `db-data` volume, and the API's
published port 8080.

## The three tools side by side

| | Aggrega | Kompose | Compose Bridge |
|---|---|---|---|
| Version tested | 0.10.7 | 1.39.0 (`f90c0f540`) | Docker Compose 5.8.1, transformation image `docker/compose-bridge-kubernetes` v0.0.9 |
| Reads | the Compose file, and an answers file naming the Kubernetes Secret that holds the database's password | the Compose file | the Compose file |
| Command | `aggrega import`, then `aggrega build` | `kompose convert` | `docker compose bridge convert` |
| Writes | an Aggregate, a Release and a Manifest, and the 7 files a build of that Release renders in `dist/helm/` | 5 Kubernetes files | 14 files: 11 under `base/`, 3 under `overlays/desktop/` |
| Kinds written | 2 Deployments (`api`, `cache`), 1 StatefulSet (`db`), 4 Services | 3 Deployments, 1 Service, 1 PersistentVolumeClaim | Namespace, 3 Deployments, 4 Services, 1 PersistentVolumeClaim and 1 NetworkPolicy in `base/`; in the overlay a Service patch, a PersistentVolumeClaim patch and a Kustomization, beside the one in `base/` |
| The password | the `db` StatefulSet reads `POSTGRES_PASSWORD` from the key `value` of the Secret `notes-db-password`, the name the answers file gives; no Secret is written; the `api` Deployment sets `PGHOST` and `REDIS_HOST` and no other variable, and `release.yaml` lists the others, `PGPASSWORD` among them, in a comment; the import warns that `PGPASSWORD` is left undelivered | with the variable unset, `PGPASSWORD` and `POSTGRES_PASSWORD` entries with no value; with it set, the value is written as `value:` in both Deployments; no Secret is written | with the variable unset, `value: ""` for both; with it set, the value is written as `value:` in both Deployments; no Secret is written |
| The volume `db-data` | a `volumeClaimTemplates` entry named `data`, `ReadWriteOnce`, 10Gi, mounted at `/var/lib/postgresql/data` | a PersistentVolumeClaim `db-data`, `ReadWriteOnce`, 100Mi, mounted at `/var/lib/postgresql/data` | a PersistentVolumeClaim `db-db-data`, `ReadWriteOnce`, 100Mi, mounted at `/var/lib/postgresql/data`; the `desktop` overlay sets its storage class to `hostpath` |
| The port 8080 | the `api` container declares port 8080; the Service `api-default` is of type `ClusterIP` on 8080; Services for `db` and `cache` as well | the `api` container declares port 8080; a Service `api` exposes 8080; no Service for `db` or `cache`, which publish no port | the `api` container declares port 8080; Services `api` and `api-published` on 8080, and the `desktop` overlay sets `api-published` to `LoadBalancer`; Services for `db` and `cache` as well |

The Compose file sets no secret as such: it reads the password from a shell
variable, so each tool's row says what it did with that variable.

## What each tool says it does

Kompose's README: "`kompose` takes a [Compose Specification](https://compose-spec.io/)
file and translates it into Kubernetes resources." It adds that the transformation
of the Compose Specification format to Kubernetes resources manifest "may not be
exact" ([the README at the tested tag](https://github.com/kubernetes/kompose/tree/v1.39.0)).

Compose Bridge's documentation: "Compose Bridge includes a built-in transformation
that automatically converts your Compose configuration into a set of Kubernetes
manifests" ([Use the default Compose Bridge transformation](https://docs.docker.com/compose/bridge/usage/)).
That page lists what the transformation produces, Secrets among it, "designed for
local use in a testing environment"; the
[overview](https://docs.docker.com/compose/bridge/) describes the transformation
as an image that receives the resolved Compose model.
The Compose file above declares no Compose `secrets:`, and none was written.

Aggrega reads the Compose file with `aggrega import`, which writes Aggrega files
from it and deploys nothing; the files then go through `aggrega build`, which
renders them for the target the Manifest names. [Import](README.md) describes
the import, and [Import a Compose project](compose.md) walks it for Docker Compose.

## The runs

Each run starts from a copy of the file above, in a folder of its own, with
`POSTGRES_PASSWORD` unset; the rows above also say what happened with it set.

Aggrega, installed with the installer on the [Install](../../install.md) page at
version 0.10.7, with the target `helm`. The answers file, `import-answers.yaml`
from the example, names the Secret `notes-db-password`:

<!-- quotes: import-command -->
```bash
aggrega import compose.yaml --target helm
```

```bash
aggrega build --release release.yaml --auto-pull
```

The import wrote `aggregate.yaml`, `release.yaml`, `manifest.yaml` and
`.aggrega-import.json`, and the build wrote the 7 files in `dist/helm/`. Both
exited 0.

Among the import's warnings, one names the credential the helm draft leaves for
you to supply: the API reads the password through `PGPASSWORD`, and the
Kubernetes realization of `core/compute/server` takes a credential only as a
value written into the Deployment. On `--target arm` there is no such warning: the
draft attaches the secret to the API by reference, its `origin` left empty for the resource ID of the Azure Key
Vault secret, which is the answer the answers file takes on `arm`, and names `infra.overrides.identity_ids` in the
comment above the API's entry. The arm draft owes more values, and its build halts at each until it is
filled, naming the value and its fix: the placement's `delegated_subnet_id` and `private_dns_zone_id`, the
database server's name, `storage.size`, the secret's origin, the cache's `client_tls` and the vault's name. The
database component keeps the service name `db`, which the PostgreSQL Recipe for Azure refuses as a flexible
server name: rename it before building, as [Import a Compose project](compose.md) describes.

<!-- quotes: draft/import.txt -->
```text
warn: the variable PGPASSWORD of service api reads the secret POSTGRES_PASSWORD, and the draft does not deliver it: the Kubernetes realization of core/compute/server takes a credential only as a value written into the Deployment; PGPASSWORD is left in the comment above api in release.yaml for you to supply, and the rest of the draft is unchanged
```

Kompose, from the release binary `kompose-linux-amd64` of v1.39.0, whose SHA-256
`9a233e1e654f9cfb9ab179acc7d8b3082d509f3a3d3f587e46b095c1d183e538` is the one
the release publishes, writing into a folder that exists:

```bash
mkdir out
kompose convert -f compose.yaml -o out
```

It exited 0 and wrote the 5 files. It warned that `POSTGRES_PASSWORD` is not set
and defaults to a blank string, and that no Service is created for `cache` and
`db` because they specify no `ports`.

Compose Bridge, from the Docker Compose 5.8.1 release binary, installed as a CLI
plugin, whose SHA-256
`cf2713394ca63900da5d00e0be12045634cea93a504e1ab2f2ae24eed7f2d359` is the one the
release publishes, with the transformation image pinned by its digest:

```bash
docker compose bridge convert \
  -t docker/compose-bridge-kubernetes@sha256:091eefe4397ab6125a08810e5e00ca22cd1540ba306d3f22a00bb65db202e77b \
  -o out
```

It exited 0 and wrote the 14 files.
