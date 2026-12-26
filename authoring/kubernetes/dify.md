# Run a Dify installation on Kubernetes

Aggrega builds the Dify installation that the standard library's `core/dify`
module composes into Kubernetes manifests for your own cluster: Dify's API
server, its worker, its scheduler, its web front end, its code sandbox, its
plugin runtime, the egress proxy its outbound requests leave through,
PostgreSQL, a Redis-compatible cache and Weaviate. The example adds the object
store Dify keeps its files in; [what the installation leaves
out](#what-the-installation-leaves-out) lists the parts of Dify's own
installation it does not run. This guide goes from an empty folder to a running
installation reached from your machine, then answers four questions a cluster
raises: network policies around the sandbox and the rest, more than one plugin
runtime, a PostgreSQL or Redis server you already run, and publishing the whole
installation on one hostname through the Gateway API or an Ingress. Where the
catalog writes what a question needs, the section shows the Release and what
its build writes; where it does not, the section says what is missing and what
the build does instead.

This guide is tested against Dify 1.21.1, its plugin runtime 0.6.18-local and
its code sandbox 0.2.15, the versions the example's Release names (the sandbox
runs the catalog's default); [Dify's licence at that version](https://github.com/langgenius/dify/blob/1.21.1/LICENSE)
is quoted under [Dify's licence](#difys-licence).

Every file and every block of build output below comes from the
[dify-on-kubernetes](../../language-reference/examples/dify-on-kubernetes/README.md)
example, whose check script builds each Release this guide shows and compares
the quoted blocks with what the builds write. To bring an application you
built in Dify into the installation, see
[Import a Dify application](../import/dify.md), which drafts an Aggregate, a
Release and a Manifest for the same installation from the application's
export.

## Write the files

Write the example into a new folder named after it:

<!-- quotes: command-draft -->
```bash
aggrega draft --example dify-on-kubernetes
```

It then prints the commands to run next. The first changes into the new folder:

<!-- quotes: command-enter -->
```bash
cd dify-on-kubernetes
```

The folder holds the files below, and the Releases each section of this guide
builds. You can also write them yourself, in a folder holding an
`.aggrega-config.yaml` that makes it a workspace reading the catalog from the
hub registry:

<!-- quotes: .aggrega-config.yaml -->
```yaml
# The workspace key marks this directory as the workspace root, so a build run
# here writes dist/ beside this file.
workspace: {}
# The hub registry supplies every catalog entity this workspace does not
# carry itself.
default_registry: hub.aggrega.ai
```

`aggregate.yaml` imports `core/dify` whole, under the name `dify`, and passes
down its five credentials, each as a parameter of its own under the name the
module gives it, so the Release says where each comes from. Beside the module it
composes an object store, `files`, with the bucket Dify keeps its files in:

<!-- quotes: aggregate.yaml -->
```yaml
apiVersion: aggrega.ai/v1beta1
kind: Aggregate
metadata:
  name: dify-on-kubernetes
[… omitted: the version and the description]
spec:
  parameters:
    [… omitted: the comment above the parameters]
    secret_key:
      type: string
      required: true
      minLength: 1
      [… omitted: the description of each parameter, and the four others, declared the same way]
  components:
    # The object store the API server and the worker share: uploaded files,
    # the documents of a knowledge base and each workspace's private key. The
    # Release wires it to the file_storage connection each of the two declares.
    files:
      type: core/storage/s3-object-store
      values:
        bucket: dify-files
  aggregates:
    dify:
      type: core/dify
      parameters:
        secret_key: "{{ .parameters.secret_key }}"
        db_password: "{{ .parameters.db_password }}"
        code_execution_key: "{{ .parameters.code_execution_key }}"
        plugin_daemon_key: "{{ .parameters.plugin_daemon_key }}"
        inner_api_key: "{{ .parameters.inner_api_key }}"
```

The module gives four of the five a development default every reader of the
catalog holds, for evaluation only; declaring them here with no default means a
Release that leaves one out halts the build rather than running on it.

`manifest.yaml` maps each component the module composes to its Helm Recipe,
and `core/referenced-secret`, the Feature each credential is attached through,
to the realization that reads it from a Secret already in the namespace. It
also maps the Features the sections below attach:

<!-- quotes: manifest.yaml -->
```yaml
apiVersion: aggrega.ai/v1beta1
kind: Manifest
metadata:
  name: dify-on-kubernetes
[… omitted: the version and the description]
spec:
  mappings:
    components:
      type:
        core/datastore/postgres: helm/postgres
        core/datastore/redis: helm/redis
        core/datastore/weaviate: helm/weaviate
        core/storage/s3-object-store: helm/s3-object-store
        core/ai-agent/dify-ssrf-proxy: helm/dify-ssrf-proxy
        core/ai-agent/dify-sandbox: helm/dify-sandbox
        core/ai-agent/dify-plugin-daemon: helm/dify-plugin-daemon
        core/ai-agent/dify: helm/dify
        core/ai-agent/dify-worker: helm/dify-worker
        core/ai-agent/dify-worker-beat: helm/dify-worker-beat
        core/ai-agent/dify-web: helm/dify-web
    features:
      type:
        core/referenced-secret: helm/k8s-existing-secret
        core/caller-allowlist: helm/caller-allowlist
        core/egress-allowlist: helm/egress-allowlist
        core/http-route: helm/http-route
        core/public-ingress: helm/public-ingress
```

`release.yaml` names the Secret the five credentials are read from,
`dify-credentials`, places the installation in a boundary, `platform`, whose
annotation puts it in the namespace `dify`, names the version each Dify
component runs, and sets the two addresses a browser on your machine uses. It
also names the two Secrets the object store's key pair is read from, and wires
the store to the `file_storage` connection of the API server and of the worker:

<!-- quotes: release.yaml -->
```yaml
apiVersion: aggrega.ai/v1beta1
kind: Release
metadata:
  name: dify-on-kubernetes
  environment: production
  version: "1.0.0"
spec:
  aggregate: dify-on-kubernetes
  manifest: dify-on-kubernetes
  # Each credential is read from the Secret dify-credentials, under the data
  # key core/dify names for it.
  parameters:
    secret_key: dify-credentials
    db_password: dify-credentials
    code_execution_key: dify-credentials
    plugin_daemon_key: dify-credentials
    inner_api_key: dify-credentials
  boundaries:
    platform:
      annotations:
        aggrega.ai/namespace: dify
      components:
        # The object store's key pair: each key is read from a Secret of its
        # own, under the data key value.
        files:
          features:
            access_key_id:
              type: core/referenced-secret
              infra:
                origin: dify-store-key-id
            secret_access_key:
              type: core/referenced-secret
              infra:
                origin: dify-store-secret-key
      aggregates:
        dify:
          components:
            # A browser opens the console at the API server's console_url and
            # calls the API at the console's external_base_url: the two local
            # ports a port forward to each Service serves.
            api:
              infra:
                # The Dify version the installation runs: every component that
                # runs a Dify image names it, and the plugin runtime names the
                # version of its own release line.
                engine_version: "1.21.1"
                console_url: "http://127.0.0.1:3000"
              # The object store, with the same key pair, for the API server
              # here and for the worker below.
              uses:
                file_storage:
                  store:
                    target: files
                    features:
                      access_key_id:
                        type: core/referenced-secret
                        infra:
                          origin: dify-store-key-id
                      secret_access_key:
                        type: core/referenced-secret
                        infra:
                          origin: dify-store-secret-key
            console:
              infra:
                engine_version: "1.21.1"
                external_base_url: "http://127.0.0.1:5001"
            worker:
              infra:
                engine_version: "1.21.1"
              uses:
                file_storage:
                  store:
                    target: files
                    features:
                      access_key_id:
                        type: core/referenced-secret
                        infra:
                          origin: dify-store-key-id
                      secret_access_key:
                        type: core/referenced-secret
                        infra:
                          origin: dify-store-secret-key
            scheduler:
              infra:
                engine_version: "1.21.1"
            plugins:
              infra:
                engine_version: "0.6.18-local"
```

The API server answers credentialed requests from a browser only for pages
served at its `console_url`, so the console is opened at exactly that address.

**Why the two share a store.** The API server and the worker each read what the
other wrote. A document uploaded to a knowledge base is saved by the API server
and indexed by the worker. A chatflow or a workflow called with a streamed
answer runs in the worker
([`app_generate_service.py`](https://github.com/langgenius/dify/blob/1.21.1/api/services/app_generate_service.py#L371-L389)),
which decrypts the model provider's key with the workspace's private key, a file
the API server wrote
([`rsa.py`](https://github.com/langgenius/dify/blob/1.21.1/api/libs/rsa.py#L65-L74)).
Dify's own Compose file mounts one directory into both
([`docker-compose.yaml`](https://github.com/langgenius/dify/blob/1.21.1/docker/docker-compose.yaml#L351));
here both reach one bucket.

## Run it

The cluster needs a default storage class: the API server, the database, the
plugin runtime, the vector store and the object store each claim a volume and
name no class.
Create the namespace, and the Secret holding the five credentials, each under
the data key `core/dify` names for it, with a random value of its own:

<!-- quotes: command-secret -->
```bash
kubectl create namespace dify
kubectl create secret generic dify-credentials -n dify \
  --from-literal=secret-key="$(openssl rand -hex 32)" \
  --from-literal=db-password="$(openssl rand -hex 32)" \
  --from-literal=code-execution-key="$(openssl rand -hex 32)" \
  --from-literal=plugin-daemon-key="$(openssl rand -hex 32)" \
  --from-literal=inner-api-key="$(openssl rand -hex 32)"
```

Each value is generated inside the command and goes straight to the cluster,
so it is written in no file. `secret-key` is the key Dify signs sessions with
and encrypts the model-provider keys it stores under: keep the Secret, since a
new value makes the stored keys unreadable.

Create the two Secrets of the object store's key pair, which the store, the API
server and the worker all read:

<!-- quotes: command-store-secret -->
```bash
kubectl create secret generic dify-store-key-id -n dify \
  --from-literal=value="$(openssl rand -hex 16)"
kubectl create secret generic dify-store-secret-key -n dify \
  --from-literal=value="$(openssl rand -hex 32)"
```

On Kubernetes a credential attached by reference reads one data key of one
Secret, `value` unless the Aggregate names another, so the two keys are two
Secrets; a Release that names one Secret for both builds, and reads the same
value for the access key and the secret key.

Build:

<!-- quotes: command-build-release -->
```bash
aggrega build --release release.yaml --auto-pull
```

<!-- quotes: output:release.txt -->
```text
Pull complete: release.lock (entities=35, source_artifacts=0, external_inputs=0)
  notice: LINT: Feature "core/referenced-secret" at core/referenced-secret:1.0.0 declares property "origin" in both values: and infra: pillars (path: origin)
[… omitted: the total build time, which differs per run]
Build completed: 26 files written to <workspace>/dist
```

`<workspace>` stands for your folder. `--auto-pull` resolves the catalog
entities the Release reaches and records them in `release.lock`, which later
builds read with no flag. The `notice` line is advisory: the secret Feature
accepts its `origin` from the Aggregate's `values` or the Release's `infra`,
and the notice reports that one leaf is declared in both. It changes no
verdict.

The build writes a workload and its Services for each of the eleven components
under `dist/boundaries/platform/helm/`, each in the namespace `dify`, the egress
proxy's configuration too, a ConfigMap in `dify.proxy/config/`; `-R` reaches it
in its folder. Apply, then wait for each workload to report its pods ready:

<!-- quotes: command-apply -->
```bash
kubectl apply -n dify -R -f dist/boundaries/platform/helm/
kubectl get deploy,sts -n dify -o name | xargs -n1 kubectl rollout status -n dify --timeout=15m
```

Forward a local port to the API server's Service, and leave the command
running in a terminal of its own:

<!-- quotes: command-forward-api -->
```bash
kubectl port-forward -n dify svc/dify-zdapi-default 5001:5001
```

and another to the console's, in a second one:

<!-- quotes: command-forward-console -->
```bash
kubectl port-forward -n dify svc/dify-zdconsole-default 3000:3000
```

The API server answers its health check at `/health` with the Dify version it
runs, under `version`:

<!-- quotes: command-health -->
```bash
curl -sS http://127.0.0.1:5001/health
```

Dify's own instructions for a new installation read:
"Open `http://localhost/install` in your browser and create the administrator
account, then sign in at `http://localhost`."
([Dify documentation, Deploy with Docker Compose](https://docs.dify.ai/en/getting-started/install-self-hosted/docker-compose#access)).
Here the console is at the address the Release names instead: open
<http://127.0.0.1:3000/install>, create the administrator account, then sign
in at <http://127.0.0.1:3000>. Use `127.0.0.1` rather than `localhost`: the
browser treats the two as different origins, and the API server answers the
console's requests only from the one `console_url` names.

## Plugin marketplace

Dify installs its model providers, such as OpenAI's or Ollama's, as plugins,
and offers them in a marketplace at `marketplace.dify.ai`. The catalog writes
`MARKETPLACE_ENABLED` as `"false"` on the API server, the worker and the
scheduler, so the installation above reaches that host from none of them, and
a plugin installs only from an uploaded package or from GitHub. The setting
`infra.marketplace_enabled` turns it on; `release-marketplace.yaml` of the
example is `release.yaml` with the setting set to `true` on the three:

<!-- quotes: release-marketplace.yaml -->
```yaml
            api:
              infra:
                # The Dify version the installation runs: every component that
                # runs a Dify image names it, and the plugin runtime names the
                # version of its own release line.
                engine_version: "1.21.1"
                console_url: "http://127.0.0.1:3000"
                # The console installs model providers from Dify's plugin
                # marketplace, which the task worker and the scheduler (the
                # daily plugin upgrade check) reach too.
                marketplace_enabled: true
[… omitted: the connection to the object store, as in release.yaml]
            console:
              infra:
                engine_version: "1.21.1"
                external_base_url: "http://127.0.0.1:5001"
            worker:
              infra:
                engine_version: "1.21.1"
                marketplace_enabled: true
[… omitted: the connection to the object store, as in release.yaml]
            scheduler:
              infra:
                engine_version: "1.21.1"
                marketplace_enabled: true
[… omitted: the plugin runtime]
```

<!-- quotes: command-build-release-marketplace -->
```bash
aggrega build --release release-marketplace.yaml --auto-pull
```

<!-- quotes: output:release-marketplace.txt -->
```text
Pull complete: release-marketplace.lock (entities=35, source_artifacts=0, external_inputs=0)
  notice: LINT: Feature "core/referenced-secret" at core/referenced-secret:1.0.0 declares property "origin" in both values: and infra: pillars (path: origin)
[… omitted: the total build time, which differs per run]
Build completed: 26 files written to <workspace>/dist
```

The build writes the same 26 files as `release.yaml`, and the three workloads
no longer carry `MARKETPLACE_ENABLED`, so each runs with Dify's own default,
which is enabled
([`api/configs/feature/__init__.py`](https://github.com/langgenius/dify/blob/1.21.1/api/configs/feature/__init__.py#L379-L382),
Dify 1.21.1). Set it on all three: the API server installs, upgrades and looks
up plugins, and the scheduler puts the plugin upgrade check on the queue only
while the setting is on, for the worker to run.

The installation then reaches `marketplace.dify.ai` from three places, which a
Release that restricts egress has to admit:

- **The API server** asks the marketplace directly for plugin manifests, search
  results and install counts
  ([`marketplace.py`](https://github.com/langgenius/dify/blob/1.21.1/api/core/helper/marketplace.py#L30-L63)).
- **The worker** asks it directly, when it runs the plugin upgrade check, for
  the marketplace's plugin manifests
  ([`marketplace.py`](https://github.com/langgenius/dify/blob/1.21.1/api/core/helper/marketplace.py#L142-L161)).
- **The egress proxy** fetches the plugin package when the console installs one:
  the download is a request through the proxy
  ([`remote_fetcher.py`](https://github.com/langgenius/dify/blob/1.21.1/api/core/file/remote_fetcher.py#L58-L74)),
  and the proxy's configuration already names the host, whatever address it
  resolves to:

<!-- quotes: release-marketplace:boundaries/platform/helm/dify.proxy/config/dify-ssrf-proxy-config.yaml -->
```text
    # Domains permitted by name regardless of the address they resolve to.
    # The plugin marketplace the platform installs from is always named;
    # anything else is named by the Aggregate.
    acl allowed_domains dstdomain .marketplace.dify.ai
```

The scheduler asks the marketplace nothing itself: it needs the setting only to
schedule the check that the worker runs.

The console's own browsing of the marketplace goes from your browser to the
marketplace, not through the installation. With the network policies of
[Network policies](#network-policies) applied, the egress policies of the API
server and the worker admit only the installation's components and the
cluster's DNS, so their requests to the marketplace do not leave the cluster.
The example holds no Release that combines the two, and the combination is not
proved on a local cluster; [Network policies](#network-policies) says what a
Release that does both gives the API server and the worker.

With the setting on, the console installs a plugin from the marketplace: the
API server downloads the package and the plugin runtime installs it, where
without the setting the same request is refused. On a local cluster, this
Release installed the `langgenius/ollama` plugin through the console's
marketplace install: the install task ended in success and the plugin listed as
installed.

## Network policies

The sandbox runs the Python and JavaScript of a workflow's code nodes. Its
outbound requests, like the API server's and the worker's requests to the
addresses a workflow names, leave through the egress proxy, which refuses
private, loopback, link-local and multicast destinations. That proxy is part of
the module: every Release here runs it.

On a cluster whose network plugin enforces network policy, two Features write
one policy per workload: `core/caller-allowlist` admits connections to a
component only from the components whose connections reach it, its own pods and
the sources the attachment names; `core/egress-allowlist` lets a component
connect only to the components its connections reach, its own pods and the
cluster's DNS. The Release attaches them to the module's components through the
boundary entry that places the module, affirms with `control_plane_present`
that the cluster enforces them, and keeps the namespace annotation: a policy
names the pods it admits together with their namespace. A caller allowlist goes
on every component of the module that serves a port, which leaves out the worker
and the scheduler:

<!-- quotes: release-network-policies.yaml -->
```yaml
            api:
              infra:
                engine_version: "1.21.1"
                console_url: "http://127.0.0.1:3000"
[… omitted: the connection to the object store, as in release.yaml]
              features:
                callers:
                  type: core/caller-allowlist
                  infra:
                    control_plane_present: true
                    # The namespace of the gateway in front of the API and the
                    # console, which is outside the installation.
                    admitted_sources:
                      - namespace: gateway-system
                egress:
                  type: core/egress-allowlist
                  infra:
                    control_plane_present: true
[… omitted: the console, attached the same way, and the other eight components, each with the two attachments or, for the worker and the scheduler, the egress one alone]
```

The API server and the console also admit the pods of the namespace
`gateway-system`, where the gateway of [Gateway API and Ingress](#gateway-api-and-ingress)
runs; name the namespace your gateway or ingress controller runs in. A caller
allowlist attached to the worker halts the build, since the worker "declares no
container port in its render", so there is no port to admit its callers on; the
example holds that Release as `release-worker-callers.yaml`.

The object store carries neither policy. Both Features attach to a component of
the types they name, such as a server or a worker, and
`core/storage/s3-object-store` is a `resource`, so the build refuses either on
it. The egress policies of the API server and the worker admit the store on its
port, and nothing limits which pods connect to it: it answers a request only
when the request is signed with the key pair.

<!-- quotes: command-build-release-network-policies -->
```bash
aggrega build --release release-network-policies.yaml --auto-pull
```

<!-- quotes: output:release-network-policies.txt -->
```text
Pull complete: release-network-policies.lock (entities=35, source_artifacts=0, external_inputs=0)
  notice: LINT: Feature "core/referenced-secret" at core/referenced-secret:1.0.0 declares property "origin" in both values: and infra: pillars (path: origin)
[… omitted: the total build time, which differs per run]
Build completed: 44 files written to <workspace>/dist
```

The build writes 18 network policies beside the installation, each written into
the namespace of the pods it selects, `dify`, as every policy file shows. Every
connection between two components of the module is admitted at both ends: each
component's egress policy admits the components it connects to, and each of
those admits it in its caller allowlist. The API server, for one, reaches the
database, the cache, the vector store, the sandbox, the plugin runtime and the
proxy, and each of those admits it.

**Egress to the internet: the proxy and the plugin runtime.** The ranges that
`core/egress-allowlist` admits for a component's own connections cover the
installation. Two components also reach addresses outside the cluster, so the
Release gives each of them one range that belongs to no connection, by an
`admitted_destinations` entry that names no `target`: the whole internet
except the private, loopback, link-local and multicast ranges, which the entry
lists under `except`:

<!-- quotes: release-network-policies.yaml -->
```yaml
            plugins:
              infra:
                engine_version: "0.6.18-local"
              features:
                callers:
                  type: core/caller-allowlist
                  infra:
                    control_plane_present: true
                egress:
                  type: core/egress-allowlist
                  infra:
                    control_plane_present: true
                    # The internet, except the private, loopback, link-local
                    # and multicast ranges.
                    admitted_destinations:
                      - cidr: 0.0.0.0/0
                        except:
                          - 10.0.0.0/8
                          - 100.64.0.0/10
                          - 127.0.0.0/8
                          - 169.254.0.0/16
                          - 172.16.0.0/12
                          - 192.168.0.0/16
                          - 224.0.0.0/4
[… omitted: the proxy, which carries the same entry]
```

The build writes that range into the egress policy of each, after the
component's own pods and the cluster's DNS. The proxy's:

<!-- quotes: release-network-policies:boundaries/platform/helm/dify-zdproxy--egress--networkpolicy.yaml -->
```yaml
    - to:
        -
          ipBlock:
            cidr: "0.0.0.0/0"
            except:
              - "10.0.0.0/8"
              - "100.64.0.0/10"
              - "127.0.0.0/8"
              - "169.254.0.0/16"
              - "172.16.0.0/12"
              - "192.168.0.0/16"
              - "224.0.0.0/4"
```

and the plugin runtime's, the same block in its own file:

<!-- quotes: release-network-policies:boundaries/platform/helm/dify-zdplugins--egress--networkpolicy.yaml -->
```yaml
    - to:
        -
          ipBlock:
            cidr: "0.0.0.0/0"
            except:
              - "10.0.0.0/8"
              - "100.64.0.0/10"
              - "127.0.0.0/8"
              - "169.254.0.0/16"
              - "172.16.0.0/12"
              - "192.168.0.0/16"
              - "224.0.0.0/4"
```

A range admits its addresses on any port and for every connection of the
component, since a network policy cannot tie an address to one connection. What
each component reaches:

- **The proxy** reaches any public IPv4 address, on any port. A request of a
  workflow that goes through it, such as an HTTP request node, reaches a public
  address.
- **The plugin runtime** reaches any public IPv4 address on any port, which is
  what a plugin needs to install its Python packages and a model plugin needs
  to call its provider.
- **Every other component** reaches only its own pods, the cluster's DNS and
  the components its connections name.

What stays refused: the private ranges, including the cluster's own pod and
Service addresses, the loopback and link-local ranges, and multicast, for the
proxy and the plugin runtime; any address outside the cluster for every other
component; and every IPv6 address, since no IPv6 range is admitted.

**The marketplace is not covered by these ranges.** The Release above leaves
the marketplace off. A Release that restricts egress this way and also turns
the marketplace on has to give the API server and the worker a range too,
because they call `marketplace.dify.ai` directly, not through the proxy
([`marketplace.py`](https://github.com/langgenius/dify/blob/1.21.1/api/core/helper/marketplace.py#L30-L63),
[`marketplace.py`](https://github.com/langgenius/dify/blob/1.21.1/api/core/helper/marketplace.py#L142-L161)).
A range on the API server or the worker lets every request of theirs that does
not use the proxy reach the internet, which is what the proxy is there to
prevent, so the Release here does not give it. This combination is not proved
on a local cluster: the installation was proved under these policies with the
marketplace off.

## Plugin runtime replicas

The plugin runtime runs as one replica. It keeps the plugins it installs, and
the Python environments it prepares for them, on a volume of its own:

<!-- quotes: release:boundaries/platform/helm/dify-zdplugins-statefulset.yaml -->
```yaml
spec:
  replicas: 1
[… omitted: the pod template up to the storage settings]
            - name: PLUGIN_STORAGE_TYPE
              value: local
            - name: PLUGIN_STORAGE_LOCAL_ROOT
              value: /app/storage
[… omitted: the rest of the container]
  volumeClaimTemplates:
    - apiVersion: v1
      kind: PersistentVolumeClaim
      metadata:
        name: storage
```

**More than one plugin runtime needs an object store.** The Component's
`replicas` setting runs several only with an S3-API object store wired to its
`package_store` connection, so that the plugins installed through one replica
are in the bucket every other replica reads. The example already runs one, the
store the API server and the worker keep their files in, so the Release wires
the same store to the plugin runtime's `package_store` connection, with the same
two keys attached, and sets `replicas`:

<!-- quotes: release-plugin-replicas.yaml -->
```yaml
            # Two plugin runtimes over the same object store, wired to the
            # package_store connection with the same key pair.
            plugins:
              uses:
                package_store:
                  store:
                    target: files
                    features:
                      access_key_id:
                        type: core/referenced-secret
                        infra:
                          origin: dify-store-key-id
                      secret_access_key:
                        type: core/referenced-secret
                        infra:
                          origin: dify-store-secret-key
              infra:
                engine_version: "0.6.18-local"
                replicas: 2
```

<!-- quotes: command-build-release-plugin-replicas -->
```bash
aggrega build --release release-plugin-replicas.yaml --auto-pull
```

The build writes a StatefulSet of two replicas whose plugin storage is the
bucket, the endpoint of the store's Service and the two keys, read from those
Secrets, while the working path stays under the volume each pod claims for
itself:

<!-- quotes: release-plugin-replicas:boundaries/platform/helm/dify-zdplugins-statefulset.yaml -->
```yaml
spec:
  replicas: 2
[… omitted: the pod template up to the storage settings]
            - name: AWS_ACCESS_KEY
              valueFrom:
                secretKeyRef:
                  name: dify-store-key-id
                  key: value
            - name: AWS_SECRET_KEY
              valueFrom:
                secretKeyRef:
                  name: dify-store-secret-key
                  key: value
[… omitted: the settings that are not storage]
            - name: PLUGIN_STORAGE_TYPE
              value: aws_s3
            - name: PLUGIN_STORAGE_OSS_BUCKET
              value: dify-files
            - name: S3_ENDPOINT
              value: http://files-default:8333
            - name: AWS_REGION
              value: us-east-1
            - name: S3_USE_AWS
              value: "false"
            - name: S3_USE_PATH_STYLE
              value: "true"
            - name: PLUGIN_WORKING_PATH
              value: /app/storage/cwd
[… omitted: the rest of the container]
  volumeClaimTemplates:
    - apiVersion: v1
      kind: PersistentVolumeClaim
      metadata:
        name: storage
```

**What the store shares, and what stays on each pod.** The bucket holds the
installed plugin packages. Each plugin runtime lists it every 30 seconds
([`startLocalMonitor`](https://github.com/langgenius/dify-plugin-daemon/blob/0.6.18/internal/core/control_panel/server_local.go#L17-L24)
calls `handleNewLocalPlugins` on that tick) and launches a plugin another one
installed; the function's own comment reads "it's a cluster system, the
installation of a plugin may be triggered by other nodes"
([`handleNewLocalPlugins`](https://github.com/langgenius/dify-plugin-daemon/blob/0.6.18/internal/core/control_panel/server_local.go#L56-L62)).
So for up to 30 seconds after an install, a call that reaches the other plugin
runtime fails with a 404 from it, until its next listing launches the plugin.
The working path, where each plugin's Python environment is prepared, stays on
the pod's own volume, because the volume claim is a template: each pod gets its
own `storage`, and each pod installs the plugin's dependencies (`uv sync`) for
itself.

**What upstream says about replicas.** The plugin runtime's README at the
tested version
([the Kubernetes section](https://github.com/langgenius/dify-plugin-daemon/blob/0.6.18/README.md#kubernetes))
states:

> For now, Daemon community edition does not support smoothly scale out with
> the number of replicas, If you are interested in this feature, please contact
> us.

The Release above is the catalog's rendering of the settings the plugin runtime
reads to keep its packages in an object store; whether scaling out is smooth
for your plugins is the product's to say, so try it on the plugins you run.

**Docker Compose.** The Compose Recipe of the plugin runtime refuses both.
With `replicas: 2` and a Manifest that maps the plugin runtime to it, the build
halts: "infra.replicas is 2 on "dify-zdplugins", and this realization runs the
Dify plugin runtime as one Docker Compose service, one container, which keeps
no replica count: set infra.replicas to 1 in the Release, or map
core/ai-agent/dify-plugin-daemon to helm/dify-plugin-daemon in the Manifest".
With an object store wired to `package_store` it halts too: "this realization
runs one plugin runtime, which keeps installed plugins on its own named volume,
so it takes no object store". Both are refusals of the catalog's rendering,
which runs the plugin runtime as one Docker Compose service with a named
volume, not of the product: the Helm Recipe runs the replicas on Kubernetes.

## External PostgreSQL and Redis

**PostgreSQL** can be a server you already run. A second Manifest,
`manifest-external-postgres.yaml`, maps `core/datastore/postgres` to
`helm/postgres-external`, which runs no database:

<!-- quotes: manifest-external-postgres.yaml -->
```yaml
        # The referenced realization: it runs no database and points the
        # installation at the server the Release names.
        core/datastore/postgres: helm/postgres-external
```

and its Release names that Manifest and the address the server answers on, on
the module's `db` component:

<!-- quotes: release-external-postgres.yaml -->
```yaml
  manifest: dify-on-kubernetes-external-postgres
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

<!-- quotes: release-external-postgres:boundaries/platform/helm/dify-zddb-service.yaml -->
```yaml
spec:
  type: ExternalName
  externalName: postgres.example.com
  ports:
    - port: 5432
```

and every component that connects to the database reaches it at that address,
as the user `dify`, with the password read from `dify-credentials`:

<!-- quotes: release-external-postgres:boundaries/platform/helm/dify-zdapi-statefulset.yaml -->
```yaml
            - name: DB_PASSWORD
              valueFrom:
                secretKeyRef:
                  name: dify-credentials
                  key: db-password
[… omitted: the other variables]
            - name: DB_HOST
              value: postgres.example.com
            - name: DB_PORT
              value: "5432"
            - name: DB_USERNAME
              value: dify
            - name: DB_DATABASE
              value: dify
```

The module fixes the names: the user `dify`, the database `dify`, and the
database `dify_plugin`, where the plugin runtime keeps its catalogue. On the
server, create the user and the two databases it owns, and put the user's
password in `dify-credentials` under `db-password`.

**Redis** can be a server you already run, with a password. A third Manifest,
`manifest-external-redis.yaml`, maps `core/datastore/redis` to
`helm/redis-external`, which runs no cache:

<!-- quotes: manifest-external-redis.yaml -->
```yaml
        # The referenced realization: it runs no cache and points the
        # installation at the server the Release names.
        core/datastore/redis: helm/redis-external
```

Its Release names that Manifest, the address the server answers on, on the
module's `cache` component, and on the four components that connect to the
cache (the API server, the worker, the scheduler and the plugin runtime) the
Secret that holds the password, through the `credential` slot of their
connection:

<!-- quotes: release-external-redis.yaml -->
```yaml
  manifest: dify-on-kubernetes-external-redis
[… omitted: the parameters and the boundary, as in release.yaml]
            worker:
              infra:
                engine_version: "1.21.1"
              uses:
[… omitted: the connection to the object store, as in release.yaml]
                cache:
                  redis:
                    features:
                      credential:
                        type: core/referenced-secret
                        infra:
                          origin: dify-cache
[… omitted: the same attachment on the API server, the scheduler and the plugin runtime]
            # The address the existing Redis server answers on, and the
            # password it asks for.
            cache:
              infra:
                overrides:
                  host: redis.example.com
              features:
                password:
                  type: core/referenced-secret
                  infra:
                    origin: dify-cache
```

<!-- quotes: command-build-release-external-redis -->
```bash
aggrega build --release release-external-redis.yaml --auto-pull
```

The build writes an `ExternalName` Service in place of the cache:

<!-- quotes: release-external-redis:boundaries/platform/helm/dify-zdcache-service.yaml -->
```yaml
spec:
  type: ExternalName
  externalName: redis.example.com
  ports:
    - port: 6379
```

and the API server reads the password from the Secret `dify-cache`, under the
data key `value`, and puts it into the broker's address:

<!-- quotes: release-external-redis:boundaries/platform/helm/dify-zdapi-statefulset.yaml -->
```yaml
            - name: REDIS_PASSWORD
              valueFrom:
                secretKeyRef:
                  name: dify-cache
                  key: value
[… omitted: the other variables]
            - name: CELERY_BROKER_URL
              value: redis://:$(REDIS_PASSWORD)@redis.example.com:6379/1
```

The worker and the scheduler carry the same two variables. The plugin runtime
carries `REDIS_PASSWORD` alone, which is how it reads the password. Kubernetes
fills `$(REDIS_PASSWORD)` into the address as it is, so the password goes into
an address unescaped: it holds only characters an address carries as they are,
and none that an address reads as punctuation, such as `@`, `/` and `:`.
Generate it with `openssl rand -hex`, which writes only digits and the letters
a to f:

<!-- quotes: command-cache-secret -->
```bash
kubectl create secret generic dify-cache -n dify \
  --from-literal=value="$(openssl rand -hex 32)"
```

and set the same value as the password of the Redis server. When the server
serves TLS alone, set `client_tls: true` on the `cache` component's `infra`,
and the address begins `rediss://`.

The reference stands for a server this Release does not run, so it refuses a
setting that would configure one, naming it. A container image on the cache
halts the build, as `release-external-redis-image.yaml` shows:

<!-- quotes: output:release-external-redis-image.txt -->
```text
[CATALOG_ERROR E0033]
  Recipe/FeatureRecipe assertions
  caused by: Recipe "redis-external" instance "dify.cache" assertion "no_image_runs": template: Recipe/redis-external/dify.cache/no_image_runs:1:186: executing "Recipe/redis-external/dify.cache/no_image_runs" at <fail (printf "infra.overrides.image is %q, and this realization reaches a server this Release does not run, so no container image runs here: remove infra.overrides.image from the Release, or map this component to redis on helm, which runs the image it names" (toString $image))>: error calling fail: assertion failed: infra.overrides.image is "redis:7", and this realization reaches a server this Release does not run, so no container image runs here: remove infra.overrides.image from the Release, or map this component to redis on helm, which runs the image it names
```

The memory cap, the eviction policy, the number of databases, the append-only
file, a persistent volume and a certificate attached to the server are refused
the same way: they belong to whoever runs the server.

## Gateway API and Ingress

Dify's own installation serves everything on one hostname: its
[reverse proxy](https://github.com/langgenius/dify/blob/1.21.1/docker/nginx/conf.d/default.conf.template)
sends the console's API paths and the application API to the API server, the
plugin endpoint path `/e/` to the plugin runtime, and every other path to the
front end. The catalog has that proxy as a Component of its own,
`core/ai-agent/dify-reverse-proxy`, which an Aggregate composes beside the
module and wires to the three components the module exports for it, `api`,
`console` and `plugins`. Each connection delivers the target's Service address
through an inject block, and the proxy writes its routing table from those
addresses. `aggregate-one-hostname.yaml` is `aggregate.yaml` with that
component added:

<!-- quotes: aggregate-one-hostname.yaml -->
```yaml
  components:
[… omitted: the object store, as in aggregate.yaml]
    # Dify's reverse proxy, composed beside the module and wired to the three
    # components the module exports for it. Each connection delivers the
    # target's Service address through its inject block, which the proxy
    # writes its routing table from.
    proxy:
      type: core/ai-agent/dify-reverse-proxy
      uses:
        api:
          api:
            target: dify.api
            inject:
              env:
                - { in: API_HOST, from: host }
                - { in: API_PORT, from: port }
        console:
          console:
            target: dify.console
            inject:
              env:
                - { in: CONSOLE_HOST, from: host }
                - { in: CONSOLE_PORT, from: port }
        plugin_daemon:
          plugins:
            target: dify.plugins
            inject:
              env:
                - { in: PLUGIN_DAEMON_HOST, from: host }
                - { in: PLUGIN_DAEMON_PORT, from: port }
```

`manifest-one-hostname.yaml` is `manifest.yaml` with one more mapping, a Helm
Recipe for the proxy. `core/http-route` writes an HTTP route for a gateway the
cluster's Gateway API implementation runs. The Release attaches it to the proxy
alone, names the gateway, and sets both addresses the installation composes,
the console's and the API's, to the one hostname:

<!-- quotes: release-one-hostname.yaml -->
```yaml
      components:
[… omitted: the object store and its key pair, as in release.yaml]
        # The one hostname goes to the reverse proxy, which sends each path
        # to its component.
        proxy:
          features:
            route:
              type: core/http-route
              infra:
                control_plane_present: true
                host: dify.example.com
                gateway_name: dify-gateway
                gateway_namespace: gateway-system
                service_port: 8080
      aggregates:
        dify:
          components:
            # A browser opens the console at the API server's console_url and
            # calls the API at the console's external_base_url: the same one hostname.
            api:
              infra:
                engine_version: "1.21.1"
                console_url: "https://dify.example.com"
                external_base_url: "https://dify.example.com"
[… omitted: the connection to the object store, as in release.yaml]
            console:
              infra:
                engine_version: "1.21.1"
                external_base_url: "https://dify.example.com"
```

<!-- quotes: command-build-release-one-hostname -->
```bash
aggrega build --release release-one-hostname.yaml --auto-pull
```

The route sends every path on the hostname to the proxy's Service:

<!-- quotes: release-one-hostname:boundaries/platform/helm/proxy--route--proxy-httproute-dify-proxy-route.yaml -->
```yaml
spec:
  parentRefs:
    - name: dify-gateway
      namespace: gateway-system
  hostnames:
    - dify.example.com
  rules:
    - matches:
        - path:
            type: PathPrefix
            value: /
      backendRefs:
        - name: proxy-default
          port: 8080
```

The proxy's routing table is a ConfigMap. Each location forwards to the Service
of the component its path belongs to, and every location sets the forwarding
headers Dify's own proxy sets. `/console/api`, `/api`, `/v1`, `/openapi`,
`/files`, `/mcp`, `/triggers`, `/callbacks/human-input/v2/im/` and the two
`/.well-known/oauth-` paths go to the API server on port 5001; `/e/` goes to the
plugin runtime on port 5002, and `/` to the front end on port 3000:

<!-- quotes: release-one-hostname:boundaries/platform/helm/proxy/config/dify-reverse-proxy-config.yaml -->
```yaml
        location /console/api {
            proxy_pass http://dify-zdapi-default:5001;
[… omitted: the forwarding headers each location sets, and the locations from /api to /files]
        location /e/ {
            proxy_pass http://dify-zdplugins-default:5002;
            proxy_set_header Dify-Hook-Url $scheme://$host$request_uri;
[… omitted: the forwarding headers, as above]
        location / {
            proxy_pass http://dify-zdconsole-default:3000;
```

A request under `/e/` reaches the plugin runtime, which answers it; the proxy
passes it the address the caller used in a `Dify-Hook-Url` header, built from
the scheme, host and path of the request the proxy receives. Dify's own
proxy also routes `/socket.io/` to a service that carries real-time workflow
collaboration, which the module does not run, so this table has no such
location: a request for that path reaches the front end.

The API server then composes its addresses from the one hostname: the links to
the pages the front end serves and the plugin endpoint address the console
shows are on it:

<!-- quotes: release-one-hostname:boundaries/platform/helm/dify-zdapi-statefulset.yaml -->
```yaml
            - name: ENDPOINT_URL_TEMPLATE
              value: https://dify.example.com/e/{hook_id}
            - name: TRIGGER_URL
              value: https://dify.example.com
[… omitted: the origins the console is admitted from]
            - name: APP_WEB_URL
              value: https://dify.example.com
```

On a cluster with an Ingress controller instead, `release-one-hostname-ingress.yaml`
attaches `core/public-ingress` to the proxy, with the same hostname and
addresses, and names the Secret holding the certificate, `dify-tls`, in the
namespace `dify`:

<!-- quotes: release-one-hostname-ingress.yaml -->
```yaml
        proxy:
          features:
            ingress:
              type: core/public-ingress
              infra:
                control_plane_present: true
                host: dify.example.com
                service_port_name: http
                tls_secret: dify-tls
```

<!-- quotes: command-build-release-one-hostname-ingress -->
```bash
aggrega build --release release-one-hostname-ingress.yaml --auto-pull
```

<!-- quotes: release-one-hostname-ingress:boundaries/platform/helm/proxy--ingress--proxy-ingress-dify-proxy-ingress.yaml -->
```yaml
spec:
  tls:
    - secretName: dify-tls
      hosts:
        - dify.example.com
  rules:
    - host: dify.example.com
      http:
        paths:
          - path: /
            pathType: Prefix
            backend:
              service:
                name: proxy-default
                port:
                  name: http
```

A route carries no certificate: TLS for the hostname is configured on the
gateway's listener, and a gateway in another namespace accepts the route from
`dify` only where that listener admits routes from other namespaces.

To try the layout on a cluster with no gateway, set `console_url` and both
`external_base_url` values to `http://127.0.0.1:8080`, leave out the route, and
reach the proxy through a port forward; the console, the API and the plugin
endpoints all answer on that one address:

<!-- quotes: command-forward-proxy -->
```bash
kubectl port-forward -n dify svc/proxy-default 8080:8080
```

### Two hostnames

The console and the API can each have a hostname of their own instead. The
same Aggregate serves them: the Release attaches the API hostname's route to
the proxy, whose table sends `/e/` to the plugin runtime, and the console
hostname's route to the front end; `core/http-route` goes on the proxy and on
the `console` component, and the two addresses name the two hostnames:

<!-- quotes: release-gateway-api.yaml -->
```yaml
        proxy:
          features:
            route:
              type: core/http-route
              infra:
                control_plane_present: true
                host: api.dify.example.com
                gateway_name: dify-gateway
                gateway_namespace: gateway-system
                service_port: 8080
      aggregates:
        dify:
          components:
            # A browser opens the console at the API server's console_url and
            # calls the API at the console's external_base_url: one hostname each,
            # the API's through the proxy.
            api:
              infra:
                engine_version: "1.21.1"
                console_url: "https://dify.example.com"
                external_base_url: "https://api.dify.example.com"
[… omitted: the connection to the object store, as in release.yaml]
            console:
              infra:
                engine_version: "1.21.1"
                external_base_url: "https://api.dify.example.com"
              features:
                route:
                  type: core/http-route
                  infra:
                    control_plane_present: true
                    host: dify.example.com
                    gateway_name: dify-gateway
                    gateway_namespace: gateway-system
                    service_port: 3000
```

<!-- quotes: command-build-release-gateway-api -->
```bash
aggrega build --release release-gateway-api.yaml --auto-pull
```

The API hostname's route sends every path to the proxy, and the console
hostname's route every path to the front end:

<!-- quotes: release-gateway-api:boundaries/platform/helm/proxy--route--proxy-httproute-dify-proxy-route.yaml -->
```yaml
spec:
  parentRefs:
    - name: dify-gateway
      namespace: gateway-system
  hostnames:
    - api.dify.example.com
  rules:
    - matches:
        - path:
            type: PathPrefix
            value: /
      backendRefs:
        - name: proxy-default
          port: 8080
```

The console's route is the same for `dify.example.com`, to
`dify-zdconsole-default` on port 3000. The API server writes the addresses it
composes from the two hostnames: the links to the pages the front end serves,
such as a published application's, on the console's hostname, and the API's
other addresses on the API's hostname, among them the address the console shows
for a plugin endpoint, which the proxy's table sends to the plugin runtime:

<!-- quotes: release-gateway-api:boundaries/platform/helm/dify-zdapi-statefulset.yaml -->
```yaml
            - name: ENDPOINT_URL_TEMPLATE
              value: https://api.dify.example.com/e/{hook_id}
            - name: TRIGGER_URL
              value: https://api.dify.example.com
[… omitted: the console's address and the origins it is admitted from]
            - name: APP_WEB_URL
              value: https://dify.example.com
```

The example's check script asserts what the build writes in this layout: the
proxy's routing table, that the API hostname's route (or Ingress) targets the
proxy, and that `ENDPOINT_URL_TEMPLATE` names the API hostname. A request for
`/e/` through the proxy is made live in the one-hostname layout on a local
cluster; the route from the API hostname to the proxy is asserted by the build,
not requested, since that cluster runs no gateway.

With an Ingress controller, `release-ingress.yaml` does the same with
`core/public-ingress` on the proxy and on the `console` component:

<!-- quotes: release-ingress.yaml -->
```yaml
        proxy:
          features:
            ingress:
              type: core/public-ingress
              infra:
                control_plane_present: true
                host: api.dify.example.com
                service_port_name: http
                tls_secret: dify-tls
```

<!-- quotes: command-build-release-ingress -->
```bash
aggrega build --release release-ingress.yaml --auto-pull
```

## Moving to a newer Dify

The catalog's Components carry a default version for each image they run, and
a Release replaces it with `infra.engine_version` on the component. The
example's Release names the version on each component that runs a Dify image,
`api`, `worker`, `scheduler` and `console`, and on the plugin runtime,
`plugins`, whose releases are numbered apart from Dify's:

<!-- quotes: release.yaml -->
```yaml
            api:
              infra:
                # The Dify version the installation runs: every component that
                # runs a Dify image names it, and the plugin runtime names the
                # version of its own release line.
                engine_version: "1.21.1"
[… omitted: the console's address and version, and the worker's and the scheduler's version, the same Dify version]
            plugins:
              infra:
                engine_version: "0.6.18-local"
```

To run another version, change these values to image tags that exist for
`langgenius/dify-api`, `langgenius/dify-web` and `langgenius/dify-plugin-daemon`,
then build and apply as in [Run it](#run-it). The build writes the new tags in
the workloads of those components; the sandbox and the other components keep
the catalog's defaults.

## Adding the object store to a running installation

An installation applied without the store keeps its files, the workspace's
private key among them, on the volume the API server claims. The API server
still claims that volume with the store wired, so the files can be copied from
it with Dify's own command. That command loads Dify a second time in the API
server's container, and at the default memory limit of `1Gi` the kernel ends it.
For the copy, give the container more in the Release, under the `infra` of `api`:

<!-- quotes: release-adopt-store -->
```yaml
            api:
              infra:
                compute:
                  memory: 2Gi
```

Create the store's two Secrets, then build and apply the Release as in
[Run it](#run-it). Dify now reads the store, which holds none of those files:
uploads made before cannot be opened, and the model credentials stored before
stop working once Dify's cached copy of them expires. Copy the files in the API
server's pod:

<!-- quotes: command-adopt-store -->
```bash
kubectl exec -n dify dify-zdapi-0 -- flask migrate-oss --force
```

The command reads the volume, writes each file the store does not hold yet, and
records the store as the place of the uploaded files in Dify's database
([`storage.py`](https://github.com/langgenius/dify/blob/1.21.1/api/commands/storage.py#L579-L612)).
`--force` skips its confirmation prompt. The volume keeps its copy. Once the
files are in the store you can take `compute` out of the Release again.

## What the installation leaves out

The description of `core/dify`
([the module as published](https://github.com/aggrega-ai/aggrega-hub/blob/main/aggrega-catalog/aggregate/core/dify/1.0.2/aggregate.yaml))
says what it does not compose:

> It ships no reverse proxy, no agent shell-workspace tier and no real-time
> workflow collaboration. Knowledge bases need an object store, which on helm
> a Release wires to the file_storage connection of api and of worker.

Two of these the catalog offers as Components of their own. The object store is
the one every Release of this guide runs, and [Gateway API and
Ingress](#gateway-api-and-ingress) composes the reverse proxy beside the module.
The other two are parts of Dify's own Docker Compose installation that this one
does not run:

- **The agent shell workspace**: the services `agent_backend`, `local_sandbox`
  and `agent_ssrf_proxy`, which Dify's Compose file starts by default.
- **Real-time workflow collaboration**: the service `api_websocket`, behind the
  path `/socket.io/`.

The description also says how the cache and the vector store run:

> The cache and the vector datastore run without authentication.

That describes the cache the module composes; [a Redis server you already
run](#external-postgresql-and-redis) takes a password.

## Dify's licence

Dify is published under a modified Apache License 2.0. Its `LICENSE` file at
the tested version, linked at the top of this page, opens its additional
conditions with these:

> 1. Dify may be utilized commercially, including as a backend service for
> other applications or as an application development platform for
> enterprises. Should the conditions below be met, a commercial license must be
> obtained from the producer:
>
> a. Multi-tenant service: Unless explicitly authorized by Dify in writing, you
> may not use the Dify source code to operate a multi-tenant environment.
>
> - Tenant Definition: Within the context of Dify, one tenant corresponds to
>   one workspace. The workspace provides a separated area for each tenant's
>   data and configurations.
>
> b. LOGO and copyright information: In the process of using Dify's frontend,
> you may not remove or modify the LOGO or copyright information in the Dify
> console or applications. This restriction is inapplicable to uses of Dify
> that do not involve its frontend.
>
> - Frontend Definition: For the purposes of this license, the "frontend" of
>   Dify includes all components located in the `web/` directory when running
>   Dify from the raw source code, or the "web" image when running Dify with
>   Docker.

The installation this guide builds has one workspace, the one its first-time
setup creates, and runs Dify's `web` image as published.

## Remove it

Deleting the namespace removes the installation, the volumes it claimed and the
Secret:

<!-- quotes: command-remove -->
```bash
kubectl delete namespace dify
```
