#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Cognitio s.r.l.
#
# Builds every Release of this example and checks each outcome against the one
# the guide authoring/kubernetes/dify.md of this repository describes, then
# holds the guide's quoted blocks to what the builds wrote and printed.
#
#   - Every Release that completes writes the Dify images at the versions the
#     guide says it is tested against, which its one sentence names and this
#     script reads, and places every file it writes in the namespace dify,
#     the egress proxy's configuration included.
#   - release.yaml writes the installation alone: no network policy, route or
#     ingress, one replica of each workload, each of the five credentials read
#     from the Secret dify-credentials under its data key, and the console and
#     the API at the two local addresses a port forward serves.
#   - Every Release that completes runs the object store the API server and
#     the worker share: both write STORAGE_TYPE s3 with the store's address,
#     the bucket dify-files, path addressing and the key pair the store itself
#     reads, from the Secrets dify-store-key-id and dify-store-secret-key, and
#     both start behind a step that waits for the store.
#   - release-marketplace.yaml writes the same installation with the plugin
#     marketplace on: MARKETPLACE_ENABLED is absent from the API server, the
#     worker and the scheduler, where release.yaml writes it as "false" on
#     each of the three.
#   - release-network-policies.yaml writes 18 network policies: a caller
#     allowlist on each component but the worker and the scheduler, an egress
#     allowlist on all ten. The object store carries neither, and the egress
#     policies of the API server and the worker alone admit it, on port 8333.
#     The API server's other connections are admitted at both
#     ends; the egress policies of the proxy and the plugin runtime each admit
#     0.0.0.0/0 except the private, loopback, link-local and multicast
#     ranges, and no other policy admits an address range; and the API
#     server's and the console's caller allowlists admit the namespace
#     gateway-system.
#   - release-one-hostname.yaml (aggregate-one-hostname.yaml composes Dify's
#     reverse proxy beside the module, manifest-one-hostname.yaml maps it)
#     writes one HTTP route, path / to the proxy, and the proxy's routing
#     table: ten locations to the API server on 5001, /e/ to the plugin
#     runtime on 5002, / to the console on 3000, and none for /socket.io/;
#     the API server's APP_WEB_URL and ENDPOINT_URL_TEMPLATE name the one
#     hostname. release-one-hostname-ingress.yaml writes one Ingress the same
#     way.
#   - release-gateway-api.yaml writes the same table, an HTTP route to the
#     proxy for the API's hostname and one to the console for the console's,
#     path / to each Service; release-ingress.yaml writes the Ingresses the
#     same way. ENDPOINT_URL_TEMPLATE names the API's hostname, which the
#     proxy answers /e/ on.
#   - release-external-postgres.yaml runs no database: it writes an
#     ExternalName Service for the existing server, and the API server reads
#     the database password from dify-credentials.
#   - release-external-redis.yaml runs no cache: it writes an ExternalName
#     Service for the existing server, and the API server, the worker and the
#     scheduler read REDIS_PASSWORD from the Secret dify-cache before the
#     broker address that names it, which the plugin runtime reads alone.
#     release-external-redis-image.yaml names a container image on the cache,
#     which the reference refuses.
#   - release-plugin-replicas.yaml writes two plugin runtimes over the same
#     object store: two replicas, the bucket, the endpoint and path style and
#     the two keys read from the store's Secrets, with the working path on each
#     pod's own volume.
#   - The Releases that halt exit non-zero and write no dist/, with the
#     refusal written below for it, which names the one fault the Release
#     carries (release-worker-callers.yaml: a caller allowlist on the worker;
#     release-external-redis-image.yaml: a container image on a cache this
#     Release does not run). Each refusal is written as the parts each of its lines
#     carries, in order.
#   - The guide names the tested versions in one sentence, and every
#     block it marks with a quotes marker matches what it names
#     (scripts/check-quoted-blocks.sh): a file of this folder; a file a build
#     wrote, under the name of its Release file without .yaml; what a build
#     printed, as output:<Release file without .yaml>.txt, with this folder
#     written <workspace>; or a command, by the name the commands below give
#     it, each Release's build command among them.
#   - The guide says the cache's password goes into an address unescaped and
#     generates it with openssl rand -hex, which this script reads.
#
# Every build runs through ./build-release.sh, with the aggrega binary that
# helper resolves -- AGGREGA_BIN, when it is set. Each build passes
# --auto-pull, because lockfiles are not shipped, and --no-color, so the
# output is read as plain text.
#
# Usage: ./check.sh [-- EXTRA aggrega build args]
#   Everything after -- is passed to every build, after the arguments above.
#
# Prints one line per build and one for the guide, and exits 1 if any outcome
# differs from its expectation, printing the output of each build that
# differed. Exits 2 before building anything if a dist/ directory is already
# here: each build writes dist/, and the script moves each tree away to read
# it, so it starts from none and leaves none.
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOCS="$(cd "$HERE/../../.." && pwd)"
GUIDE="$DOCS/authoring/kubernetes/dify.md"

# The upstream versions the guide says it is tested against, read from its one
# sentence naming them: the image tags every completed build must write.
SENTENCE_RE='tested against Dify ([^ ,]+), its plugin runtime ([^ ,]+) and its code sandbox ([^ ,]+),'
DIFY_VERSION=""
PLUGIN_RUNTIME_VERSION=""
SANDBOX_VERSION=""
if [ -f "$GUIDE" ]; then
  guide_text="$(tr '\n' ' ' < "$GUIDE" | tr -s ' ')"
  if [[ "$guide_text" =~ $SENTENCE_RE ]]; then
    DIFY_VERSION="${BASH_REMATCH[1]}"
    PLUGIN_RUNTIME_VERSION="${BASH_REMATCH[2]}"
    SANDBOX_VERSION="${BASH_REMATCH[3]}"
  fi
fi

die() { printf 'check: %s\n' "$*" >&2; exit 2; }

declare -a EXTRA=()
while [ "$#" -gt 0 ]; do
  case "$1" in
    --) shift; EXTRA=("$@"); break ;;
    -h|--help)
      printf 'Usage: ./check.sh [-- EXTRA aggrega build args]\n'
      printf '  Builds every Release and checks each outcome against the guide\n'
      printf '  authoring/kubernetes/dify.md: what each Release that completes writes,\n'
      printf '  and the refusal the one that halts prints. Then checks the blocks the\n'
      printf '  guide quotes. Exits 1 on any mismatch. The binary is the one\n'
      printf '  ./build-release.sh resolves (AGGREGA_BIN when set).\n'
      exit 0 ;;
    *) die "unknown argument: $1 (pass aggrega build arguments after --)" ;;
  esac
done

# The commands the guide gives that no build here runs, drafting the example
# and running it on a cluster, and the lines it has a reader add to a Release
# before copying files into the store. Each block of the guide marked with one of these
# names holds exactly its text. They are written here as well as in the guide,
# on purpose, so a change to a command the guide gives is a change made beside
# the builds that check the rest of the page.
COMMANDS=()
guide_command() { COMMANDS+=(--literal "$1=$2"); }
guide_command command-draft 'aggrega draft --example dify-on-kubernetes'
guide_command command-enter 'cd dify-on-kubernetes'
# Text the guide shows, so what the shell would expand in it is written
# unexpanded.
# shellcheck disable=SC2016
guide_command command-secret 'kubectl create namespace dify
kubectl create secret generic dify-credentials -n dify \
  --from-literal=secret-key="$(openssl rand -hex 32)" \
  --from-literal=db-password="$(openssl rand -hex 32)" \
  --from-literal=code-execution-key="$(openssl rand -hex 32)" \
  --from-literal=plugin-daemon-key="$(openssl rand -hex 32)" \
  --from-literal=inner-api-key="$(openssl rand -hex 32)"'
# shellcheck disable=SC2016
guide_command command-store-secret 'kubectl create secret generic dify-store-key-id -n dify \
  --from-literal=value="$(openssl rand -hex 16)"
kubectl create secret generic dify-store-secret-key -n dify \
  --from-literal=value="$(openssl rand -hex 32)"'
# shellcheck disable=SC2016
guide_command command-cache-secret 'kubectl create secret generic dify-cache -n dify \
  --from-literal=value="$(openssl rand -hex 32)"'
guide_command command-apply 'kubectl apply -n dify -R -f dist/boundaries/platform/helm/
kubectl get deploy,sts -n dify -o name | xargs -n1 kubectl rollout status -n dify --timeout=15m'
guide_command command-forward-api 'kubectl port-forward -n dify svc/dify-zdapi-default 5001:5001'
guide_command command-forward-console 'kubectl port-forward -n dify svc/dify-zdconsole-default 3000:3000'
guide_command command-forward-proxy 'kubectl port-forward -n dify svc/proxy-default 8080:8080'
guide_command command-health 'curl -sS http://127.0.0.1:5001/health'
guide_command release-adopt-store '            api:
              infra:
                compute:
                  memory: 2Gi'
guide_command command-adopt-store 'kubectl exec -n dify dify-zdapi-0 -- flask migrate-oss --force'
guide_command command-remove 'kubectl delete namespace dify'

RELEASES="release release-marketplace release-network-policies release-one-hostname release-one-hostname-ingress release-gateway-api release-ingress release-external-postgres release-external-redis release-external-redis-image release-plugin-replicas release-worker-callers"

# What each Release does: complete, or halt with this refusal.
expectation() {
  case "$1" in
    release-worker-callers|release-external-redis-image) printf 'halt' ;;
    *) printf 'complete' ;;
  esac
}

# refusal <release>: the refusal a Release that halts prints. Each line holds
# the parts one line of the output carries, in order, separated by a tab.
refusal() {
  case "$1" in
    release-worker-callers)
      printf '%s\t%s\n' '[CATALOG_ERROR E0364]' 'instance dify.worker'
      printf '%s\t%s\n' 'core/caller-allowlist attachment "callers" on "dify-zdworker"' '"dify-zdworker" declares no container port in its render' ;;
    release-external-redis-image)
      printf '%s\n' '[CATALOG_ERROR E0033]'
      printf '%s\n' 'Recipe/FeatureRecipe assertions'
      printf '%s\t%s\t%s\n' 'Recipe "redis-external" instance "dify.cache"' 'assertion "no_image_runs"' 'infra.overrides.image is "redis:7"' ;;
  esac
}

# carries <text> <parts>: succeeds when one line of text holds every part, in
# order; parts are separated by a tab.
carries() {
  local line rest part found
  local -a parts
  IFS=$'\t' read -r -a parts <<< "$2"
  while IFS= read -r line; do
    rest="$line"; found=1
    for part in "${parts[@]}"; do
      case "$rest" in
        *"$part"*) rest="${rest#*"$part"}" ;;
        *) found=0; break ;;
      esac
    done
    [ "$found" -eq 1 ] && return 0
  done <<< "$1"
  return 1
}

ls "$HERE"/release*.lock > /dev/null 2>&1 && die "$HERE holds a release*.lock; remove it first: two refusals write one while they halt"
[ -e "$HERE/dist" ] && die "$HERE/dist exists; remove it first — the builds write dist/ and this script reads each tree it gets"
[ -f "$GUIDE" ] || die "no guide at $GUIDE"
[ -n "$DIFY_VERSION" ] || die "no sentence of $GUIDE reads \"tested against Dify <version>, its plugin runtime <version> and its code sandbox <version>\""

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK" "$HERE/dist"; rm -f "$HERE"/release*.lock' EXIT
mkdir -p "$WORK/bin" "$WORK/output"

# One binary for every build, resolved once by the shared helper the builds
# run through.
AGGREGA_BIN="$("$DOCS/scripts/build-release.sh" --print-binary --build-into "$WORK/bin" 2>"$WORK/binary.log")" \
  || { cat "$WORK/binary.log" >&2; die "build-release.sh resolved no aggrega binary"; }
export AGGREGA_BIN

# build <release>: one build, its output to $WORK/<release>.log and, with this
# folder written <workspace>, to $WORK/output/<release>.txt; its tree to
# $WORK/<release>.dist. Prints its exit status.
build() {
  local status=0
  "$HERE/build-release.sh" "$1.yaml" -- --auto-pull --no-color ${EXTRA[@]+"${EXTRA[@]}"} \
    > "$WORK/$1.log" 2>&1 || status=$?
  if [ -d "$HERE/dist" ]; then mv "$HERE/dist" "$WORK/$1.dist"; fi
  sed "s|$HERE|<workspace>|g" "$WORK/$1.log" > "$WORK/output/$1.txt"
  printf '%s' "$status"
}

# problem <text>: records why a completed build does not match what the guide
# shows. The first one recorded is the one reported.
PROBLEM=""
problem() { [ -n "$PROBLEM" ] || PROBLEM="$1"; }
want() { case "$1" in *"$2"*) ;; *) problem "$3" ;; esac; }
refuse() { case "$1" in *"$2"*) problem "$3" ;; *) ;; esac; }

H=boundaries/platform/helm

# The address range the network policies of release-network-policies.yaml admit
# for the proxy and the plugin runtime, as the policy writes it.
IP_BLOCK='          ipBlock:
            cidr: "0.0.0.0/0"
            except:
              - "10.0.0.0/8"
              - "100.64.0.0/10"
              - "127.0.0.0/8"
              - "169.254.0.0/16"
              - "172.16.0.0/12"
              - "192.168.0.0/16"
              - "224.0.0.0/4"'

# read_file <dir> <file>: records a problem when dir/file is missing, and sets
# text to the file's content, or to nothing when it is missing.
read_file() {
  text=""
  if [ -f "$1/$2" ]; then text="$(cat "$1/$2")"; else problem "wrote no $2"; fi
}

# count <dir> <text>: the number of files under dir holding text.
count() { grep -rlF -- "$2" "$1" | wc -l | tr -d ' '; }

# file_store <dir>: the object store the API server and the worker share, wired
# to both under one key pair.
file_store() {
  local d="$1" f
  read_file "$d" "$H/files-statefulset.yaml"
  want "$text" $'- name: AWS_ACCESS_KEY_ID\n              valueFrom:\n                secretKeyRef:\n                  name: dify-store-key-id\n                  key: value' "the object store does not read its access key from dify-store-key-id"
  want "$text" $'- name: AWS_SECRET_ACCESS_KEY\n              valueFrom:\n                secretKeyRef:\n                  name: dify-store-secret-key\n                  key: value' "the object store does not read its secret key from dify-store-secret-key"
  for f in dify-zdapi-statefulset dify-zdworker-deployment; do
    read_file "$d" "$H/$f.yaml"
    want "$text" $'- name: S3_ACCESS_KEY\n              valueFrom:\n                secretKeyRef:\n                  name: dify-store-key-id\n                  key: value' "$f.yaml does not read S3_ACCESS_KEY from dify-store-key-id under value"
    want "$text" $'- name: S3_SECRET_KEY\n              valueFrom:\n                secretKeyRef:\n                  name: dify-store-secret-key\n                  key: value' "$f.yaml does not read S3_SECRET_KEY from dify-store-secret-key under value"
    want "$text" $'- name: STORAGE_TYPE\n              value: s3\n            - name: S3_ENDPOINT\n              value: http://files-default:8333\n            - name: S3_REGION\n              value: us-east-1\n            - name: S3_BUCKET_NAME\n              value: dify-files\n            - name: S3_ADDRESS_STYLE\n              value: path' "$f.yaml does not keep its files in the bucket dify-files at http://files-default:8333"
    want "$text" $'- name: wait-for-file-storage\n' "$f.yaml does not wait for the object store"
  done
}

# common <dir>: what every completed build writes.
common() {
  local d="$1" f
  file_store "$d"
  read_file "$d" "$H/dify-zdapi-statefulset.yaml"
  want "$text" "image: langgenius/dify-api:$DIFY_VERSION" "the API server does not run langgenius/dify-api:$DIFY_VERSION"
  read_file "$d" "$H/dify-zdworker-deployment.yaml"
  want "$text" "image: langgenius/dify-api:$DIFY_VERSION" "the worker does not run langgenius/dify-api:$DIFY_VERSION"
  read_file "$d" "$H/dify-zdscheduler-deployment.yaml"
  want "$text" "image: langgenius/dify-api:$DIFY_VERSION" "the scheduler does not run langgenius/dify-api:$DIFY_VERSION"
  read_file "$d" "$H/dify-zdconsole-deployment.yaml"
  want "$text" "image: langgenius/dify-web:$DIFY_VERSION" "the console does not run langgenius/dify-web:$DIFY_VERSION"
  read_file "$d" "$H/dify-zdplugins-statefulset.yaml"
  want "$text" "image: langgenius/dify-plugin-daemon:$PLUGIN_RUNTIME_VERSION" "the plugin runtime does not run langgenius/dify-plugin-daemon:$PLUGIN_RUNTIME_VERSION"
  if [ "$2" != release-plugin-replicas ]; then
    want "$text" $'  replicas: 1\n' "the plugin runtime does not run one replica"
  fi
  want "$text" $'  volumeClaimTemplates:\n    - apiVersion: v1\n      kind: PersistentVolumeClaim\n      metadata:\n        name: storage' "the plugin runtime keeps no volume of its own"
  if [ "$2" != release-plugin-replicas ]; then
    want "$text" $'- name: PLUGIN_STORAGE_TYPE\n              value: local' "the plugin runtime does not keep its plugins on its own volume"
  fi
  read_file "$d" "$H/dify-zdsandbox-deployment.yaml"
  want "$text" "image: langgenius/dify-sandbox:$SANDBOX_VERSION" "the sandbox does not run langgenius/dify-sandbox:$SANDBOX_VERSION"
  while IFS= read -r f; do
    if ! grep -Eq '^  namespace: "?dify"?$' "$d/$f"; then
      problem "$f is not placed in the namespace dify"
    fi
  done < <(cd "$d" && find . -type f | sed 's|^\./||' | LC_ALL=C sort)
}

# proxy_table <dir>: the reverse proxy's routing table sends each of Dify's
# own proxy's paths to the component it belongs to, and no path to the
# real-time service the installation does not run.
proxy_table() {
  local d="$1" p
  read_file "$d" "$H/proxy/config/dify-reverse-proxy-config.yaml"
  for p in /console/api /api /v1 /openapi /files /mcp /.well-known/oauth-protected-resource \
           /.well-known/oauth-authorization-server /triggers /callbacks/human-input/v2/im/; do
    want "$text" "        location $p {"$'\n            proxy_pass http://dify-zdapi-default:5001;' "the proxy does not send $p to dify-zdapi-default:5001"
  done
  want "$text" $'        location /e/ {\n            proxy_pass http://dify-zdplugins-default:5002;\n            proxy_set_header Dify-Hook-Url $scheme://$host$request_uri;' "the proxy does not send /e/ to the plugin runtime, dify-zdplugins-default:5002, with the hook address"
  want "$text" $'        location / {\n            proxy_pass http://dify-zdconsole-default:3000;' "the proxy does not send / to dify-zdconsole-default:3000"
  refuse "$text" 'socket.io' "the proxy routes /socket.io/"
}

# proxy_route <dir> <host>: the HTTP route of host sends / to the proxy.
proxy_route() {
  read_file "$1" "$H/proxy--route--proxy-httproute-dify-proxy-route.yaml"
  want "$text" $'  parentRefs:\n    - name: dify-gateway\n      namespace: gateway-system\n  hostnames:\n    - '"$2" "the proxy's route does not attach to dify-gateway for $2"
  want "$text" $'            type: PathPrefix\n            value: /\n      backendRefs:\n        - name: proxy-default\n          port: 8080' "the proxy's route does not send / to proxy-default:8080"
}

# proxy_ingress <dir> <host>: the Ingress of host sends / to the proxy.
proxy_ingress() {
  read_file "$1" "$H/proxy--ingress--proxy-ingress-dify-proxy-ingress.yaml"
  want "$text" $'    - host: '"$2"$'\n      http:\n        paths:\n          - path: /\n            pathType: Prefix\n            backend:\n              service:\n                name: proxy-default\n                port:\n                  name: http' "the proxy's Ingress does not send $2/ to proxy-default"
  want "$text" $'    - secretName: dify-tls\n      hosts:\n        - '"$2" "the proxy's Ingress does not serve $2 with the certificate in dify-tls"
}

# api_addresses <dir> <console address> <API address>: the API server's
# addresses name the hostnames the Release sets: the pages the front end
# serves on the console's, the plugin endpoint and the triggers on the API's.
api_addresses() {
  read_file "$1" "$H/dify-zdapi-statefulset.yaml"
  want "$text" $'- name: APP_WEB_URL\n              value: '"$2" "the API server's APP_WEB_URL is not $2"
  want "$text" $'- name: ENDPOINT_URL_TEMPLATE\n              value: '"$3"'/e/{hook_id}' "the API server's plugin endpoint address is not $3/e/{hook_id}"
  want "$text" $'- name: TRIGGER_URL\n              value: '"$3" "the API server's TRIGGER_URL is not $3"
  want "$text" $'- name: CONSOLE_CORS_ALLOW_ORIGINS\n              value: '"$2" "the API server does not admit the console at $2"
}

# inspect <release> <dir>: checks the tree a completed build wrote.
inspect() {
  local d="$2" text n
  common "$d" "$1"
  case "$1" in
    release)
      n="$(find "$d" -type f | wc -l | tr -d ' ')"
      [ "$n" = 26 ] || problem "wrote $n files instead of 26"
      [ "$(count "$d" 'kind: NetworkPolicy')" = 0 ] || problem "wrote a network policy"
      [ "$(count "$d" 'kind: HTTPRoute')" = 0 ] || problem "wrote an HTTP route"
      [ "$(count "$d" 'kind: Ingress')" = 0 ] || problem "wrote an Ingress"
      [ "$(grep -rh '^  replicas:' "$d" | sort -u)" = '  replicas: 1' ] || problem "a workload does not run one replica"
      # Each reference as "<Secret> <data key>": the five credentials from one
      # Secret, the store's key pair from two of its own.
      [ "$(grep -rh -A2 'secretKeyRef:' "$d" | sed -n 's/^ *name: //p; s/^ *key: //p' | paste -d' ' - - | LC_ALL=C sort -u)" = "$(printf '%s\n' \
        'dify-credentials code-execution-key' 'dify-credentials db-password' 'dify-credentials inner-api-key' \
        'dify-credentials plugin-daemon-key' 'dify-credentials secret-key' 'dify-store-key-id value' 'dify-store-secret-key value')" ] \
        || problem "the credentials are not read from dify-credentials under the five data keys, and the store's key pair from its two Secrets"
      read_file "$d" "$H/dify-zdconsole-deployment.yaml"
      want "$text" $'- name: CONSOLE_API_URL\n              value: http://127.0.0.1:5001' "the browser does not call the API at http://127.0.0.1:5001"
      read_file "$d" "$H/dify-zdapi-statefulset.yaml"
      want "$text" $'- name: CONSOLE_CORS_ALLOW_ORIGINS\n              value: http://127.0.0.1:3000' "the API server does not admit the console at http://127.0.0.1:3000"
      want "$text" $'- name: APP_WEB_URL\n              value: http://127.0.0.1:3000' "the API server's APP_WEB_URL is not the console's address"
      for f in zdapi-statefulset zdworker-deployment zdscheduler-deployment; do
        read_file "$d" "$H/dify-$f.yaml"
        want "$text" $'- name: MARKETPLACE_ENABLED\n              value: "false"' "dify-$f.yaml does not write MARKETPLACE_ENABLED as \"false\""
      done
      ;;
    release-marketplace)
      n="$(find "$d" -type f | wc -l | tr -d ' ')"
      [ "$n" = 26 ] || problem "wrote $n files instead of 26"
      for f in zdapi-statefulset zdworker-deployment zdscheduler-deployment; do
        read_file "$d" "$H/dify-$f.yaml"
        refuse "$text" 'MARKETPLACE_ENABLED' "dify-$f.yaml writes MARKETPLACE_ENABLED, so the marketplace setting is not on for it"
      done
      ;;
    release-network-policies)
      [ "$(count "$d" 'kind: NetworkPolicy')" = 18 ] || problem "wrote $(count "$d" 'kind: NetworkPolicy') network policies instead of 18"
      [ "$(find "$d/$H" -name '*--callers--networkpolicy.yaml' | wc -l | tr -d ' ')" = 8 ] || problem "wrote a caller allowlist for other than eight components"
      [ "$(find "$d/$H" -name '*--egress--networkpolicy.yaml' | wc -l | tr -d ' ')" = 10 ] || problem "wrote an egress allowlist for other than ten components"
      refuse "$(find "$d/$H" -name 'dify-zdworker--callers*' -o -name 'dify-zdscheduler--callers*')" 'callers' "wrote a caller allowlist for the worker or the scheduler"
      # Two policies admit an address range, the proxy's and the plugin
      # runtime's, each the whole internet but the private, loopback,
      # link-local and multicast ranges.
      [ "$(count "$d" 'ipBlock')" = 2 ] || problem "$(count "$d" 'ipBlock') policies admit an address range instead of two"
      for t in proxy plugins; do
        read_file "$d" "$H/dify-zd$t--egress--networkpolicy.yaml"
        want "$text" "$IP_BLOCK" "dify-zd$t's egress policy does not admit 0.0.0.0/0 except the private, loopback, link-local and multicast ranges"
      done
      for t in db cache vector sandbox plugins proxy; do
        read_file "$d" "$H/dify-zdapi--egress--networkpolicy.yaml"
        want "$text" "\"app\": \"dify-zd$t\"" "the API server's egress policy does not admit dify-zd$t"
        read_file "$d" "$H/dify-zd$t--callers--networkpolicy.yaml"
        want "$text" '"app": "dify-zdapi"' "dify-zd$t's caller allowlist does not admit the API server"
      done
      # The object store carries no policy, and two components connect to it.
      [ -z "$(find "$d/$H" -name 'files--*--networkpolicy.yaml')" ] || problem "wrote a network policy for the object store"
      [ "$(grep -lF '"app": "files"' "$d/$H"/*--networkpolicy.yaml | sed 's|.*/||' | LC_ALL=C sort | tr '\n' ' ')" = 'dify-zdapi--egress--networkpolicy.yaml dify-zdworker--egress--networkpolicy.yaml ' ] \
        || problem "the object store is not admitted by the egress policies of the API server and the worker alone"
      for t in api worker; do
        read_file "$d" "$H/dify-zd$t--egress--networkpolicy.yaml"
        want "$text" $'              "app": "files"\n      ports:\n        - port: 8333\n' "dify-zd$t's egress policy does not admit the object store on 8333"
      done
      # Every other connection is admitted at both ends: each component an egress
      # policy admits, other than the component itself, admits it in its
      # caller allowlist, and each component a caller allowlist admits, other
      # than itself, admits it in its egress policy.
      local ef cf self peer
      for ef in "$d/$H"/*--egress--networkpolicy.yaml; do
        self="$(basename "$ef" --egress--networkpolicy.yaml)"
        for peer in $(sed -n 's/^ *"app": "\(dify-zd[a-z]*\)"$/\1/p' "$ef" | sort -u); do
          [ "$peer" = "$self" ] && continue
          grep -qF "\"app\": \"$self\"" "$d/$H/$peer--callers--networkpolicy.yaml" 2>/dev/null \
            || problem "$self's egress policy admits $peer, whose caller allowlist does not admit $self"
        done
      done
      for cf in "$d/$H"/*--callers--networkpolicy.yaml; do
        self="$(basename "$cf" --callers--networkpolicy.yaml)"
        for peer in $(sed -n 's/^ *"app": "\(dify-zd[a-z]*\)"$/\1/p' "$cf" | sort -u); do
          [ "$peer" = "$self" ] && continue
          grep -qF "\"app\": \"$self\"" "$d/$H/$peer--egress--networkpolicy.yaml" 2>/dev/null \
            || problem "$self's caller allowlist admits $peer, whose egress policy does not admit $self"
        done
      done
      read_file "$d" "$H/dify-zdproxy--egress--networkpolicy.yaml"
      [ "$(sed -n '/^  egress:/,$p' <<< "$text")" = "$(cat <<EOF
  egress:
    - to:
        -
          namespaceSelector:
            matchLabels:
              "kubernetes.io/metadata.name": "dify"
          podSelector:
            matchLabels:
              "app": "dify-zdproxy"
      ports:
        - port: 3128
          protocol: "TCP"
    - to:
        -
          namespaceSelector:
            matchLabels:
              "kubernetes.io/metadata.name": "kube-system"
          podSelector:
            matchLabels:
              "k8s-app": "kube-dns"
      ports:
        - port: 53
          protocol: "UDP"
        - port: 53
          protocol: "TCP"
    - to:
        -
$IP_BLOCK
EOF
)" ] || problem "the proxy's egress policy admits more than its own pods, the cluster's DNS and the internet range"
      read_file "$d" "$H/dify-zdapi--callers--networkpolicy.yaml"
      want "$text" $'          namespaceSelector:\n            matchLabels:\n              "kubernetes.io/metadata.name": "gateway-system"\n      ports:\n        - port: 5001' "the API server's caller allowlist does not admit the namespace gateway-system on 5001"
      read_file "$d" "$H/dify-zdconsole--callers--networkpolicy.yaml"
      want "$text" $'          namespaceSelector:\n            matchLabels:\n              "kubernetes.io/metadata.name": "gateway-system"\n      ports:\n        - port: 3000' "the console's caller allowlist does not admit the namespace gateway-system on 3000"
      ;;
    release-one-hostname)
      n="$(find "$d" -type f | wc -l | tr -d ' ')"
      [ "$n" = 30 ] || problem "wrote $n files instead of 30"
      [ "$(count "$d" 'kind: HTTPRoute')" = 1 ] || problem "wrote $(count "$d" 'kind: HTTPRoute') HTTP routes instead of 1"
      proxy_table "$d"
      proxy_route "$d" dify.example.com
      api_addresses "$d" https://dify.example.com https://dify.example.com
      ;;
    release-one-hostname-ingress)
      n="$(find "$d" -type f | wc -l | tr -d ' ')"
      [ "$n" = 30 ] || problem "wrote $n files instead of 30"
      [ "$(count "$d" 'kind: Ingress')" = 1 ] || problem "wrote $(count "$d" 'kind: Ingress') Ingresses instead of 1"
      proxy_table "$d"
      proxy_ingress "$d" dify.example.com
      api_addresses "$d" https://dify.example.com https://dify.example.com
      ;;
    release-gateway-api)
      n="$(find "$d" -type f | wc -l | tr -d ' ')"
      [ "$n" = 31 ] || problem "wrote $n files instead of 31"
      [ "$(count "$d" 'kind: HTTPRoute')" = 2 ] || problem "wrote $(count "$d" 'kind: HTTPRoute') HTTP routes instead of 2"
      proxy_table "$d"
      proxy_route "$d" api.dify.example.com
      read_file "$d" "$H/dify-zdconsole--route--dify.console-httproute-dify-dify-zdconsole-route.yaml"
      want "$text" $'  parentRefs:\n    - name: dify-gateway\n      namespace: gateway-system\n  hostnames:\n    - dify.example.com' "the console's route does not attach to dify-gateway for dify.example.com"
      want "$text" $'            type: PathPrefix\n            value: /\n      backendRefs:\n        - name: dify-zdconsole-default\n          port: 3000' "the console's route does not send / to dify-zdconsole-default:3000"
      api_addresses "$d" https://dify.example.com https://api.dify.example.com
      ;;
    release-ingress)
      n="$(find "$d" -type f | wc -l | tr -d ' ')"
      [ "$n" = 31 ] || problem "wrote $n files instead of 31"
      [ "$(count "$d" 'kind: Ingress')" = 2 ] || problem "wrote $(count "$d" 'kind: Ingress') Ingresses instead of 2"
      proxy_table "$d"
      proxy_ingress "$d" api.dify.example.com
      read_file "$d" "$H/dify-zdconsole--ingress--dify.console-ingress-dify-dify-zdconsole-ingress.yaml"
      want "$text" $'    - host: dify.example.com\n      http:\n        paths:\n          - path: /\n            pathType: Prefix\n            backend:\n              service:\n                name: dify-zdconsole-default\n                port:\n                  name: http' "the console's Ingress does not send dify.example.com/ to dify-zdconsole-default"
      api_addresses "$d" https://dify.example.com https://api.dify.example.com
      ;;
    release-plugin-replicas)
      n="$(find "$d" -type f | wc -l | tr -d ' ')"
      [ "$n" = 26 ] || problem "wrote $n files instead of 26"
      read_file "$d" "$H/dify-zdplugins-statefulset.yaml"
      want "$text" $'  replicas: 2\n' "the plugin runtime does not run two replicas"
      want "$text" $'- name: PLUGIN_STORAGE_TYPE\n              value: aws_s3' "the plugin runtime does not keep its plugins in an S3-API object store"
      want "$text" $'- name: PLUGIN_STORAGE_OSS_BUCKET\n              value: dify-files' "the plugin runtime does not name the bucket dify-files"
      want "$text" $'- name: S3_ENDPOINT\n              value: http://files-default:8333' "the plugin runtime does not reach the store at http://files-default:8333"
      want "$text" $'- name: S3_USE_PATH_STYLE\n              value: "true"' "the plugin runtime does not address the bucket by path"
      want "$text" $'- name: AWS_ACCESS_KEY\n              valueFrom:\n                secretKeyRef:\n                  name: dify-store-key-id\n                  key: value' "the plugin runtime does not read AWS_ACCESS_KEY from dify-store-key-id under value"
      want "$text" $'- name: AWS_SECRET_KEY\n              valueFrom:\n                secretKeyRef:\n                  name: dify-store-secret-key\n                  key: value' "the plugin runtime does not read AWS_SECRET_KEY from dify-store-secret-key under value"
      want "$text" $'- name: PLUGIN_WORKING_PATH\n              value: /app/storage/cwd' "the plugin runtime does not keep its working path under /app/storage"
      want "$text" $'          volumeMounts:\n            - name: storage\n              mountPath: /app/storage' "the plugin runtime does not mount its own volume at /app/storage"
      want "$text" $'  volumeClaimTemplates:\n    - apiVersion: v1\n      kind: PersistentVolumeClaim\n      metadata:\n        name: storage' "the plugin runtime keeps no volume of its own for each pod"
      ;;
    release-external-postgres)
      [ ! -e "$d/$H/dify-zddb-statefulset.yaml" ] || problem "runs a database"
      read_file "$d" "$H/dify-zddb-service.yaml"
      want "$text" $'  type: ExternalName\n  externalName: postgres.example.com' "writes no ExternalName Service for postgres.example.com"
      read_file "$d" "$H/dify-zdapi-statefulset.yaml"
      want "$text" $'- name: DB_PASSWORD\n              valueFrom:\n                secretKeyRef:\n                  name: dify-credentials\n                  key: db-password' "the API server does not read DB_PASSWORD from dify-credentials under db-password"
      want "$text" $'- name: DB_HOST\n              value: postgres.example.com' "the API server does not reach the database at postgres.example.com"
      want "$text" $'- name: DB_USERNAME\n              value: dify\n            - name: DB_DATABASE\n              value: dify' "the API server does not connect as dify to the database dify"
      read_file "$d" "$H/dify-zdplugins-statefulset.yaml"
      want "$text" $'- name: DB_DATABASE\n              value: dify_plugin' "the plugin runtime does not keep its catalogue in the database dify_plugin"
      ;;
    release-external-redis)
      [ ! -e "$d/$H/dify-zdcache-statefulset.yaml" ] || problem "runs a cache"
      read_file "$d" "$H/dify-zdcache-service.yaml"
      want "$text" $'  type: ExternalName\n  externalName: redis.example.com' "writes no ExternalName Service for redis.example.com"
      local pw=$'- name: REDIS_PASSWORD\n              valueFrom:\n                secretKeyRef:\n                  name: dify-cache\n                  key: value'
      # shellcheck disable=SC2016
      local broker='- name: CELERY_BROKER_URL
              value: redis://:$(REDIS_PASSWORD)@redis.example.com:6379/1'
      local f
      for f in dify-zdapi-statefulset dify-zdworker-deployment dify-zdscheduler-deployment; do
        read_file "$d" "$H/$f.yaml"
        want "$text" "$pw" "$f does not read REDIS_PASSWORD from dify-cache under value"
        want "$text" "$broker" "$f does not reach the broker at redis.example.com with REDIS_PASSWORD"
        # The variable is defined before the address that names it.
        case "$text" in
          *"$broker"*) [[ "${text%%"$broker"*}" == *"name: REDIS_PASSWORD"* ]] || problem "$f names REDIS_PASSWORD in the broker address before it defines it" ;;
        esac
      done
      read_file "$d" "$H/dify-zdplugins-statefulset.yaml"
      want "$text" "$pw" "the plugin runtime does not read REDIS_PASSWORD from dify-cache under value"
      ;;
  esac
}

row() { printf '%-36s %-5s %-9s %s\n' "$@"; }

rc=0
FAILED=""
row RELEASE EXIT EXPECTED VERDICT
printf '%.0s-' {1..100}; printf '\n'

TREES=()
for rel in $RELEASES; do
  expected="$(expectation "$rel")"
  ec="$(build "$rel")"
  if [ "$expected" = "complete" ]; then
    PROBLEM=""
    if [ "$ec" -ne 0 ]; then
      verdict="MISMATCH: exited $ec"
    elif [ ! -d "$WORK/$rel.dist" ]; then
      verdict="MISMATCH: completed, but wrote no dist/"
    else
      TREES+=(--tree "$rel=$WORK/$rel.dist")
      inspect "$rel" "$WORK/$rel.dist"
      if [ -n "$PROBLEM" ]; then verdict="MISMATCH: $PROBLEM"; else verdict="OK: completed, as the guide shows"; fi
    fi
  else
    verdict="OK: halted with the expected refusal"
    if [ "$ec" -eq 0 ]; then
      verdict="MISMATCH: completed"
    elif [ -d "$WORK/$rel.dist" ]; then
      verdict="MISMATCH: halted, but wrote dist/"
    else
      while IFS= read -r parts; do
        if ! carries "$(cat "$WORK/$rel.log")" "$parts"; then
          verdict="MISMATCH: exited $ec without a line carrying, in order: \"${parts//$'\t'/\" … \"}\""
          break
        fi
      done < <(refusal "$rel")
    fi
  fi
  case "$verdict" in OK*) ;; *) rc=1; FAILED="$FAILED $rel" ;; esac
  row "$rel.yaml" "$ec" "$expected" "$verdict"
  COMMANDS+=(--literal "command-build-$rel=aggrega build --release $rel.yaml --auto-pull")
done

# The guide: the tested versions in one sentence, and every quoted block.
guide_verdict="OK: names the tested versions and quotes what it marks"
if ! "$DOCS/scripts/check-quoted-blocks.sh" --page "$GUIDE" --root "$HERE" \
     ${TREES[@]+"${TREES[@]}"} --tree "output=$WORK/output" "${COMMANDS[@]}" > "$WORK/guide.log" 2>&1; then
  case "$guide_verdict" in OK*) guide_verdict="MISMATCH: a quoted block differs from what it quotes" ;; esac
fi
# The password goes into an address unescaped: the guide says so and names the
# command that generates one that survives it.
for want_text in "the password goes into an address unescaped" "Generate it with \`openssl rand -hex\`"; do
  case "$guide_text" in
    *"$want_text"*) ;;
    *) case "$guide_verdict" in OK*) guide_verdict="MISMATCH: the guide does not say: $want_text" ;; esac ;;
  esac
done
case "$guide_verdict" in OK*) ;; *) rc=1 ;; esac
row "authoring/kubernetes/dify.md" "-" "quotes" "$guide_verdict"

printf '\n'
if [ "$rc" -ne 0 ]; then
  n=0
  for rel in $FAILED; do
    n=$((n + 1))
    printf '=== output of %s.yaml\n' "$rel"
    cat "$WORK/$rel.log"
    printf '\n'
  done
  case "$guide_verdict" in OK*) ;; *) n=$((n + 1)); printf '=== the guide\n'; cat "$WORK/guide.log"; printf '\n' ;; esac
  printf 'check: %d check(s) did not end as expected.\n' "$n"
else
  printf 'check: every build ended as expected, and the guide quotes what it marks.\n'
fi
exit "$rc"
