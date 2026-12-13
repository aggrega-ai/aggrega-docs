#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Cognitio s.r.l.
#
# check-example-quotes.sh — build every Release of an example workspace and hold
# the README's marked quote blocks to the files those builds wrote.
#
# Each Release the workspace holds (build-release.sh --list-releases) is built
# with `build-release.sh --example DIR <release> -- --auto-pull --no-color EXTRA`.
# A build that exits 0 has its DIR/dist kept as a tree named after the Release
# file; a build that does not prints "<release file>: did not complete (exit N)"
# and leaves no tree (that outcome belongs to the build gate, not to this script).
# Then check-quoted-blocks.sh compares DIR/README.md with the trees, with
# --unmarked, so that a block reproducing built output is marked and compared.
#
# The reader's tree is left as found: an existing DIR/dist is moved into the work
# directory before the first build and moved back when the script exits, whether
# it finished, failed or was interrupted. The script deletes nothing outside its
# own work directory. The catalog is the one the environment gives
# (AGGREGA_CATALOG_DIRS); the script sets none.
#
# Usage:
#   check-example-quotes.sh --example DIR [-- EXTRA aggrega build args]
#
# Exit status: the checker's (0 the README quotes what it marks, 1 a difference);
# 2 a usage error, a missing helper, or a Release list that could not be read.
set -uo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BUILD="$HERE/build-release.sh"
CHECK="$HERE/check-quoted-blocks.sh"

die() { printf 'check-example-quotes: %s\n' "$*" >&2; exit 2; }
usage() { printf 'Usage: check-example-quotes.sh --example DIR [-- EXTRA aggrega build args]\n'; }

EXAMPLE=""
EXTRA=()
while [ "$#" -gt 0 ]; do
  case "$1" in
    -h|--help)
      usage
      printf '  Builds each Release of DIR and compares the README'"'"'s marked quote blocks\n'
      printf '  with the built files; DIR/dist is put back as found. Exit: the checker'"'"'s, or 2.\n'
      exit 0 ;;
    --example) [ "$#" -ge 2 ] || die "--example needs a directory"; EXAMPLE=$2; shift 2 ;;
    --) shift; EXTRA=("$@"); break ;;
    *) usage >&2; die "unknown argument: $1" ;;
  esac
done
[ -n "$EXAMPLE" ] || { usage >&2; die "--example is required"; }
[ -d "$EXAMPLE" ] || die "no example directory at $EXAMPLE"
[ -f "$EXAMPLE/README.md" ] || die "no README.md in $EXAMPLE"
[ -x "$BUILD" ] || die "missing helper $BUILD"
[ -x "$CHECK" ] || die "missing helper $CHECK"
EXAMPLE="$(cd "$EXAMPLE" && pwd)"

WORK="$(mktemp -d)" || die "no work directory"
mkdir -p "$WORK/trees" "$WORK/spare"
BUILD_PID=""
RESTORED=0

# restore: stop a running build, move whatever DIR/dist holds into the work
# directory, put the reader's own dist back, and remove the work directory.
# shellcheck disable=SC2329  # called through the traps below
restore() {
  [ "$RESTORED" -eq 0 ] || return 0
  RESTORED=1
  if [ -n "$BUILD_PID" ]; then kill -- "-$BUILD_PID" 2>/dev/null; wait "$BUILD_PID" 2>/dev/null; fi
  if [ -e "$EXAMPLE/dist" ] || [ -L "$EXAMPLE/dist" ]; then mv "$EXAMPLE/dist" "$WORK/spare/leftover"; fi
  if [ -e "$WORK/original-dist" ]; then mv "$WORK/original-dist" "$EXAMPLE/dist"; fi
  rm -rf "$WORK"
}
trap restore EXIT
trap 'restore; exit 130' INT
trap 'restore; exit 143' TERM

releases="$("$BUILD" --list-releases "$EXAMPLE")" || die "could not list the Releases of $EXAMPLE"
[ -n "$releases" ] || die "$EXAMPLE holds no Release"

if [ -e "$EXAMPLE/dist" ] || [ -L "$EXAMPLE/dist" ]; then
  mv "$EXAMPLE/dist" "$WORK/original-dist" || die "could not move $EXAMPLE/dist aside"
fi

tree_args=()
while IFS= read -r rel; do
  [ -n "$rel" ] || continue
  # Its own session, so that stopping this script stops the whole build.
  setsid "$BUILD" --example "$EXAMPLE" "$rel" -- --auto-pull --no-color ${EXTRA[@]+"${EXTRA[@]}"} &
  BUILD_PID=$!
  wait "$BUILD_PID"; rc=$?
  BUILD_PID=""
  if [ "$rc" -eq 0 ] && [ -d "$EXAMPLE/dist" ]; then
    mkdir -p "$WORK/trees/$rel"
    mv "$EXAMPLE/dist" "$WORK/trees/$rel/dist" || die "could not keep the build of $rel"
    tree_args+=(--tree "$rel=$WORK/trees/$rel/dist")
  else
    printf '%s: did not complete (exit %d)\n' "$rel" "$rc"
    if [ -e "$EXAMPLE/dist" ]; then mv "$EXAMPLE/dist" "$WORK/spare/failed-$rel"; fi
  fi
done <<< "$releases"

"$CHECK" --page "$EXAMPLE/README.md" --root "$EXAMPLE" ${tree_args[@]+"${tree_args[@]}"} --unmarked
rc=$?
exit "$rc"
