#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Cognitio s.r.l.
#
# Thin wrapper: builds the Release of this example via the shared helper at
# aggrega-docs/scripts/build-release.sh. The helper auto-discovers the catalog
# source (here this workspace's own catalog/ plus the hub registry named in
# .aggrega-config.yaml) and echoes the equivalent direct aggrega build command.
# See that helper for the full discovery rules and binary resolution.
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
exec "$HERE/../../../scripts/build-release.sh" --example "$HERE" "$@"
