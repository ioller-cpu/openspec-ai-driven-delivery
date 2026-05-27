#!/bin/bash
set -e
DIR="$(cd "$(dirname "$0")" && pwd)"
TARGET="${1:-.}"
TARGET="$(cd "$TARGET" && pwd)"

echo "=== AI-Driven Delivery: OpenSpec Setup ==="
echo "Target: $TARGET"
echo

# 1. Init oficial if not already initialized
if [ ! -d "$TARGET/.claude/commands/opsx" ]; then
  echo "[1/5] Running openspec init..."
  (cd "$TARGET" && openspec init --tools claude)
else
  echo "[1/5] OpenSpec already initialized, skipping init"
fi

# 2. Install custom schema
echo "[2/5] Installing ai-driven-delivery schema..."
mkdir -p "$TARGET/openspec/schemas/ai-driven-delivery/templates"
cp "$DIR/schema/schema.yaml" "$TARGET/openspec/schemas/ai-driven-delivery/"
cp "$DIR/schema/templates/"* "$TARGET/openspec/schemas/ai-driven-delivery/templates/"

# 3. Apply config template if schema not yet configured
if ! grep -q "schema: ai-driven-delivery" "$TARGET/openspec/config.yaml" 2>/dev/null; then
  if [ ! -f "$TARGET/openspec/config.yaml" ]; then
    echo "[3/5] Creating config.yaml from template..."
    cp "$DIR/config.template.yaml" "$TARGET/openspec/config.yaml"
  else
    echo "[3/5] Updating schema reference in existing config.yaml..."
    sed -i 's/^schema:.*/schema: ai-driven-delivery/' "$TARGET/openspec/config.yaml"
  fi
  echo "  >> Review openspec/config.yaml and fill in your project details"
else
  echo "[3/5] Config already uses ai-driven-delivery schema, skipping"
fi

# 4. Apply skill overlays (RS + AC + JV protocols)
echo "[4/5] Applying skill overlays..."
for cmd in "$DIR"/overlays/commands/opsx/*.md; do
  [ -f "$cmd" ] && cp "$cmd" "$TARGET/.claude/commands/opsx/"
done
for skill_dir in "$DIR"/overlays/skills/openspec-*/; do
  if [ -d "$skill_dir" ]; then
    skill_name=$(basename "$skill_dir")
    mkdir -p "$TARGET/.claude/skills/${skill_name}"
    cp "$skill_dir/SKILL.md" "$TARGET/.claude/skills/${skill_name}/SKILL.md"
  fi
done

# 5. Install shared protocol files (JV: Jira validation template)
echo "[5/5] Installing protocol files..."
mkdir -p "$TARGET/openspec/protocols"
cp "$DIR"/protocols/* "$TARGET/openspec/protocols/"

echo
echo "=== Setup Complete ==="
echo "  Schema:    ai-driven-delivery (openspec/schemas/ai-driven-delivery/)"
echo "  Overlays:  new, ff, valida, verify (RS + JV + AC protocols)"
echo "  Protocols: openspec/protocols/ (jira-task-template.md)"
echo "  Config:    openspec/config.yaml"
echo
echo "Next steps:"
echo "  1. Edit openspec/config.yaml with your project details (tech_stack, etc.)"
echo "  2. Validate a ticket: /opsx:valida PROJ-123"
echo "  3. Start working: /opsx:new or /opsx:ff"
