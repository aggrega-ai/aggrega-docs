#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Cognitio s.r.l.
#
# Builds this example and checks what the README shows of it.
#
#   - release.yaml completes, and every block the README marks as a quote holds
#     the lines of the file it quotes: of this folder, or of what the build wrote.
#   - With the Aggregate's target changed from tracing.console to tracing.web, in
#     a copy of this folder, the build exits non-zero, writes no dist/, and
#     prints the refusal the README quotes.
#
# Both builds run through the shared build-release.sh, so the aggrega binary is
# the one that helper resolves -- AGGREGA_BIN, when it is set. Each passes
# --auto-pull, because lockfiles are not shipped, and --no-color, so the output
# is read as plain text.
#
# Usage: ./check.sh [-- EXTRA aggrega build args]
#   Everything after -- is passed to both builds, after the arguments above.
#
# Prints one line per check and exits 1 if any differs from its expectation,
# printing the output behind each that differed. Exits 2 before building anything
# if a dist/ directory or a release*.lock is already here.
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOCS="$(cd "$HERE/../../.." && pwd)"

die() { printf 'check: %s\n' "$*" >&2; exit 2; }

declare -a EXTRA=()
while [ "$#" -gt 0 ]; do
  case "$1" in
    --) shift; EXTRA=("$@"); break ;;
    -h|--help)
      printf 'Usage: ./check.sh [-- EXTRA aggrega build args]\n'
      printf '  Builds the Release, and again with a target the Component does not export,\n'
      printf '  and compares the README'"'"'s quoted blocks with what the builds wrote. Exits 1\n'
      printf '  on any mismatch. The binary is the one build-release.sh resolves\n'
      printf '  (AGGREGA_BIN when set).\n'
      exit 0 ;;
    *) die "unknown argument: $1 (pass aggrega build arguments after --)" ;;
  esac
done

ls "$HERE"/release*.lock > /dev/null 2>&1 && die "$HERE holds a release*.lock; remove it first"
[ -e "$HERE/dist" ] && die "$HERE/dist exists; remove it first — this script reads the tree the build writes"

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK" "$HERE/dist"; rm -f "$HERE"/release*.lock' EXIT
mkdir -p "$WORK/output" "$WORK/refused"

# build <workspace> <log>: one build; prints its exit status.
build() {
  local status=0
  "$DOCS/scripts/build-release.sh" --example "$1" release.yaml -- --auto-pull --no-color ${EXTRA[@]+"${EXTRA[@]}"} \
    > "$2" 2>&1 || status=$?
  printf '%s' "$status"
}

row() { printf '%-34s %-5s %s\n' "$@"; }

rc=0
row CHECK EXIT VERDICT
printf '%.0s-' {1..90}; printf '\n'

ec="$(build "$HERE" "$WORK/release.log")"
if [ "$ec" -eq 0 ] && [ -d "$HERE/dist" ]; then
  mv "$HERE/dist" "$WORK/release.dist"
  verdict="OK: completed"
else
  mkdir -p "$WORK/release.dist"
  verdict="MISMATCH: did not complete"; rc=1
fi
row "release.yaml" "$ec" "$verdict"
first="$verdict"

# The refusal, in a copy of this folder.
cp "$HERE"/*.yaml "$HERE/.aggrega-config.yaml" "$WORK/refused/"
sed -i.bak 's/target: tracing\.console$/target: tracing.web/' "$WORK/refused/aggregate.yaml"
rm "$WORK/refused/aggregate.yaml.bak"
ec="$(build "$WORK/refused" "$WORK/refused.log")"
# What the build printed from its first halt on, which is what the README quotes.
awk '/^\[[A-Z_]+ E[0-9]+\]/ { on = 1 } /^build-release:/ { on = 0 } on' "$WORK/refused.log" \
  > "$WORK/output/refusal.txt"
if [ "$ec" -eq 0 ] || [ -d "$WORK/refused/dist" ]; then
  refused="MISMATCH: did not halt"; rc=1
elif [ ! -s "$WORK/output/refusal.txt" ]; then
  refused="MISMATCH: exited $ec with no coded halt"; rc=1
else
  refused="OK: halted"
fi
row "release.yaml, target tracing.web" "$ec" "$refused"

if "$DOCS/scripts/check-quoted-blocks.sh" --page "$HERE/README.md" --root "$HERE" \
     --tree "release=$WORK/release.dist" --tree "output=$WORK/output" > "$WORK/quotes.log" 2>&1; then
  quotes="OK: the README quotes what it marks"
else
  quotes="MISMATCH: a quoted block differs from what it quotes"; rc=1
fi
row "README.md" "-" "$quotes"

printf '\n'
if [ "$rc" -ne 0 ]; then
  case "$first" in OK*) ;; *) printf '=== output of release.yaml\n'; cat "$WORK/release.log" ;; esac
  case "$refused" in OK*) ;; *) printf '=== output with target tracing.web\n'; cat "$WORK/refused.log" ;; esac
  case "$quotes" in OK*) ;; *) printf '=== the README\n'; cat "$WORK/quotes.log" ;; esac
  printf 'check: the example did not end as expected.\n'
else
  printf 'check: the example ended as expected, and the README quotes what it marks.\n'
fi
exit "$rc"
