# Run on Kubernetes

These guides run a whole product on a Kubernetes cluster of your own, from an
empty folder to an installation you reach from your machine. Each builds a
catalog module or set of Components with Aggrega, applies what the build
writes, and then takes the questions running it on a shared cluster raises —
network policies, more than one replica, a database you already run, a
gateway in front — one at a time. Where the catalog writes what a question
needs, the guide shows the Release and what its build writes; where it does
not, the guide says what is missing and what the build does instead.

Each guide is built from a runnable example under
[Runnable Examples](../../language-reference/examples/README.md), whose check
script builds every Release the guide shows and compares the guide's quoted
blocks with what those builds write. Each names the upstream versions it is
tested against.

- [Run a Dify installation on Kubernetes](dify.md) — the Dify installation the
  `core/dify` module composes and an object store for its files, with network
  policies, Gateway API routes, an Ingress and an existing PostgreSQL server.
- [Run a graph application on Kubernetes with Aegra](aegra.md) — a graph
  built into an image on Aegra, with PostgreSQL, Redis, two replicas and an
  existing PostgreSQL server.

To bring a project written in another format into Aggrega first, see
[Import](../import/README.md).
