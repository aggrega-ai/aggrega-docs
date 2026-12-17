#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Cognitio s.r.l.
#
# Builds every Release of this example and checks each outcome against the one
# the guide authoring/kubernetes/aegra.md of this repository describes, then
# holds the guide's quoted blocks to what the builds wrote and printed.
#
#   - Every Release that completes runs the image the Release names with
#     `aegra serve`, on port 2026 behind the Service agent-default, ready on
#     /ready and live on /live; hands Aegra the database's host, port, user
#     and database as POSTGRES_HOST, POSTGRES_PORT, POSTGRES_USER and
#     POSTGRES_DB, and its password from the Secret aegra-credentials under
#     db-password; hands it the cache as REDIS_URL with REDIS_BROKER_ENABLED
#     true; and writes no Ingress.
#   - release.yaml writes one Aegra replica, which applies its own migrations
#     as it starts, beside the PostgreSQL server, which starts with the same
#     password, and the Redis server.
#   - release-replicas.yaml writes two replicas, each running
#     `aegra db upgrade` in an init container before its server, which starts
#     with RUN_MIGRATIONS_ON_STARTUP false.
#   - release-external-postgres.yaml runs no database: it writes an
#     ExternalName Service for the existing server, and Aegra reaches the
#     server at its address.
#   - The Releases that halt exit non-zero and write no dist/, with the
#     refusal written below for it, which names the one fault the Release
#     carries (release-ingress.yaml: an Ingress attached to Aegra while nothing
#     affirms that Aegra authenticates the requests it takes;
#     release-cache-credential.yaml: a password on the connection to the
#     cache). Each refusal is written as the parts each of its lines carries,
#     in order.
#   - The guide names the tested Aegra version in one sentence,
#     graph/pyproject.toml pins aegra-cli and aegra-api to that version, and
#     every link of the guide into Aegra's repository names its tag.
#   - Every block the guide marks with a quotes marker matches what it names
#     (scripts/check-quoted-blocks.sh): a file of this folder; a file a build
#     wrote, under the name of its Release file without .yaml; what a build
#     printed, as output:<Release file without .yaml>.txt, with this folder
#     written <workspace>; or a command, by the name the commands below give
#     it, each Release's build command among them.
#
# Every build runs through ./build-release.sh, with the aggrega binary that
# helper resolves -- AGGREGA_BIN, when it is set. Each build passes
# --auto-pull, because lockfiles are not shipped, and --no-color, so the
# output is read as plain text.
#
# Usage: ./check.sh [-- EXTRA aggrega build args]
#   Everything after -- is passed to every build, after the arguments above.
#
# Prints one line per build, one for the version graph/pyproject.toml pins and
# one for the guide, and exits 1 if any outcome differs from its expectation,
# printing the output of each build that differed. Exits 2 before building
# anything if a dist/ directory is already here: each build writes dist/, and
# the script moves each tree away to read it, so it starts from none and
# leaves none.
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOCS="$(cd "$HERE/../../.." && pwd)"
GUIDE="$DOCS/authoring/kubernetes/aegra.md"
PYPROJECT="$HERE/graph/pyproject.toml"

# The Aegra version the guide says it is tested against, read from its one
# sentence naming it: the version graph/pyproject.toml must pin.
SENTENCE_RE='tested against Aegra ([^ ,]+),'
AEGRA_VERSION=""
if [ -f "$GUIDE" ]; then
  guide_text="$(tr '\n' ' ' < "$GUIDE" | tr -s ' ')"
  if [[ "$guide_text" =~ $SENTENCE_RE ]]; then
    AEGRA_VERSION="${BASH_REMATCH[1]}"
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
      printf '  authoring/kubernetes/aegra.md: what each Release that completes writes,\n'
      printf '  and the refusal the one that halts prints. Then checks that\n'
      printf '  graph/pyproject.toml pins the Aegra version the guide names, and the\n'
      printf '  blocks the guide quotes. Exits 1 on any mismatch. The binary is the\n'
      printf '  one ./build-release.sh resolves (AGGREGA_BIN when set).\n'
      exit 0 ;;
    *) die "unknown argument: $1 (pass aggrega build arguments after --)" ;;
  esac
done

# The commands the guide gives that no build here runs: drafting the example,
# building the image and running it on a cluster. Each block of the guide
# marked with one of these names holds exactly its text. They are written here
# as well as in the guide, on purpose, so a change to a command the guide gives
# is a change made beside the builds that check the rest of the page.
COMMANDS=()
guide_command() { COMMANDS+=(--literal "$1=$2"); }
guide_command command-draft 'aggrega draft --example aegra-on-kubernetes'
guide_command command-enter 'cd aegra-on-kubernetes'
guide_command command-image 'docker build -t ghcr.io/example/agent:1.0.0 graph
docker push ghcr.io/example/agent:1.0.0'
# Text the guide shows, so what the shell would expand in it is written
# unexpanded.
# shellcheck disable=SC2016
guide_command command-secret 'kubectl create namespace aegra
kubectl create secret generic aegra-credentials -n aegra \
  --from-literal=db-password="$(openssl rand -hex 32)"'
guide_command command-apply 'kubectl apply -n aegra -f dist/boundaries/platform/helm/
kubectl get deploy,sts -n aegra -o name | xargs -n1 kubectl rollout status -n aegra --timeout=15m'
guide_command command-forward 'kubectl port-forward -n aegra svc/agent-default 2026:2026'
guide_command command-info 'curl -sS http://127.0.0.1:2026/info'
guide_command command-run 'curl -sS -X POST http://127.0.0.1:2026/runs/wait -H '"'"'Content-Type: application/json'"'"' \
  -d '"'"'{"assistant_id": "agent", "input": {"messages": [{"role": "user", "content": "How many words are in this message?"}]}}'"'"''
guide_command command-remove 'kubectl delete namespace aegra'

RELEASES="release release-replicas release-external-postgres release-ingress release-cache-credential"

# What each Release does: complete, or halt with this refusal.
expectation() {
  case "$1" in
    release-ingress|release-cache-credential) printf 'halt' ;;
    *) printf 'complete' ;;
  esac
}

# refusal <release>: the refusal a Release that halts prints. Each line holds
# the parts one line of the output carries, in order, separated by a tab.
refusal() {
  case "$1" in
    release-ingress)
      printf '%s\n' '[DEVELOPER_ERROR E0033]'
      printf '%s\t%s\t%s\n' '"agent" publishes its routes through its core/public-ingress attachment ingress' \
        "Aegra's routes answer any caller unless its aegra.json names an authentication handler" \
        'set infra.routes_authenticated to true on it in the Release, once Aegra authenticates every request its routes take, or remove the attachment' ;;
    release-cache-credential)
      printf '%s\t%s\n' '[OPS_ERROR E0315]' '.spec.boundaries.platform.components.agent.uses.cache.cache'
      printf '%s\t%s\t%s\n' 'a connection carries an attachment under a name its socket declares no slot for' \
        '"credential", on the connection "cache"' 'The socket declares no slots' ;;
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

ls "$HERE"/release*.lock > /dev/null 2>&1 && die "$HERE holds a release*.lock; remove it first: a refusal writes one while it halts"
[ -e "$HERE/dist" ] && die "$HERE/dist exists; remove it first — the builds write dist/ and this script reads each tree it gets"
[ -f "$GUIDE" ] || die "no guide at $GUIDE"
[ -f "$PYPROJECT" ] || die "no project file at $PYPROJECT"
[ -n "$AEGRA_VERSION" ] || die "no sentence of $GUIDE reads \"tested against Aegra <version>,\""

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

# read_file <dir> <file>: records a problem when dir/file is missing, and sets
# text to the file's content, or to nothing when it is missing.
read_file() {
  text=""
  if [ -f "$1/$2" ]; then text="$(cat "$1/$2")"; else problem "wrote no $2"; fi
}

# count <dir> <text>: the number of files under dir holding text.
count() { grep -rlF -- "$2" "$1" | wc -l | tr -d ' '; }

# section <deployment> <key>: the list a key of the pod's spec holds, from the
# key's own line to the next key of the pod's spec. The server's container is
# under containers and the container that runs before it under
# initContainers.
section() {
  awk -v key="      $2:" '$0 == key { on = 1; print; next } on && /^      [^ -]/ { on = 0 } on' <<< "$1"
}
main_container() { section "$1" containers; }
init_container() { section "$1" initContainers; }

DB_PASSWORD=$'- name: POSTGRES_PASSWORD\n              valueFrom:\n                secretKeyRef:\n                  name: aegra-credentials\n                  key: db-password'

# common <dir>: what every completed build writes.
common() {
  local d="$1" main
  read_file "$d" "$H/agent-deployment.yaml"
  main="$(main_container "$text")"
  want "$main" $'- name: main\n          image: ghcr.io/example/agent:1.0.0\n          command:\n            - aegra\n            - serve\n          ports:\n            - name: http\n              containerPort: 2026' "the server does not run ghcr.io/example/agent:1.0.0 with aegra serve on port 2026"
  want "$main" $'- name: PORT\n              value: "2026"' "the server is not handed PORT 2026"
  want "$main" "$DB_PASSWORD" "the server does not read POSTGRES_PASSWORD from aegra-credentials under db-password"
  want "$main" $'- name: POSTGRES_PORT\n              value: "5432"\n            - name: POSTGRES_USER\n              value: appuser\n            - name: POSTGRES_DB\n              value: appdb' "the server does not connect to port 5432 as appuser to the database appdb"
  want "$main" $'- name: REDIS_BROKER_ENABLED\n              value: "true"\n            - name: REDIS_URL\n              value: redis://cache-default:6379/0' "the server does not queue its runs on redis://cache-default:6379/0"
  want "$main" $'          livenessProbe:\n            httpGet:\n              path: /live\n              port: http\n          readinessProbe:\n            httpGet:\n              path: /ready\n              port: http' "the server is not live on /live and ready on /ready"
  want "$text" $'      terminationGracePeriodSeconds: 40' "the server's pods are not given 40 seconds to stop"
  read_file "$d" "$H/agent-default-service.yaml"
  want "$text" $'  name: agent-default\n' "the server's Service is not agent-default"
  want "$text" $'  type: ClusterIP\n  selector:\n    app: agent\n  ports:\n    - name: http\n      port: 2026\n      targetPort: http' "the Service agent-default does not serve port 2026, named http, from the server's pods"
  [ "$(count "$d" 'kind: Ingress')" = 0 ] || problem "wrote an Ingress"
  [ "$(grep -rh -A1 'secretKeyRef:' "$d" | sed -n 's/^ *name: //p' | sort -u)" = 'aegra-credentials' ] \
    || problem "a password is read from a Secret other than aegra-credentials"
  [ "$(grep -rh -A2 'secretKeyRef:' "$d" | sed -n 's/^ *key: //p' | sort -u)" = 'db-password' ] \
    || problem "a password is read under a data key other than db-password"
}

# inspect <release> <dir>: checks the tree a completed build wrote.
inspect() {
  local d="$2" text n main init
  common "$d"
  case "$1" in
    release)
      n="$(find "$d" -type f | wc -l | tr -d ' ')"
      [ "$n" = 7 ] || problem "wrote $n files instead of 7"
      read_file "$d" "$H/agent-deployment.yaml"
      want "$text" $'spec:\n  replicas: 1\n' "the server does not run one replica"
      refuse "$text" 'initContainers:' "the server's pods run a container before the server"
      refuse "$text" 'RUN_MIGRATIONS_ON_STARTUP' "the server is told how to treat its migrations"
      want "$text" $'- name: POSTGRES_HOST\n              value: db-default' "the server does not reach the database at db-default"
      read_file "$d" "$H/db-statefulset.yaml"
      want "$text" "$DB_PASSWORD" "the database does not start with the password from aegra-credentials under db-password"
      read_file "$d" "$H/cache-deployment.yaml"
      read_file "$d" "$H/cache-default-service.yaml"
      want "$text" $'  name: cache-default\n' "the cache's Service is not cache-default"
      ;;
    release-replicas)
      read_file "$d" "$H/agent-deployment.yaml"
      want "$text" $'spec:\n  replicas: 2\n' "the server does not run two replicas"
      main="$(main_container "$text")"
      want "$main" $'- name: RUN_MIGRATIONS_ON_STARTUP\n              value: "false"' "the server does not start with RUN_MIGRATIONS_ON_STARTUP false"
      init="$(init_container "$text")"
      want "$init" $'      initContainers:\n        - name: migrations\n          image: ghcr.io/example/agent:1.0.0\n          command:\n            - aegra\n            - db\n            - upgrade' "the pods do not run aegra db upgrade from the same image before the server"
      want "$init" "$DB_PASSWORD" "the migrations do not read POSTGRES_PASSWORD from aegra-credentials under db-password"
      want "$init" $'- name: POSTGRES_HOST\n              value: db-default\n            - name: POSTGRES_PORT\n              value: "5432"\n            - name: POSTGRES_USER\n              value: appuser\n            - name: POSTGRES_DB\n              value: appdb' "the migrations do not reach the database the server reaches"
      ;;
    release-external-postgres)
      n="$(find "$d" -type f | wc -l | tr -d ' ')"
      [ "$n" = 5 ] || problem "wrote $n files instead of 5"
      [ ! -e "$d/$H/db-statefulset.yaml" ] || problem "runs a database"
      read_file "$d" "$H/db-service.yaml"
      want "$text" $'  type: ExternalName\n  externalName: postgres.example.com' "writes no ExternalName Service for postgres.example.com"
      read_file "$d" "$H/agent-deployment.yaml"
      want "$(main_container "$text")" $'- name: POSTGRES_HOST\n              value: postgres.example.com' "the server does not reach the database at postgres.example.com"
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

# The image: graph/pyproject.toml pins aegra-cli and aegra-api, each once, to
# the version the guide names.
pin_verdict="OK: pins aegra-cli and aegra-api to the version the guide names"
for package in aegra-cli aegra-api; do
  pins="$(grep -oE "\"$package==[^\"]+\"" "$PYPROJECT" | sed -E "s/^\"$package==(.*)\"$/\1/" || true)"
  if [ "$(printf '%s' "$pins" | grep -c '')" != 1 ]; then
    pin_verdict="MISMATCH: pins $package other than once"
    break
  fi
  if [ "$pins" != "$AEGRA_VERSION" ]; then
    pin_verdict="MISMATCH: pins $package $pins, and the guide names Aegra $AEGRA_VERSION"
    break
  fi
done
case "$pin_verdict" in OK*) ;; *) rc=1 ;; esac
row "graph/pyproject.toml" "-" "version" "$pin_verdict"

# The guide: every link into Aegra's repository names the tag of the tested
# version, since the text the guide quotes from there was read at that tag;
# and every quoted block.
guide_verdict="OK: names the tested version and quotes what it marks"
tags="$(grep -oE 'github\.com/aegra/aegra/(blob|tree)/[^/)]+' "$GUIDE" | sed -E 's#^.*/(blob|tree)/##' | sort -u)"
if [ "$tags" != "v$AEGRA_VERSION" ]; then
  guide_verdict="MISMATCH: links into Aegra's repository at $(printf '%s' "$tags" | paste -sd ' ' -) rather than at v$AEGRA_VERSION alone"
  printf 'the guide links into Aegra'"'"'s repository at: %s\n' "$(printf '%s' "$tags" | paste -sd ' ' -)" > "$WORK/guide.log"
elif ! "$DOCS/scripts/check-quoted-blocks.sh" --page "$GUIDE" --root "$HERE" \
     ${TREES[@]+"${TREES[@]}"} --tree "output=$WORK/output" "${COMMANDS[@]}" > "$WORK/guide.log" 2>&1; then
  guide_verdict="MISMATCH: a quoted block differs from what it quotes"
fi
case "$guide_verdict" in OK*) ;; *) rc=1 ;; esac
row "authoring/kubernetes/aegra.md" "-" "quotes" "$guide_verdict"

printf '\n'
if [ "$rc" -ne 0 ]; then
  n=0
  for rel in $FAILED; do
    n=$((n + 1))
    printf '=== output of %s.yaml\n' "$rel"
    cat "$WORK/$rel.log"
    printf '\n'
  done
  case "$pin_verdict" in OK*) ;; *) n=$((n + 1)) ;; esac
  case "$guide_verdict" in OK*) ;; *) n=$((n + 1)); printf '=== the guide\n'; cat "$WORK/guide.log"; printf '\n' ;; esac
  printf 'check: %d check(s) did not end as expected.\n' "$n"
else
  printf 'check: every build ended as expected, graph/pyproject.toml pins the tested Aegra, and the guide quotes what it marks.\n'
fi
exit "$rc"
