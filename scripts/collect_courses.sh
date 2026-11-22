#!/usr/bin/env bash
# Collects every course (code + title) offered in any semester from the live
# RUMAD "Horario de cursos disponibles en Matricula" listing and writes
# librumad2/data/courses.json. Takes ~45 min; one SSH session per semester.
#
#   scripts/collect_courses.sh [prefixes.txt]
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
prefixes="${1:-$root/librumad2/data/prefixes.txt}"
out="$root/librumad2/data/courses.json"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

cargo build -q --manifest-path "$root/Cargo.toml" -p librumad2 --example crawl_courses
crawler="$root/target/debug/examples/crawl_courses"

pids=()
for semester in 1 2 3 4; do
    "$crawler" crawl "$prefixes" "$semester" "$work/$semester.json" 2> "$work/$semester.log" &
    pids+=($!)
done
failed=0
for i in "${!pids[@]}"; do
    if ! wait "${pids[$i]}"; then
        echo "semester $((i + 1)) failed:" >&2
        tail -n 5 "$work/$((i + 1)).log" >&2
        failed=1
    fi
done
[ "$failed" -eq 0 ] || exit 1

[ -f "$out" ] && cp "$out" "$out.bak"
"$crawler" merge "$out" "$work"/[1-4].json
