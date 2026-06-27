#!/usr/bin/env bash
set -euo pipefail

REPO_URL="${1:-https://github.com/AgriciDaniel/claude-seo.git}"
TEMP_DIR="$(mktemp -d)"
PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "========================================"
echo "  SEO Auditor - Opencode Skill Install"
echo "========================================"
echo ""

# Step 1: Clone claude-seo
echo "[1/6] Cloning claude-seo..."
git clone --depth 1 "$REPO_URL" "$TEMP_DIR"

# Step 2: Copy skills
echo "[2/6] Installing SEO skills..."
SKILLS_TARGET="$PROJECT_ROOT/.opencode/skills"
mkdir -p "$SKILLS_TARGET"
[ -d "$SKILLS_TARGET" ] && rm -rf "$SKILLS_TARGET"
cp -r "$TEMP_DIR/skills/" "$SKILLS_TARGET"
echo "  -> $(ls -d "$SKILLS_TARGET"/*/ 2>/dev/null | wc -l) skills installed"

# Step 3: Convert & copy agents
echo "[3/6] Converting SEO agents..."
AGENTS_TARGET="$PROJECT_ROOT/.opencode/agents"
mkdir -p "$AGENTS_TARGET"
[ -d "$AGENTS_TARGET" ] && rm -rf "$AGENTS_TARGET"
mkdir -p "$AGENTS_TARGET"

for file in "$TEMP_DIR"/agents/*.md; do
    name=$(basename "$file")
    awk '
    BEGIN { in_fm = 0; fm_done = 0; body_start = 0; }
    /^---$/ && fm_done == 0 && body_start == 0 { in_fm = 1; body_start = 1; next; }
    /^---$/ && in_fm == 1 { in_fm = 0; fm_done = 1; next; }
    in_fm == 1 {
        if (/^description:\s*(.*)/) { desc = gensub(/^description:\s*["'\'']?(.*?)["'\'']?\s*$/, "\\1", "g", $0); }
        if (/^model:\s*(.*)/) { model_val = gensub(/^model:\s*/, "", "g", $0); }
        if (/^maxTurns:\s*(\d+)/) { turns = gensub(/^maxTurns:\s*(\d+).*/, "\\1", "g", $0); }
        if (/^tools:\s*(.*)/) {
            s = gensub(/^tools:\s*/, "", "g", $0);
            gsub(/#.*$/, "", s);
            split(s, arr, ",");
            for (i in arr) {
                gsub(/^[ \t]+|[ \t]+$/, "", arr[i]);
                if (arr[i] != "") {
                    if (arr[i] == "Read") perm["read"] = "allow";
                    if (arr[i] == "Bash") perm["bash"] = "allow";
                    if (arr[i] == "Write") perm["edit"] = "allow";
                    if (arr[i] == "Glob") perm["glob"] = "allow";
                    if (arr[i] == "Grep") perm["grep"] = "allow";
                    if (arr[i] == "WebFetch") perm["webfetch"] = "allow";
                    if (arr[i] == "WebSearch") perm["websearch"] = "allow";
                }
            }
        }
        next;
    }
    fm_done == 1 {
        if (body == "") { body = $0; } else { body = body "\n" $0; }
    }
    END {
        if (desc == "") desc = "SEO specialist agent";
        if (model_val == "") model_val = "sonnet";
        if (turns == "") turns = 15;

        model = "anthropic/claude-sonnet-4-20250514";
        if (model_val == "haiku") model = "anthropic/claude-haiku-4-20250514";
        if (model_val == "opus") model = "anthropic/claude-opus-4-20250514";

        print "---";
        print "description: " desc;
        print "mode: subagent";
        print "model: " model;
        print "temperature: 0.1";
        print "steps: " turns;
        print "permission:";
        if (perm["read"] == "") perm["read"] = "allow";
        for (p in perm) print "  " p ": " perm[p];
        print "---";
        print body;
    }
    ' "$file" > "$AGENTS_TARGET/$name"
done

echo "  -> $(ls "$AGENTS_TARGET"/*.md 2>/dev/null | wc -l) agents installed"

# Step 4: Copy Python scripts
echo "[4/6] Copying Python scripts..."
SCRIPTS_TARGET="$PROJECT_ROOT/scripts"
[ -d "$SCRIPTS_TARGET" ] && rm -rf "$SCRIPTS_TARGET"
cp -r "$TEMP_DIR/scripts" "$SCRIPTS_TARGET"
echo "  -> $(ls "$SCRIPTS_TARGET"/*.py 2>/dev/null | wc -l) scripts copied"

# Step 5: Install Python dependencies
echo "[5/6] Installing Python dependencies..."
VENV_PATH="$PROJECT_ROOT/.venv"
if [ ! -d "$VENV_PATH" ]; then
    python3 -m venv "$VENV_PATH" 2>/dev/null || python -m venv "$VENV_PATH" 2>/dev/null || true
fi

if [ -f "$VENV_PATH/bin/pip" ]; then
    "$VENV_PATH/bin/pip" install -r "$PROJECT_ROOT/requirements.txt" 2>/dev/null || true
elif [ -f "$VENV_PATH/Scripts/pip" ]; then
    "$VENV_PATH/Scripts/pip" install -r "$PROJECT_ROOT/requirements.txt" 2>/dev/null || true
else
    pip install -r "$PROJECT_ROOT/requirements.txt" 2>/dev/null || true
fi
echo "  -> Python deps installed"

# Step 6: Install Playwright (optional)
echo "[6/6] Installing Playwright (optional)..."
if [ -f "$VENV_PATH/bin/python" ]; then
    "$VENV_PATH/bin/python" -m playwright install chromium 2>/dev/null || true
elif [ -f "$VENV_PATH/Scripts/python" ]; then
    "$VENV_PATH/Scripts/python" -m playwright install chromium 2>/dev/null || true
else
    python -m playwright install chromium 2>/dev/null || true
fi

# Cleanup
rm -rf "$TEMP_DIR"

echo ""
echo "========================================"
echo "  Installation Complete!"
echo "========================================"
echo ""
echo "Next steps:"
echo "  opencode"
echo "  Then ask: 'Audit https://example.com for SEO issues'"
echo ""
