# What Aggrega, Kompose and Compose Bridge write from one Compose file

Aggrega, Kompose and Docker's Compose Bridge each start from a Compose file and
write files for Kubernetes. This page runs all three on the same Compose file
and lists what each one reads, what it writes, and what it does with the file's
password, its volume and its published port. Every statement about a tool comes
from the run shown here, or from the tool's own documentation, quoted and linked.

Docker, Docker Compose and Kubernetes are marks of their owners; they name the
tools and formats here and imply nothing else.

## The Compose file

The file is the one [Import a Compose project](compose.md) imports, from the
[import-compose](../../language-reference/examples/import-compose/README.md)
example: an API, the PostgreSQL database it keeps its notes in and a Redis
cache.

<!-- quotes: source/compose.yaml -->
```yaml
# A small notes service: its API, the PostgreSQL database it keeps the notes in,
# and the Redis cache in front of it.
name: notes

services:
  api:
    image: ghcr.io/example/notes-api:2.3.0
    ports:
      - "8080:8080"
    environment:
      DATABASE_HOST: db
      DATABASE_USER: notes
      DATABASE_NAME: notes
      DATABASE_PASSWORD: ${POSTGRES_PASSWORD}
      CACHE_HOST: cache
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

Three things in it are compared below: the password both services read from
`${POSTGRES_PASSWORD}`, the `db-data` volume, and the API's published port 8080.

## The three tools side by side

| | Aggrega | Kompose | Compose Bridge |
|---|---|---|---|
| Version tested | `0.10.7-3-ga4d127251`, a build made after the 0.10.7 release | 1.39.0 (`f90c0f540`) | Docker Compose 5.8.1, transformation image `docker/compose-bridge-kubernetes` v0.0.9 |
| Reads | the Compose file and an answers file naming the Kubernetes Secret that holds the password | the Compose file | the Compose file, resolved by `docker compose config` |
| Command | `aggrega import`, then `aggrega build` | `kompose convert` | `docker compose bridge convert`, which runs the transformation image |
| Writes | an Aggregate, a Release and a Manifest, and the files a build of that Release renders: 7 files in `dist/helm/` | 5 Kubernetes files | 11 files: 8 under `base/`, 3 under `overlays/desktop/` |
| Kinds written | 2 Deployments (`api`, `cache`), 1 StatefulSet (`db`), 4 Services | 3 Deployments, 1 Service, 1 PersistentVolumeClaim | Namespace, 3 Deployments, 1 Service, 1 PersistentVolumeClaim, NetworkPolicy, 2 Kustomizations, and a Service patch and a PersistentVolumeClaim patch in the overlay |
| The password | the `db` StatefulSet reads `POSTGRES_PASSWORD` from the key `value` of the Secret `notes-db-password`, the name the answers file gives; no Secret is written, and the `api` Deployment sets no `DATABASE_PASSWORD` | with the variable unset, an entry `DATABASE_PASSWORD` and one `POSTGRES_PASSWORD` with no value; with it set, the value is written as `value:` in both Deployments; no Secret is written | with the variable unset, `value: ""` in both Deployments; with it set, the value is written as `value:` in both Deployments; no Secret is written |
| The volume `db-data` | a `volumeClaimTemplates` entry named `data`, `ReadWriteOnce`, 10Gi, mounted at `/var/lib/postgresql/data` | a PersistentVolumeClaim `db-data`, `ReadWriteOnce`, 100Mi, mounted at `/var/lib/postgresql/data`, with the `db` Deployment's strategy set to `Recreate` | a PersistentVolumeClaim `db-db-data`, `ReadWriteOnce`, 100Mi, mounted at `/var/lib/postgresql/data`; the `desktop` overlay sets its storage class to `hostpath` |
| The port 8080 | the `api` container declares port 8080, and the Service `api-default` is of type `ClusterIP` on 8080 | the `api` container declares port 8080, and a Service `api` exposes 8080; no Service for `db` or `cache`, which publish no port | a Service `api-published` on 8080, and the `desktop` overlay sets its type to `LoadBalancer`; the `api` Deployment lists no container port |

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

Each run starts from a copy of the file above, in a folder of its own.

Aggrega, with the target `helm`. The answers file, `import-answers.yaml` from the
example, names the Secret `notes-db-password`:

<!-- quotes: import-helm-command -->
```bash
aggrega import compose.yaml --target helm
```

<!-- quotes: build-command -->
```bash
aggrega build --release release.yaml --auto-pull
```

The import wrote `aggregate.yaml`, `release.yaml`, `manifest.yaml` and
`.aggrega-import.json`, and the build wrote the 7 files in `dist/helm/`. Both
exited 0.

Kompose, from the release binary `kompose-linux-amd64` of v1.39.0, whose SHA-256
`9a233e1e654f9cfb9ab179acc7d8b3082d509f3a3d3f587e46b095c1d183e538` is the one
the release publishes:

<!-- quotes: kompose-command -->
```bash
kompose convert -f compose.yaml -o ../out
```

It exited 0 and wrote the 5 files. It warned that `POSTGRES_PASSWORD` is not set
and defaults to a blank string, and that no Service is created for `cache` and
`db` because they specify no `ports`.

Compose Bridge, from the Docker Compose 5.8.1 release binary, installed as a CLI
plugin in a configuration folder of its own, whose SHA-256
`cf2713394ca63900da5d00e0be12045634cea93a504e1ab2f2ae24eed7f2d359` is the one the
release publishes, with the transformation image pinned by its digest:

<!-- quotes: bridge-image -->
```text
docker/compose-bridge-kubernetes@sha256:091eefe4397ab6125a08810e5e00ca22cd1540ba306d3f22a00bb65db202e77b
```

`docker compose bridge convert -t <image>` starts a container that reads the
resolved Compose model from `/in/compose.yaml` and writes under `/out`, as the
overview describes. In this run the Docker daemon is not on the machine that holds the files, so the
command's bind mount of them did not reach it and the command stopped with
`open /in/compose.yaml: no such file or directory`. The files in the table come
from the same image run by hand: the output of `docker compose config` copied to
`/in/compose.yaml` in a created container, the container started, and `/out`
copied out of it. The container exited 0 and was removed. That image's default
output is what the table lists. Because the model came from `docker compose
config` rather than from `docker compose bridge convert`, a run on a machine
where that command reaches its bind mounts may differ in what it adds to the
model, for example from what it reads of each image.

The sample's `ghcr.io/example/notes-api:2.3.0` is not a published image. A tool
that reads each image reports it unavailable, so the Compose Bridge run read
that tag as a copy of a plain `busybox` image held locally; the other two tools
read the file alone.
