#!/bin/bash
set -e
DIR="$(cd "$(dirname "$0")" && pwd)"
TARGET="${1:-.}"
TARGET="$(cd "$TARGET" && pwd)"

echo "=== AI-Driven Delivery: OpenSpec Upgrade ==="
echo "Target: $TARGET"
echo

# 1. Update vanilla skills/commands from official OpenSpec
echo "[1/3] Running openspec update --force..."
(cd "$TARGET" && openspec update --force)

# 2. Re-apply skill overlays on top of updated vanilla
echo "[2/3] Re-applying skill overlays..."
for cmd in "$DIR"/overlays/commands/opsx/*.md; do
  [ -f "$cmd" ] && cp "$cmd" "$TARGET/.claude/commands/opsx/"
done
for skill_dir in "$DIR"/overlays/skills/openspec-*/; do
  if [ -d "$skill_dir" ]; then
    skill_name=$(basename "$skill_dir")
    cp "$skill_dir/SKILL.md" "$TARGET/.claude/skills/${skill_name}/SKILL.md"
  fi
done

# 3. Update schema (schema and config are safe from openspec update, but schema.yaml may have improvements)
echo "[3/3] Updating ai-driven-delivery schema..."
mkdir -p "$TARGET/openspec/schemas/ai-driven-delivery/templates"
cp "$DIR/schema/schema.yaml" "$TARGET/openspec/schemas/ai-driven-delivery/"
cp "$DIR/schema/templates/"* "$TARGET/openspec/schemas/ai-driven-delivery/templates/"

echo
echo "=== Upgrade Complete ==="
echo "  Vanilla skills updated to latest OpenSpec"
echo "  Custom overlays re-applied (new, ff, verify)"
echo "  Schema updated"
echo
echo "If OpenSpec changed significantly, review overlays for compatibility:"
echo "  diff <(openspec instructions apply --help) overlays/commands/opsx/apply.md"
