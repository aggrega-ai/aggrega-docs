#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Cognitio s.r.l.
#
# check-example-quotes.sh — build every Release of an example workspace and hold
# the README's marked quote blocks to the files those builds wrote.
#
# Each Release the workspace holds (build-release.sh --list-releases) is built
# with `build-release.sh --example COPY <release> -- --auto-pull --no-color EXTRA`,
# where COPY is a fresh copy of DIR under this script's own work directory.
# That work directory is made under $TMPDIR (or /tmp), and the copy is outside every
# workspace only while that directory is: workspace discovery belongs to the
# binary, and this script does not repeat it. Where no configuration lies above
# the copy, every build writes COPY/dist. A build that exits 0 has that dist kept as a
# tree named after the Release file; a build that exits non-zero prints
# "<release file>: did not complete (exit N)" and leaves no tree (that outcome
# belongs to the build gate, not to this script). A build that exits 0 and
# leaves no COPY/dist stops the script with exit 2, naming the Release file: a
# check that compared nothing must not pass. Then check-quoted-blocks.sh
# compares DIR/README.md with the trees, with --unmarked, so that a block
# reproducing built output is marked and compared.
#
# The copy holds what a checkout of the example holds: the tracked files and the
# untracked files git does not ignore (`git ls-files -co --exclude-standard`),
# with their modes, and no ignored file. A lock, a cache or a dist/ that git
# ignores never reaches the copy, because the build gate builds a fresh checkout;
# a reader's uncommitted edit to a README or a Release does reach it. DIR must lie
# inside a git work tree.
#
# The reader's tree is never written: DIR, its dist/ and its locks are only
# read, and a lock a build writes lands in the copy. The catalog is the one the
# environment gives (AGGREGA_CATALOG_DIRS); the script sets none. The script
# deletes nothing outside its own work directory.
#
# Usage:
#   check-example-quotes.sh --example DIR [-- EXTRA aggrega build args]
#
# Exit status: the checker's (0 the README quotes what it marks, 1 a difference);
# 2 a usage error, a missing helper, a Release list that could not be read, a
# copy that could not be made, or a build that exited 0 without writing a dist/
# in its copy.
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
      printf '  Builds each Release of a copy of DIR and compares the README'"'"'s marked quote\n'
      printf '  blocks with the built files; DIR is never written. Exit: the checker'"'"'s, or 2.\n'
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
git -C "$EXAMPLE" rev-parse --is-inside-work-tree >/dev/null 2>&1 \
  || die "$EXAMPLE is not inside a git work tree; the check reads the example as a checkout of it holds it, which needs git to say which files those are"

WORK="$(mktemp -d)" || die "no work directory"
mkdir -p "$WORK/trees" "$WORK/copies"
BUILD_PID=""
CLEANED=0

# cleanup: stop a running build and remove the work directory, which holds the
# copies and the kept trees.
# shellcheck disable=SC2329  # called through the traps below
cleanup() {
  [ "$CLEANED" -eq 0 ] || return 0
  CLEANED=1
  if [ -n "$BUILD_PID" ]; then kill -- "-$BUILD_PID" 2>/dev/null; wait "$BUILD_PID" 2>/dev/null; fi
  rm -rf "$WORK"
}
trap cleanup EXIT
trap 'cleanup; exit 130' INT
trap 'cleanup; exit 143' TERM

releases="$("$BUILD" --list-releases "$EXAMPLE")" || die "could not list the Releases of $EXAMPLE"
[ -n "$releases" ] || die "$EXAMPLE holds no Release"

tree_args=()
n=0
while IFS= read -r rel; do
  [ -n "$rel" ] || continue
  n=$((n + 1))
  copy="$WORK/copies/$n/$(basename "$EXAMPLE")"
  mkdir -p "$WORK/copies/$n" || die "could not make a work directory for $rel"
  mkdir -p "$copy" || die "could not make the copy directory for $rel"
  # Files only (-z: paths may hold spaces); a tracked file deleted in the work tree
  # is absent from a checkout of the working state, so tar skips it.
  (cd "$EXAMPLE" && git ls-files -z -co --exclude-standard --deduplicate \
     | tar --null --ignore-failed-read -T - -cf -) 2>/dev/null \
    | tar -xf - -C "$copy" || die "could not copy $EXAMPLE for $rel"
  # A tracked dist/ file is built output; the build writes a fresh one.
  rm -rf "$copy/dist"
  # Its own session, so that stopping this script stops the whole build.
  setsid "$BUILD" --example "$copy" "$rel" -- --auto-pull --no-color ${EXTRA[@]+"${EXTRA[@]}"} &
  BUILD_PID=$!
  wait "$BUILD_PID"; rc=$?
  BUILD_PID=""
  if [ "$rc" -eq 0 ] && [ ! -d "$copy/dist" ]; then
    die "$rel: the build exited 0 and wrote no dist/ in its copy of the example ($copy), so there is no output to compare. Check that the Release builds, and that the example's outputs land under its own dist/."
  fi
  if [ "$rc" -eq 0 ]; then
    mkdir -p "$WORK/trees/$rel"
    mv "$copy/dist" "$WORK/trees/$rel/dist" || die "could not keep the build of $rel"
    tree_args+=(--tree "$rel=$WORK/trees/$rel/dist")
  else
    printf '%s: did not complete (exit %d)\n' "$rel" "$rc"
  fi
done <<< "$releases"

"$CHECK" --page "$EXAMPLE/README.md" --root "$EXAMPLE" ${tree_args[@]+"${tree_args[@]}"} --unmarked
rc=$?
exit "$rc"
