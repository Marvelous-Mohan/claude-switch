#!/bin/bash
SETTINGS="$HOME/.claude/settings.json"

if [ ! -f "$SETTINGS" ]; then
    echo "Error: settings.json not found at $SETTINGS"
    exit 1
fi

show_status() {
    if grep -q "localhost:4141" "$SETTINGS" 2>/dev/null; then
        echo "Current provider: Copilot Pro"
        grep -o '"ANTHROPIC_MODEL"[^,]*' "$SETTINGS" | head -1
    else
        echo "Current provider: Jan"
        grep -o '"model"[^,}]*' "$SETTINGS" | head -1
    fi
}

switch_to_copilot() {
    cat > "$SETTINGS" << 'EOF'
{
  "env": {
    "ANTHROPIC_BASE_URL": "http://localhost:4141",
    "ANTHROPIC_AUTH_TOKEN": "sk-dummy",
    "ANTHROPIC_MODEL": "claude-sonnet-4.5",
    "ANTHROPIC_DEFAULT_SONNET_MODEL": "claude-sonnet-4.5",
    "ANTHROPIC_DEFAULT_OPUS_MODEL": "claude-opus-4.5",
    "ANTHROPIC_DEFAULT_HAIKU_MODEL": "claude-haiku-4.5",
    "DISABLE_NON_ESSENTIAL_MODEL_CALLS": "1",
    "CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC": "1",
    "CLAUDE_CODE_ATTRIBUTION_HEADER": "0"
  },
  "permissions": { "allow": [] },
  "effortLevel": "high",
  "autoUpdatesChannel": "latest"
}
EOF
    echo "Switched to Copilot Pro"
    echo "Restart Claude Code for changes to take effect."
}

switch_to_jan() {
    cat > "$SETTINGS" << 'EOF'
{
  "autoUpdatesChannel": "latest",
  "model": "opus[1m]"
}
EOF
    echo "Switched to Jan"
    echo "Restart Claude Code for changes to take effect."
}

case "$1" in
    copilot)
        switch_to_copilot
        ;;
    jan)
        switch_to_jan
        ;;
    status)
        show_status
        ;;
    settings)
        echo "=== settings.json ==="
        cat "$SETTINGS"
        echo "====================="
        ;;
    clean)
        if grep -q "localhost:4141" "$SETTINGS" 2>/dev/null; then
            if command -v jq &> /dev/null; then
                jq 'del(.model)' "$SETTINGS" > "$SETTINGS.tmp" && mv "$SETTINGS.tmp" "$SETTINGS"
            fi
            echo "Cleaned rogue keys"
        else
            echo "No rogue keys found"
        fi
        ;;
    *)
        if grep -q "localhost:4141" "$SETTINGS" 2>/dev/null; then
            switch_to_jan
        else
            switch_to_copilot
        fi
        ;;
esac
