#!/usr/bin/env bash
# Rebuilds <skill>.zip for every folder that contains a SKILL.md.
set -euo pipefail

cd "$(dirname "$0")"

count=0
for dir in */; do
	skill="${dir%/}"
	[[ -f "$skill/SKILL.md" ]] || continue
	rm -f "$skill.zip"
	zip -qr "$skill.zip" "$skill/"
	echo "built $skill.zip"
	count=$((count + 1))
done

echo "$count zip(s) built"
