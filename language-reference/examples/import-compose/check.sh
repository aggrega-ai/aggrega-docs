#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Cognitio s.r.l.
#
# Runs this example's import again, as its walkthrough page shows it, compares
# what it writes and prints with draft/, compares the blocks the page quotes
# with this example's files, and builds reviewed/, through the shared
# aggrega-docs/scripts/check-import-example.sh, whose header says what each
# step checks, which binary and catalogs it reads, and what --update does. It
# then compares the blocks the comparison page quotes with this example's files.
#
# Usage: ./check.sh [--update]
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOCS="$HERE/../../.."
rc=0
"$DOCS/scripts/check-import-example.sh" --example "$HERE" \
  --page "$DOCS/authoring/import/compose.md" "$@" -- compose.yaml --target compose || rc=$?

# The comparison page quotes this example's Compose file and the commands it ran; every
# unmarked block that repeats a line of the example's files fails.
"$DOCS/scripts/check-quoted-blocks.sh" --page "$DOCS/authoring/import/compose-compared.md" \
  --root "$HERE" --unmarked \
  --literal "import-helm-command=aggrega import compose.yaml --target helm" \
  --literal "build-command=aggrega build --release release.yaml --auto-pull" \
  --literal "kompose-command=kompose convert -f compose.yaml -o ../out" \
  --literal "bridge-image=docker/compose-bridge-kubernetes@sha256:091eefe4397ab6125a08810e5e00ca22cd1540ba306d3f22a00bb65db202e77b" \
  --require source/compose.yaml --require import-helm-command --require build-command \
  --require kompose-command --require bridge-image || rc=$?
exit "$rc"
