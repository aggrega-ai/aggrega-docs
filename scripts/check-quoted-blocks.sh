#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Cognitio s.r.l.
#
# check-quoted-blocks.sh — compare the fenced blocks a Markdown page marks as
# quotes with the files they quote.
#
# A page marks a quote with a line reading exactly
#
#   <!-- quotes: <target> -->
#
# directly above the opening fence of the block it quotes. The blocks are read
# with lib/fenced-blocks.awk and paired with their markers with
# lib/marked-blocks.awk; this script has no reader of its own.
#
# Target. A target names the file a block quotes:
#
#   - a target given to --literal as TARGET=TEXT names no file: the block must
#     hold exactly TEXT;
#   - NAME:PATH, where --tree NAME=DIR gave NAME, names DIR/PATH; a NAME no
#     --tree gives is refused;
#   - any other PATH names ROOT/PATH where that file exists, and otherwise the
#     file of that path in the one tree that holds it. A PATH held by several
#     trees is refused, naming them: write the marker as NAME:PATH. A PATH held
#     by none is refused.
#
# The match. A block matches its file when its lines appear in the file as
# written and in order, where a line of the form "[… omitted: …]" (indented or
# not) marks a gap: the lines between two gaps form a run, each run consecutive in
# the file, the runs in order. The whole block may sit at one indentation offset,
# as the quote of a document embedded in a deeper file does: every non-empty block
# line, prefixed by the same run of spaces, equals its file line, the offset the
# same for every run of the block. An empty block line matches an empty or
# whitespace-only file line.
#
# --require TARGET fails the page when no marker names TARGET.
#
# --unmarked also fails each unmarked fenced block that holds three consecutive
# non-empty lines which appear consecutively, at one offset, in any file of any
# tree: a block that reproduces built output is to be marked, so that it is
# compared. The message names the line of the block's opening fence and the file.
#
# Usage:
#   check-quoted-blocks.sh --page PAGE --root DIR [--tree NAME=DIR]...
#                          [--literal TARGET=TEXT]... [--require TARGET]...
#                          [--unmarked]
#
# Exit status: 0 the page quotes what it marks; 1 a difference, each printed on a
# line starting "check-quoted-blocks: <page>:"; 2 a usage error, a missing page,
# root or tree, or a reader that failed.
set -uo pipefail
export LC_ALL=C

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BLOCK_READER="$HERE/lib/fenced-blocks.awk"
MARKER_READER="$HERE/lib/marked-blocks.awk"

die() { printf 'check-quoted-blocks: %s\n' "$*" >&2; exit 2; }

PAGE=""
ROOT=""
UNMARKED=0
TREE_NAMES=()
TREE_DIRS=()
LIT_TARGETS=()
LIT_TEXTS=()
REQUIRED=()
while [ "$#" -gt 0 ]; do
  case "$1" in
    --page) [ "$#" -ge 2 ] || die "--page needs a file"; PAGE=$2; shift 2 ;;
    --root) [ "$#" -ge 2 ] || die "--root needs a directory"; ROOT=$2; shift 2 ;;
    --tree)
      [ "$#" -ge 2 ] || die "--tree needs NAME=DIR"
      case "$2" in ?*=?*) ;; *) die "--tree wants NAME=DIR, got: $2" ;; esac
      for known in ${TREE_NAMES[@]+"${TREE_NAMES[@]}"}; do
        [ "$known" != "${2%%=*}" ] || die "--tree names ${2%%=*} twice"
      done
      TREE_NAMES+=("${2%%=*}"); TREE_DIRS+=("${2#*=}"); shift 2 ;;
    --literal)
      [ "$#" -ge 2 ] || die "--literal needs TARGET=TEXT"
      case "$2" in ?*=*) ;; *) die "--literal wants TARGET=TEXT, got: $2" ;; esac
      LIT_TARGETS+=("${2%%=*}"); LIT_TEXTS+=("${2#*=}"); shift 2 ;;
    --require) [ "$#" -ge 2 ] || die "--require needs a target"; REQUIRED+=("$2"); shift 2 ;;
    --unmarked) UNMARKED=1; shift ;;
    *) die "unknown argument: $1 (usage: --page PAGE --root DIR [--tree NAME=DIR]... [--literal TARGET=TEXT]... [--require TARGET]... [--unmarked])" ;;
  esac
done
[ -n "$PAGE" ] || die "--page is required"
[ -n "$ROOT" ] || die "--root is required"
[ -f "$PAGE" ] || die "no page at $PAGE"
[ -d "$ROOT" ] || die "no root directory at $ROOT"
for i in "${!TREE_DIRS[@]}"; do
  [ -d "${TREE_DIRS[i]}" ] || die "no directory at ${TREE_DIRS[i]} for the tree ${TREE_NAMES[i]}"
done

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

# Each marked block is written to its own file, beside files naming its target and
# its marker's line.
mkdir -p "$WORK/quotes"
awk -f "$BLOCK_READER" "$PAGE" > "$WORK/blocks" || die "the block reader failed on $PAGE"
awk -v blocks="$WORK/blocks" -f "$MARKER_READER" "$PAGE" > "$WORK/marked" || die "the marker reader failed on $PAGE"
awk -v out="$WORK/quotes" '
  /^marker / {
    n = $2
    printf "%s\n", $4 > (out "/" n ".target"); close(out "/" n ".target")
    printf "%s\n", $5 > (out "/" n ".line"); close(out "/" n ".line")
    if (f != "") close(f)
    f = out "/" n ".block"
    if ($3 == "unfenced") printf "UNFENCED\n" > f
    else printf "" > f
    next
  }
  { printf "%s\n", substr($0, 3) > f }
  END { if (f != "") close(f) }
' "$WORK/marked" || die "the marked blocks could not be split"

fail=0
say() { printf 'check-quoted-blocks: %s:%s: %s\n' "$PAGE" "$1" "$2"; fail=1; }

# resolve <target>: sets RESOLVED to the file the target names, or RESOLVE_ERR.
RESOLVED=""
RESOLVE_ERR=""
resolve() {
  local t=$1 name path i held="" count=0 only=""
  RESOLVED=""; RESOLVE_ERR=""
  if [[ $t == *:* ]]; then
    name=${t%%:*}; path=${t#*:}
    for i in "${!TREE_NAMES[@]}"; do
      [ "${TREE_NAMES[i]}" = "$name" ] || continue
      if [ -f "${TREE_DIRS[i]}/$path" ]; then RESOLVED="${TREE_DIRS[i]}/$path"
      else RESOLVE_ERR="quotes $t, which the tree $name does not hold"; fi
      return
    done
    RESOLVE_ERR="quotes $t, but no --tree names $name"
    return
  fi
  if [ -f "$ROOT/$t" ]; then RESOLVED="$ROOT/$t"; return; fi
  for i in "${!TREE_NAMES[@]}"; do
    [ -f "${TREE_DIRS[i]}/$t" ] || continue
    count=$((count + 1)); only="${TREE_DIRS[i]}/$t"
    held="${held:+$held, }${TREE_NAMES[i]}"
  done
  case "$count" in
    0) RESOLVE_ERR="quotes $t, which neither the root nor any tree holds" ;;
    1) RESOLVED="$only" ;;
    *) RESOLVE_ERR="quotes $t, which the trees $held both hold; write the marker as NAME:PATH" ;;
  esac
}

# placed <block file> <file>: succeeds when the block matches the file as the
# header states. Fails printing the first line of the block that could not be
# placed, at the offset that placed the most.
placed() {
  awk -v target="$2" '
    BEGIN {
      while ((getline l < target) > 0) {
        f[++nf] = l
        match(l, /^ */); if (RLENGTH > maxlead) maxlead = RLENGTH
      }
    }
    /^[ ]*\[… omitted: .*\]$/ { runs++; next }
    { if (runs == 0) runs = 1; r[runs, ++len[runs]] = $0 }
    END {
      bestruns = -1; bestlines = -1; bestfail = ""; pad = ""
      for (k = 0; k <= maxlead; k++) {
        pos = 1; nplaced = 0; fail = ""; failed = 0
        for (g = 1; g <= runs; g++) {
          if (len[g] == 0) continue
          found = 0; most = 0; failedline = r[g, 1]
          for (s = pos; s + len[g] - 1 <= nf; s++) {
            p = 0
            while (p < len[g]) {
              b = r[g, p + 1]; l = f[s + p]
              if (b == "") { if (l !~ /^[ \t]*$/) break }
              else if (pad b != l) break
              p++
            }
            if (p == len[g]) { found = 1; pos = s + len[g]; break }
            if (p >= most) { most = p; failedline = r[g, p + 1] }
          }
          if (!found) { failed = 1; fail = failedline; break }
          nplaced++
        }
        if (!failed) exit 0
        if (nplaced > bestruns || (nplaced == bestruns && most > bestlines)) {
          bestruns = nplaced; bestlines = most; bestfail = fail
        }
        pad = pad " "
      }
      print bestfail
      exit 1
    }
  ' "$1"
}

quoted=0
for target_file in "$WORK"/quotes/*.target; do
  [ -f "$target_file" ] || continue
  i="${target_file%.target}"
  target="$(cat "$target_file")"
  line="$(cat "$i.line")"
  quoted=$((quoted + 1))
  if [ "$(cat "$i.block")" = UNFENCED ]; then
    say "$line" "marks a quote of $target with no fenced block on the next line"
    continue
  fi
  literal=-1
  for j in ${LIT_TARGETS[@]+"${!LIT_TARGETS[@]}"}; do
    if [ "${LIT_TARGETS[j]}" = "$target" ]; then literal=$j; break; fi
  done
  if [ "$literal" -ge 0 ]; then
    if [ "$(cat "$i.block")" != "${LIT_TEXTS[literal]}" ]; then
      say "$line" "quotes $target as \"$(sed ':a;N;$!ba;s/\n/ \/ /g' "$i.block")\", but the expected text is \"${LIT_TEXTS[literal]}\""
    fi
    continue
  fi
  resolve "$target"
  if [ -n "$RESOLVE_ERR" ]; then say "$line" "$RESOLVE_ERR"; continue; fi
  if ! msg="$(placed "$i.block" "$RESOLVED")"; then
    shown="$msg"; [ -n "$shown" ] || shown="(an empty line)"
    say "$line" "quotes $target with lines it does not hold at one indentation, in order: no place for the line: $shown"
  fi
done

for want in ${REQUIRED[@]+"${REQUIRED[@]}"}; do
  named=0
  for target_file in "$WORK"/quotes/*.target; do
    [ -f "$target_file" ] || continue
    [ "$(cat "$target_file")" != "$want" ] || { named=1; break; }
  done
  if [ "$named" -eq 0 ]; then
    printf 'check-quoted-blocks: %s: marks no block quoting %s\n' "$PAGE" "$want"
    fail=1
  fi
done

if [ "$UNMARKED" -eq 1 ]; then
  # The opening fences of the marked blocks, and every window of three
  # consecutive non-empty lines of each other block, as "<fence line> SEP l1 SEP
  # l2 SEP l3".
  awk '/^marker / && $3 == "fenced" { print $5 + 1 }' "$WORK/marked" > "$WORK/marked-fences"
  awk -v marked="$WORK/marked-fences" '
    BEGIN { SEP = "\001"; while ((getline l < marked) > 0) skip[l] = 1 }
    function flush(   i) {
      for (i = 1; i + 2 <= n; i++)
        if (length(b[i]) && length(b[i + 1]) && length(b[i + 2]))
          print start SEP b[i] SEP b[i + 1] SEP b[i + 2]
      n = 0
    }
    /^block / { flush(); start = $2; keep = !(start in skip); next }
    keep { b[++n] = substr($0, 3) }
    END { flush() }
  ' "$WORK/blocks" > "$WORK/windows" || die "the block windows could not be read"
  : > "$WORK/hits"
  for i in ${TREE_NAMES[@]+"${!TREE_NAMES[@]}"}; do
    find "${TREE_DIRS[i]}" -type f -print0 | sort -z > "$WORK/tree-files"
    [ -s "$WORK/tree-files" ] || continue
    # shellcheck disable=SC2016  # the awk program is single-quoted on purpose
    xargs -0 awk -v wins="$WORK/windows" -v name="${TREE_NAMES[i]}" -v dir="${TREE_DIRS[i]}" '
      BEGIN {
        SEP = "\001"
        while ((getline w < wins) > 0) {
          q = index(w, SEP); win[substr(w, q + 1)] = win[substr(w, q + 1)] " " substr(w, 1, q - 1)
        }
      }
      function flush(   s, k, m, a, c, key, np, parts, q) {
        for (s = 1; s + 2 <= nf; s++) {
          if (!length(f[s]) || !length(f[s + 1]) || !length(f[s + 2])) continue
          m = 1e9
          for (c = 0; c < 3; c++) { match(f[s + c], /^ */); if (RLENGTH < m) m = RLENGTH }
          for (k = 0; k <= m; k++) {
            key = substr(f[s], k + 1) SEP substr(f[s + 1], k + 1) SEP substr(f[s + 2], k + 1)
            if (!(key in win)) continue
            np = split(win[key], parts, " ")
            for (q = 1; q <= np; q++) {
              if (parts[q] in done) continue
              done[parts[q]] = 1
              rel = fname; if (index(rel, dir "/") == 1) rel = substr(rel, length(dir) + 2)
              print parts[q] "\t" name ":" rel
            }
          }
        }
        nf = 0
      }
      FNR == 1 { flush(); fname = FILENAME }
      { f[++nf] = $0 }
      END { flush() }
    ' < "$WORK/tree-files" >> "$WORK/hits" || die "the trees could not be searched"
  done
  sort -n -k1,1 -s "$WORK/hits" | awk -F '\t' '!seen[$1]++' > "$WORK/hits-first"
  while IFS=$'\t' read -r fence where; do
    say "$fence" "this unmarked block reproduces $where; mark it with a quotes marker"
  done < "$WORK/hits-first"
fi

if [ "$fail" -ne 0 ]; then exit 1; fi
printf 'check-quoted-blocks: %s quotes what it marks (%d marked blocks)\n' "$PAGE" "$quoted"
exit 0
