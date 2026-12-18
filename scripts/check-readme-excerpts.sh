#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Cognitio s.r.l.
#
# check-readme-excerpts.sh — hold the Aggregate and Release excerpts in the
# READMEs to the example files they quote.
#
# A README shows a short excerpt of a documentation example's Aggregate and of
# its Release, each in a fenced block under a line reading exactly
# "<!-- quotes: examples:<example>/<file> -->". This script compares every such
# block with its file through check-quoted-blocks.sh, which owns the comparison
# (the "[… omitted: …]" gap syntax included), and requires each of the two
# files the README marks to be quoted.
#
# It checks this repository's README.md always, and the README.md of the
# compiler repository, aggrega-cli, when that checkout sits beside this one
# (saying so when it does not).
#
# Usage:
#   check-readme-excerpts.sh [--examples DIR] [--cli-readme FILE]
#
#   --examples DIR     the examples tree the markers name (default: this
#                      repository's language-reference/examples)
#   --cli-readme FILE  the compiler README to check (default: ../aggrega-cli/README.md
#                      beside this repository)
#
# Exit status: 0 every excerpt matches its file; 1 a difference, printed on a
# line starting "check-quoted-blocks: <README>:"; 2 a usage error or a missing
# input.
set -uo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOCS="$(cd "$HERE/.." && pwd)"
CHECKER="$HERE/check-quoted-blocks.sh"

die() { printf 'check-readme-excerpts: %s\n' "$*" >&2; exit 2; }

EXAMPLES="$DOCS/language-reference/examples"
CLI_README="$DOCS/../aggrega-cli/README.md"
while [ "$#" -gt 0 ]; do
  case "$1" in
    --examples) [ "$#" -ge 2 ] || die "--examples needs a directory"; EXAMPLES=$2; shift 2 ;;
    --cli-readme) [ "$#" -ge 2 ] || die "--cli-readme needs a file"; CLI_README=$2; shift 2 ;;
    *) die "unknown argument: $1 (usage: [--examples DIR] [--cli-readme FILE])" ;;
  esac
done

[ -f "$CHECKER" ] || die "$CHECKER is missing"
[ -d "$EXAMPLES" ] || die "examples tree $EXAMPLES is missing"

rc=0
check_readme() {
  local readme=$1 status=0
  bash "$CHECKER" --page "$readme" --root "$EXAMPLES" --tree "examples=$EXAMPLES" \
    --require examples:quickstart-web/1/aggregate.yaml \
    --require examples:quickstart-web/1/release.yaml || status=$?
  case "$status" in
    0) ;;
    1) rc=1 ;;
    *) exit 2 ;;
  esac
}

[ -f "$DOCS/README.md" ] || die "$DOCS/README.md is missing"
check_readme "$DOCS/README.md"
if [ -f "$CLI_README" ]; then
  check_readme "$CLI_README"
else
  printf 'check-readme-excerpts: %s is absent; the compiler README was not checked\n' "$CLI_README"
fi
exit "$rc"
