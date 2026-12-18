#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Cognitio s.r.l.
#
# check-quoted-blocks-cases.sh — hold check-quoted-blocks.sh to the verdicts the
# cases in testdata/quoted-blocks/ expect.
#
# Each case is a directory holding page.md, args (one argument per line, handed to
# the checker as they are), and the files the page quotes. This script runs the
# checker inside each case's directory, so the arguments are relative to it, and
# compares what it prints with testdata/quoted-blocks.expected: "case <name>" for
# each case, in name order, then "exit <status>" and "| <line>" for each line the
# checker printed, standard output and standard error together.
#
# Usage: check-quoted-blocks-cases.sh [--update]
#   --update  write testdata/quoted-blocks.expected from the checker, after a
#             deliberate change to the matching rules and the cases together;
#             then run as usual.
#
# Exit status: 0 the checker answers every case as expected; 1 it does not, with
# the difference; 2 a file is missing.
set -uo pipefail
export LC_ALL=C

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CHECKER="$HERE/check-quoted-blocks.sh"
CASES="$HERE/testdata/quoted-blocks"
EXPECTED="$HERE/testdata/quoted-blocks.expected"

die() { printf 'quoted-blocks cases: %s\n' "$*" >&2; exit 2; }
[ -f "$CHECKER" ] || die "no checker at $CHECKER"
[ -d "$CASES" ] || die "no cases at $CASES"

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
n=0
: > "$WORK/read"
for dir in "$CASES"/*/; do
  [ -f "$dir/args" ] || die "no case in $CASES"
  name="$(basename "$dir")"
  mapfile -t args < "$dir/args"
  out="$(cd "$dir" && "$CHECKER" "${args[@]}" 2>&1)"
  status=$?
  printf 'case %s\nexit %d\n' "$name" "$status" >> "$WORK/read"
  [ -z "$out" ] || printf '%s\n' "$out" | sed 's/^/| /' >> "$WORK/read"
  n=$((n + 1))
done

if [ "${1:-}" = --update ]; then
  cp "$WORK/read" "$EXPECTED"
  printf 'quoted-blocks cases: wrote %s\n' "$EXPECTED"
fi
[ -f "$EXPECTED" ] || die "no expected answers at $EXPECTED"

if ! cmp -s "$EXPECTED" "$WORK/read"; then
  printf 'quoted-blocks cases: check-quoted-blocks.sh answers the cases differently from testdata/quoted-blocks.expected:\n'
  diff -u "$EXPECTED" "$WORK/read" | head -60
  exit 1
fi
printf 'quoted-blocks cases: the checker answers all %d case(s) as expected\n' "$n"
exit 0
