# claude-switch

Seamlessly switch between **GitHub Copilot Pro** and **Jan** as providers for Claude Code with a single command.

---

## Quick Install

### Windows (PowerShell)
```powershell
irm https://raw.githubusercontent.com/Marvelous-Mohan/claude-switch/main/install.ps1 | iex
```

### macOS / Linux (Bash)
```bash
curl -fsSL https://raw.githubusercontent.com/Marvelous-Mohan/claude-switch/main/install.sh | bash
```

> **Note:** Restart your terminal after installation for PATH changes to take effect.

---

## What Gets Installed

1. **Switch script** (`s.ps1` or `s.sh`) → `~/.claude/`
2. **PATH entry** → `~/.claude` added to your system PATH so `s` works from anywhere
3. **Default config** → `settings.json` created with Copilot mode
4. **Optional dependencies** → Installer checks for Node.js, copilot-api, and Jan, and offers to install them (you can skip any)

---

## Available Commands

| Command | Description |
|---------|-------------|
| `s` | Toggle between Copilot Pro and Jan |
| `s copilot` | Switch to GitHub Copilot Pro |
| `s jan` | Switch to Jan |
| `s status` | Show current provider and model |
| `s settings` | Display current `settings.json` contents |
| `s clean` | Remove rogue model keys from settings |

---

## Step-by-Step Usage Guide

### Step 1: Install

Run the one-liner install command for your platform (see [Quick Install](#quick-install) above).

The installer will:
- Download the switch script to `~/.claude/`
- Add `~/.claude` to your PATH
- Check for Node.js, copilot-api, and Jan (offers to install, but you can skip)
- Create a default `settings.json`

### Step 2: Restart Your Terminal

Close and reopen your terminal so the PATH changes take effect. After this, you can type `s` from any directory.

### Step 3: Start Your Provider

#### For Copilot Pro Mode

You need two things running:

1. **copilot-api** — Start the proxy server:
   ```bash
   copilot-api start
   ```
   This will authenticate with GitHub if needed. Keep this terminal running.

2. **Claude Code** — In a new terminal:
   ```bash
   claude
   ```

#### For Jan Mode

1. **Open Jan app** and make sure the API server is enabled (default port 1337)
2. **Claude Code** — In a terminal:
   ```bash
   claude
   ```

### Step 4: Switch Providers Anytime

While using Claude Code, switch providers with:

```bash
s              # Toggle between providers
s copilot      # Switch to Copilot Pro
s jan          # Switch to Jan
s status       # Check which provider is active
```

> **Important:** After switching, restart Claude Code for the new settings to take effect.

---

## How It Works

### Copilot Mode
Configures Claude Code's `settings.json` with:
- `ANTHROPIC_BASE_URL` → `http://localhost:4141` (copilot-api)
- All required model mappings for Claude 4.5 variants
- Non-essential traffic disabled

### Jan Mode
Sets a minimal config:
- `model` → `opus[1m]`
- Claude Code auto-detects Jan running locally

### Custom Settings Preservation
The script preserves any custom keys in your `settings.json` (like `statusLine`, custom commands, etc.) when switching between providers. Only provider-specific keys are added/removed.

---

## Prerequisites

| Provider | Required | Installed By Script? |
|----------|----------|---------------------|
| **Node.js** | For copilot-api | Offers download link |
| **copilot-api** | For Copilot mode | `npm install -g copilot-api` |
| **Jan app** | For Jan mode | Downloads installer |
| **GitHub Copilot Pro** | For Copilot mode | You need an active subscription |

> All dependencies are optional. You can skip any during installation and only use the provider(s) you have set up.

---

## Manual Setup

If you prefer not to use the installer:

### Windows
1. Copy `scripts/s.ps1` to `C:\Users\<YourUsername>\.claude\`
2. Add the folder to PATH:
   ```powershell
   [Environment]::SetEnvironmentVariable("Path", "$env:Path;$env:USERPROFILE\.claude", "User")
   ```
3. Restart terminal

### macOS / Linux
1. Copy `scripts/s.sh` to `~/.claude/`
2. Make executable:
   ```bash
   chmod +x ~/.claude/s.sh
   ```
3. Add to shell config (`~/.bashrc` or `~/.zshrc`):
   ```bash
   export PATH="$HOME/.claude:$PATH"
   alias s="$HOME/.claude/s.sh"
   ```
4. Restart terminal

---

## Troubleshooting

### `s` is not recognized
- Restart your terminal after installation
- Verify `~/.claude` is in your PATH: `echo $env:PATH` (Windows) or `echo $PATH` (macOS/Linux)

### Copilot mode not working
- Make sure `copilot-api start` is running in a separate terminal
- Check authentication: `copilot-api auth`
- Verify with `s status` — should show "Copilot Pro"

### Jan mode not working
- Make sure Jan app is running with API server enabled (port 1337)
- Verify with `s status` — should show "Jan"

### Settings not applying
- After switching with `s`, you must **restart Claude Code** for changes to take effect

---

## Repository Structure

```
claude-switch/
├── README.md              # This file
├── LICENSE                # MIT License
├── install.ps1            # Windows installer
├── install.sh             # macOS/Linux installer
└── scripts/
    ├── s.ps1              # Windows switch script
    └── s.sh               # macOS/Linux switch script
```

---

## License

MIT — See [LICENSE](LICENSE) for details.
