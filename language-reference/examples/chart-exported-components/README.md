---
example:
  level: start
  tier: catalog-only
  position: 49
  products: [core/observability/langfuse, core/datastore/postgres, core/datastore/redis, core/storage/s3-object-store]
  shows: [connections, features, guardrails]
---

# A chart that installs several services: name one of them, and restrict each

A chart that installs several services is one thing to a network policy written
for the component. Langfuse's chart installs a console, which people and
applications call, and a worker, which processes what arrives in the
background. A rule for "the platform" lets an application that may call the
console call the worker too, and opens an address the console needs to both.

This example names the two parts and restricts each on its own: an application
connects to the console, each part gets its own network policies, and one
address is admitted for the console alone.

The `core/observability/langfuse` Component names these parts, `console` and
`worker`, and its chart Recipe says which pods each one is. A connection can
then name one part, and a Feature that restricts the network treats each on its
own. The rules are on the pages of the
[Component](../../entities/component.md#exported-components-exportedcomponents),
the [Recipe](../../entities/recipe.md#the-components-field--naming-the-parts-of-one-render)
and the [FeatureRecipe](../../entities/featurerecipe.md#reading-a-hosts-components).

With another chart, look for the names a connection can target in the
Component's `exportedComponents`, and for which rendered workloads each name is
in the Recipe's `components`.

## Who writes what

| file | author | what it says here |
|---|---|---|
| `aggregate.yaml` | the developer | the platform, its stores, and an application connected to the platform's console |
| `release.yaml` | the operator | the namespace, the Secrets, and the two network Features on the platform |
| `manifest.yaml` | the operator | which Recipe realizes each component and each Feature on Kubernetes |

This workspace authors **no catalog entity of its own**.

## Draft the example

You can build this example with the commands below, or [have your AI assistant build it for you](#with-an-ai-assistant).

Write the example into a new folder named after it:

```sh
aggrega draft --example chart-exported-components
```

It then prints the commands to run next. The first changes into the new folder:

```sh
cd chart-exported-components
```

## Build

```bash
aggrega build --release release.yaml --auto-pull
```

Lockfiles are not shipped, so the first build resolves one. The build also
fetches the Langfuse chart from its publisher's chart repository, which has to
be reachable.

## With an AI assistant

An AI assistant [set up with Aggrega's tools](../../../ai-assistants/set-up.md)
can do the same: paste this prompt into it.

<!-- copyable -->

> Use the Aggrega tools only, and create no folder yourself. If the Workspace folder holds no `chart-exported-components` folder yet, call the `draft` tool once with `example` set to `chart-exported-components` and no `dir`: it writes the example into a new `chart-exported-components` folder. Then call the `build` tool with `workspace_root` set to `chart-exported-components`, `release` set to `release.yaml`, `auto_pull` set to true and `write` set to true. Tell me which files the build wrote; they are under `chart-exported-components/dist/`.

## Connecting to one part

The developer writes the part after the component's name:

<!-- quotes: aggregate.yaml -->
```yaml
    app:
      type: core/compute/worker:1.0.0
      uses:
        tracing:
          console:
            # One part of the platform. `target: tracing` would be all of it.
            target: tracing.console
            inject:
              env:
                - { in: LANGFUSE_HOST, from: endpoint }
```

The application reads what the console publishes, here its address.

## Restricting each part

The operator attaches `core/egress-allowlist`, which limits where the platform's
pods may connect, and `core/caller-allowlist`, which limits who may connect to
them. An address can be admitted for one part by naming it:

<!-- quotes: release.yaml -->
```yaml
            egress-allowlist:
              type: core/egress-allowlist:1.2.0
              infra:
                control_plane_present: true
                admitted_destinations:
                  # The analytics store, for every part of the platform.
                  - cidr: 192.0.2.1/32
                  # A sign-in provider, for the console alone.
                  - cidr: 198.51.100.10/32
                    component: console
            caller-allowlist:
              type: core/caller-allowlist:1.1.0
              infra:
                control_plane_present: true
```

These are documentation addresses: replace them with yours. Each is a range,
admitted on every port. A network policy names addresses, never a host name, so
for a provider whose addresses change, list the ranges it publishes.

## The policies

Each Feature writes one policy for each of the platform's workloads.

**Who may call.** The console admits its own pods and the application's. The
worker admits its own pods and nothing else: the application connected to the
console, not to the platform.

<!-- quotes: boundaries/platform/helm/tracing--caller-allowlist--networkpolicy.yaml -->
```yaml
  name: "tracing-web-deployment-caller-allowlist"
[… omitted: the namespace, and the console's pods, which the policy selects]
  ingress:
    - from:
        -
          namespaceSelector:
            matchLabels:
              "kubernetes.io/metadata.name": "langfuse"
          podSelector:
            matchLabels:
              "app": "web"
              "app.kubernetes.io/instance": "tracing"
              "app.kubernetes.io/name": "langfuse"
        -
          namespaceSelector:
            matchLabels:
              "kubernetes.io/metadata.name": "langfuse"
          podSelector:
            matchLabels:
              "app": "app"
      ports:
        - port: 3000
          protocol: "TCP"
[… omitted: the start of the next policy]
  name: "tracing-worker-deployment-caller-allowlist"
[… omitted: the namespace, and the worker's pods]
  ingress:
    - from:
        -
          namespaceSelector:
            matchLabels:
              "kubernetes.io/metadata.name": "langfuse"
          podSelector:
            matchLabels:
              "app": "worker"
              "app.kubernetes.io/instance": "tracing"
              "app.kubernetes.io/name": "langfuse"
      ports:
        - port: 3030
          protocol: "TCP"
```

The console's policy above admits no browser: one arriving through an ingress
controller is refused until the Release names where it comes from. With the
controller in the namespace `ingress-nginx`, this entry admits it to the console
and changes the console's policy only:

```yaml
            caller-allowlist:
              type: core/caller-allowlist:1.1.0
              infra:
                control_plane_present: true
                admitted_sources:
                  - namespace: ingress-nginx
                    component: console
```

**Where each may connect.** Each part reaches its own pods, the database, the
cache, the object store, the cluster's DNS and the analytics store. Only the
console also reaches the sign-in provider. Nothing else is reached:

<!-- quotes: boundaries/platform/helm/tracing--egress-allowlist--networkpolicy.yaml -->
```yaml
  name: "tracing-web-deployment-egress-allowlist"
[… omitted: the console's pods, its stores and the DNS]
    - to:
        -
          ipBlock:
            cidr: "192.0.2.1/32"
        -
          ipBlock:
            cidr: "198.51.100.10/32"
[… omitted: the start of the next policy]
  name: "tracing-worker-deployment-egress-allowlist"
[… omitted: the worker's pods, its stores and the DNS]
    - to:
        -
          ipBlock:
            cidr: "192.0.2.1/32"
```

## A part the Component does not name

The chart calls the console's workload `web`; the Component calls that part
`console`. Change the Aggregate's target to `tracing.web`, and the build halts:

<!-- quotes: output:refusal.txt -->
```text
[DEVELOPER_ERROR E0358] aggregate.yaml at .spec.components.app.uses.tracing.console
  uses edge target names a component its owner does not export ("tracing.web", component "tracing", which exports "console, worker", wired into socket "tracing"). Name one of the components it exports, or the component alone to reach the whole of it.
```

## A Recipe that names no parts

The catalog's other Kubernetes Recipe for this platform, `helm/langfuse:1.1.0`,
renders one Deployment that is both the console and the worker, and declares no
`components`. With it in the Manifest, this Release halts, because neither
Feature can tell the parts apart. It builds after these edits:

1. In `aggregate.yaml`, change the target `tracing.console` to `tracing`.
2. In `release.yaml`, remove the line `component: console` from the range.

The application is then admitted to the platform's one pod, on the console's
port and on the worker's.

## What the build cannot know

- **Whether the policies are enforced.** Only the cluster's network plugin
  enforces them; `control_plane_present: true` is the operator's statement that
  it does.
- **The Secrets and the analytics store.** The Release names Secrets that already
  exist in the namespace `langfuse`, each holding its value under the key
  `value`: `lf-db`, `lf-store-id`, `lf-store-key`, `lf-session`, `lf-enc`,
  `lf-salt` and `lf-analytics`. The analytics store runs outside the Aggregate.
  Create all of them before applying the files.
- **What else limits the application.** Only `tracing` carries the two Features,
  so `app` still reaches the database, the cache and the object store, and its
  own connections are not limited. Attaching `core/caller-allowlist` to `db` and
  to `queue` closes those two to it, and still admits the platform's parts. That
  Feature does not apply to an object store, which its key guards. To limit what
  `app` itself connects to, attach `core/egress-allowlist` to it: it then
  reaches the console and the cluster's DNS only.
