---
example:
  level: start
  tier: catalog-only
  position: 46
  products: [core/messaging/livekit-server, core/messaging/livekit-sip, core/ai-agent/livekit-agent-worker, core/datastore/valkey]
  shows: [modules, parameters, credentials, guardrails]
---

# LiveKit agent worker — a realtime voice stack whose worker image the Release supplies

This example compiles a self-hosted realtime voice and video stack to synthesized
Kubernetes manifests from one Developer-authored `Aggregate`.

The stack is a **module**, `core/livekit`: a media server, a SIP bridge that
carries telephone calls into and out of a room, an agent worker that joins a room
as a participant, and the Valkey store the server and the bridge share. The
top-level Aggregate imports the module by name and passes the API secret down
from a parameter the Release fulfills.

The agent worker is the one tier the catalog cannot complete. Upstream publishes
the agent framework as a language package, not as a container image, so the
catalog pins no image for the worker. The operator builds an image from that
framework together with the agent's own code, publishes it where the cluster can
pull it, and names it in the Release as the worker's `infra.image`. Nothing
renders for the worker until the Release does.

## Files

| File | Role |
| --- | --- |
| `aggregate.yaml` | Developer intent: imports the `core/livekit` module and passes the API secret down from a parameter. |
| `manifest-helm-synth.yaml` | Maps the four component types to their synth helm Recipes, and the credential Feature the module attaches to the realization that references an existing Secret. |
| `release.yaml` | Operator record for the Kubernetes target. Names the Secret holding the API secret and sets the worker's `infra.image`. |

## Draft the example

You can build this example with the commands below, or [have your AI assistant build it for you](#with-an-ai-assistant).

Write the example into a new folder named after it:

```sh
aggrega draft --example livekit-agent-worker
```

It then prints the commands to run next. The first changes into the new folder:

```sh
cd livekit-agent-worker
```

## Build

This workspace carries no `.aggrega-config.yaml`, so the standard-library
entities resolve from the hub registry, `hub.aggrega.ai`, and no catalog flag is
needed. Resolve the dependencies into the lockfile first, then build:

```sh
aggrega pull --release release.yaml
aggrega build --release release.yaml
```

Rendered artifacts land under `dist/`. The worker's Deployment runs the image the
Release supplied: `registry.example.com/voice/support-agent:1.0.0`, a placeholder
in a reserved example domain. Replace it with the reference of the image you
publish.

Before applying the output, create the Secret the Release names in the target
namespace, holding the API secret under the data key `LIVEKIT_API_SECRET`. Keep
the secret at least 32 characters:

```sh
kubectl create secret generic livekit-api-secret \
  --from-literal=LIVEKIT_API_SECRET="$(openssl rand -hex 24)"
```

## When the Release supplies no image

Replace the `livekit.agent` entry in `release.yaml` with `livekit.agent: {}`, so
the Release supplies no `infra.image`, and resolve again. The command halts, and
its message names the missing value, as `aggrega build --auto-pull` does:

```text
[OPS_ERROR E0168] .spec.boundaries.app.components
  authored pillar does not conform to its declared schema (Release k8s-helm-synth, at .spec.boundaries.app.components, component "livekit.agent" at "infra.image": infra pillar does not conform to the Component schema: missing required property: image (required))
```

Restore the line to render the worker.

## With an AI assistant

An AI assistant [set up with Aggrega's tools](../../../ai-assistants/set-up.md)
can do the same: paste this prompt into it.

<!-- copyable -->

> Use the Aggrega tools only, and create no folder yourself. If the Workspace folder holds no `livekit-agent-worker` folder yet, call the `draft` tool once with `example` set to `livekit-agent-worker` and no `dir`: it writes the example into a new `livekit-agent-worker` folder. Then call the `build` tool with `workspace_root` set to `livekit-agent-worker`, `release` set to `release.yaml`, `auto_pull` set to true and `write` set to true. Tell me which files the build wrote; they are under `livekit-agent-worker/dist/`.
