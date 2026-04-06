#!/bin/bash

echo "  ___ _ _       _   _           _"
echo " / __(_) |_ ___| |_(_)___ _  _ | |___"
echo "| (_ | |  _/ -_)  _| / _ \ || || / -_)"
echo " \___|_|\__\___|\__|_\___/\_, (_)_\___|"
echo "                          |__/"
echo ""
echo "  Switch between Copilot Pro and Jan for Claude Code"
echo "  by Marvelous-Mohan"
echo ""

CLAUDE_DIR="$HOME/.claude"
mkdir -p "$CLAUDE_DIR"

SCRIPT_PATH="$CLAUDE_DIR/s.sh"
if [ -f "$SCRIPT_PATH" ]; then
    echo "s.sh already exists at $SCRIPT_PATH"
    read -p "Overwrite? (y/N) " overwrite
    if [ "$overwrite" = "y" ]; then
        SCRIPT_URL="https://raw.githubusercontent.com/Marvelous-Mohan/claude-switch/main/scripts/s.sh"
        curl -fsSL "$SCRIPT_URL" -o "$SCRIPT_PATH"
        chmod +x "$SCRIPT_PATH"
        echo "Updated s.sh"
    else
        echo "Keeping existing script. Skipping download."
    fi
else
    SCRIPT_URL="https://raw.githubusercontent.com/Marvelous-Mohan/claude-switch/main/scripts/s.sh"
    echo "Downloading switch script..."
    curl -fsSL "$SCRIPT_URL" -o "$SCRIPT_PATH"
    chmod +x "$SCRIPT_PATH"
    echo "Installed s.sh to $SCRIPT_PATH"
fi

SHELL_RC=""
if [ -f "$HOME/.zshrc" ]; then
    SHELL_RC="$HOME/.zshrc"
elif [ -f "$HOME/.bashrc" ]; then
    SHELL_RC="$HOME/.bashrc"
elif [ -f "$HOME/.bash_profile" ]; then
    SHELL_RC="$HOME/.bash_profile"
fi

if [ -n "$SHELL_RC" ]; then
    if ! grep -q "claude-switch" "$SHELL_RC" 2>/dev/null; then
        echo "" >> "$SHELL_RC"
        echo "# claude-switch" >> "$SHELL_RC"
        echo "export PATH=\"\$HOME/.claude:\$PATH\"" >> "$SHELL_RC"
        echo "alias s=\"\$HOME/.claude/s.sh\"" >> "$SHELL_RC"
        echo "Added to PATH in $SHELL_RC"
    else
        echo "PATH already configured in $SHELL_RC"
    fi
else
    echo "No shell config file found. Add manually:"
    echo "  export PATH=\"\$HOME/.claude:\$PATH\""
    echo "  alias s=\"\$HOME/.claude/s.sh\""
fi

if ! command -v node &> /dev/null; then
    echo ""
    echo "Node.js not found. copilot-api requires Node.js."
    echo "Install from https://nodejs.org"
    read -p "Open Node.js download page? (Y/n) " install_node
    if [ "$install_node" != "n" ]; then
        if command -v xdg-open &> /dev/null; then
            xdg-open "https://nodejs.org"
        elif command -v open &> /dev/null; then
            open "https://nodejs.org"
        fi
    fi
fi

if command -v node &> /dev/null && ! command -v copilot-api &> /dev/null; then
    echo ""
    echo "copilot-api not found."
    read -p "Install copilot-api? (Y/n) " install_copilot
    if [ "$install_copilot" != "n" ]; then
        npm install -g copilot-api
        if [ $? -eq 0 ]; then
            echo "copilot-api installed!"
            read -p "Authenticate with GitHub Copilot now? (Y/n) " auth
            if [ "$auth" != "n" ]; then
                copilot-api auth
            fi
        else
            echo "Failed to install copilot-api. Try: npm install -g copilot-api"
        fi
    fi
elif command -v copilot-api &> /dev/null; then
    echo "copilot-api already installed"
fi

JAN_INSTALLED=false
if [ -d "/Applications/Jan.app" ]; then
    JAN_INSTALLED=true
elif [ -d "$HOME/.local/share/Jan" ]; then
    JAN_INSTALLED=true
elif command -v jan &> /dev/null; then
    JAN_INSTALLED=true
fi

if [ "$JAN_INSTALLED" = false ]; then
    echo ""
    echo "Jan app not found."
    read -p "Download Jan? (Y/n) " install_jan
    if [ "$install_jan" != "n" ]; then
        if [[ "$OSTYPE" == "darwin"* ]]; then
            if [[ $(uname -m) == "arm64" ]]; then
                JAN_URL="https://github.com/janhq/jan/releases/download/v0.7.9/jan-mac-arm64-0.7.9.dmg"
            else
                JAN_URL="https://github.com/janhq/jan/releases/download/v0.7.9/jan-mac-x64-0.7.9.dmg"
            fi
            echo "Downloading Jan for macOS..."
            curl -fsSL "$JAN_URL" -o /tmp/jan.dmg
            echo "Downloaded Jan to /tmp/jan.dmg"
            echo "Please open the DMG and drag Jan to Applications."
            open /tmp/jan.dmg
        else
            JAN_URL="https://github.com/janhq/jan/releases/download/v0.7.9/jan-linux-x86_64-0.7.9.AppImage"
            echo "Downloading Jan for Linux..."
            curl -fsSL "$JAN_URL" -o "$HOME/Jan.AppImage"
            chmod +x "$HOME/Jan.AppImage"
            echo "Downloaded Jan to ~/Jan.AppImage"
        fi
    fi
else
    echo "Jan app already installed"
fi

SETTINGS="$CLAUDE_DIR/settings.json"
if [ ! -f "$SETTINGS" ]; then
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
    echo "Created default settings.json (Copilot mode)"
fi

echo ""
echo "=================================================="
echo "  Installation Complete!"
echo "=================================================="
echo ""
echo "Usage:"
echo "  s              Toggle between Copilot and Jan"
echo "  s copilot      Switch to Copilot Pro"
echo "  s jan          Switch to Jan"
echo "  s status       Show current provider"
echo "  s settings     Display current settings.json"
echo ""
echo "Restart your terminal for changes to take effect."
