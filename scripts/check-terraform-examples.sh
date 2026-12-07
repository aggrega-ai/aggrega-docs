#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Cognitio s.r.l.
#
# check-terraform-examples.sh — hold the Terraform every worked example renders
# to the engine that will run it.
#
# Each Release file of each example is built, in a copy of its example, through
# the real binary with --auto-pull (the examples commit few lockfiles, so the
# build fills one from the hub, which needs the network). A build that emits
# terraform/aggrega.modules.tf under a boundary of dist/ is a Terraform build,
# and its boundaries are handed to the hub's `vendor-validate.sh --boundary`,
# which runs the pinned OpenTofu over each one offline, with the cache it primes.
# Examples are selected by that emitted file, never by a list kept here: an
# example added with a Terraform Release is checked from then on, and a Release
# that renders no Terraform is built and left out. A Release that fails to build
# (a loud guardrail demonstration fails on purpose) renders nothing to check and
# is left out the same way.
#
# The binary is the one build-release.sh resolves (`build-release.sh
# --print-binary`): AGGREGA_BIN where it is set, else its prebuilt and
# build-from-source order. Builds go through build-release.sh, which picks each
# Release's catalog source as the example's own wrapper does.
#
# Usage:
#   check-terraform-examples.sh [--examples DIR] [EXAMPLE...]
#
#   --examples DIR  the examples folder (default: language-reference/examples
#                   beside this script's repository root)
#   EXAMPLE         check only the named example directories
#
# Environment:
#   VENDOR_VALIDATE  the hub's vendor-validate.sh (default:
#                    ../aggrega-hub/scripts/vendor-validate.sh beside this
#                    repository). Its cache must be primed: run its --prime.
#   AGGREGA_BIN      the aggrega binary that builds the Releases.
#
# Exit status: 0 when every Terraform boundary validated; 1 when tofu named a
# finding, each printed with the example and Release whose build rendered it;
# 2 on a usage error, a missing hub script or examples folder, or when no
# Release rendered any Terraform, since a run that checked nothing proves
# nothing; 3 when the validator gives no verdict (its message says what to
# supply).
set -uo pipefail
export LC_ALL=C

ME="check-terraform-examples"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
EX="$ROOT/language-reference/examples"
VV="${VENDOR_VALIDATE:-$ROOT/../aggrega-hub/scripts/vendor-validate.sh}"
declare -a ONLY=()
while [ "$#" -gt 0 ]; do
  case "$1" in
    --examples) [ "$#" -ge 2 ] || { echo "$ME: --examples needs a directory" >&2; exit 2; }; EX="$2"; shift 2 ;;
    -h | --help) sed -n '2,/^set -uo/p' "$0" | sed '$d' | sed 's/^# \{0,1\}//'; exit 0 ;;
    -*) echo "$ME: unknown flag: $1" >&2; exit 2 ;;
    *) ONLY+=("$1"); shift ;;
  esac
done
[ -d "$EX" ] || { echo "$ME: examples folder $EX not found" >&2; exit 2; }
[ -f "$VV" ] || { echo "$ME: $VV not found: set VENDOR_VALIDATE to the hub's vendor-validate.sh" >&2; exit 2; }
VV="$(cd "$(dirname "$VV")" && pwd)/$(basename "$VV")"
TREE="$(cd "$(dirname "$VV")/.." && pwd)"

TMP="$(mktemp -d)" || exit 2
trap 'rm -rf "$TMP"' EXIT
BUILD="$ROOT/scripts/build-release.sh"
if [ -z "${AGGREGA_BIN:-}" ]; then
  mkdir -p "$TMP/bin"
  AGGREGA_BIN="$("$BUILD" --print-binary --build-into "$TMP/bin")" || { echo "$ME: no aggrega binary resolved" >&2; exit 2; }
fi
export AGGREGA_BIN

declare -a BOUNDARIES=()
declare -a EXAMPLES=()
if [ "${#ONLY[@]}" -gt 0 ]; then
  EXAMPLES=("${ONLY[@]}")
else
  for d in "$EX"/*/; do EXAMPLES+=("$(basename "$d")"); done
fi
built=0
for ex in "${EXAMPLES[@]}"; do
  [ -d "$EX/$ex" ] || { echo "$ME: no example $ex under $EX" >&2; exit 2; }
  while IFS= read -r rel; do
    [ -n "$rel" ] || continue
    work="$TMP/builds/$ex/${rel%.yaml}"
    mkdir -p "$work" && cp -R "$EX/$ex/." "$work/" || { echo "$ME: cannot copy $ex" >&2; exit 2; }
    rm -rf "$work/dist" "$work/.aggrega"
    built=$((built + 1))
    "$BUILD" --example "$work" "$rel" -- --auto-pull --quiet >"$TMP/build.log" 2>&1 || true
    for b in "$work"/dist/*/; do
      [ -f "${b}terraform/aggrega.modules.tf" ] || continue
      BOUNDARIES+=("${b%/}")
    done
  done < <("$BUILD" --list-releases "$EX/$ex")
done

if [ "${#BOUNDARIES[@]}" -eq 0 ]; then
  echo "$ME: none of the $built Releases built rendered terraform/aggrega.modules.tf, so nothing was checked" >&2
  exit 2
fi
echo "$ME: ${#BOUNDARIES[@]} Terraform boundaries from $built Releases"
"$VV" --boundary "$TREE" "${BOUNDARIES[@]}" 2>&1 | sed "s#$TMP/builds/##g"
exit "${PIPESTATUS[0]}"
