Write-Host @"
  ___ _ _       _   _           _
 / __(_) |_ ___| |_(_)___ _  _ | |___
| (_ | |  _/ -_)  _| / _ \ || || / -_)
 \___|_|\__\___|\__|_\___/\_, (_)_\___|
                          |__/

  Switch between Copilot Pro and Jan for Claude Code
  by Marvelous-Mohan
"@ -ForegroundColor Cyan
Write-Host ""

$claudeDir = "$env:USERPROFILE\.claude"

if (-not (Test-Path $claudeDir)) {
    New-Item -ItemType Directory -Path $claudeDir | Out-Null
    Write-Host "Created $claudeDir" -ForegroundColor Green
}

$scriptPath = "$claudeDir\s.ps1"
if (Test-Path $scriptPath) {
    Write-Host "s.ps1 already exists at $scriptPath" -ForegroundColor Yellow
    $overwrite = Read-Host "Overwrite? (y/N)"
    if ($overwrite -ne "y") {
        Write-Host "Keeping existing script. Skipping download." -ForegroundColor Gray
    }
    else {
        $scriptUrl = "https://raw.githubusercontent.com/Marvelous-Mohan/claude-switch/main/scripts/s.ps1"
        Invoke-WebRequest -Uri $scriptUrl -OutFile $scriptPath
        Write-Host "Updated s.ps1" -ForegroundColor Green
    }
}
else {
    $scriptUrl = "https://raw.githubusercontent.com/Marvelous-Mohan/claude-switch/main/scripts/s.ps1"
    Write-Host "Downloading switch script..." -ForegroundColor Yellow
    Invoke-WebRequest -Uri $scriptUrl -OutFile $scriptPath
    Write-Host "Installed s.ps1 to $scriptPath" -ForegroundColor Green
}

$currentPath = [Environment]::GetEnvironmentVariable("Path", "User")
if ($currentPath -notlike "*$claudeDir*") {
    [Environment]::SetEnvironmentVariable("Path", "$currentPath;$claudeDir", "User")
    Write-Host "Added $claudeDir to PATH" -ForegroundColor Green
}
else {
    Write-Host "PATH already includes $claudeDir" -ForegroundColor Gray
}

$hasNode = Get-Command node -ErrorAction SilentlyContinue
if (-not $hasNode) {
    Write-Host ""
    Write-Host "Node.js not found." -ForegroundColor Yellow
    Write-Host "copilot-api requires Node.js. Install from https://nodejs.org" -ForegroundColor Yellow
    $installNode = Read-Host "Open Node.js download page? (Y/n)"
    if ($installNode -ne "n") {
        Start-Process "https://nodejs.org"
    }
}

$hasCopilotApi = Get-Command copilot-api -ErrorAction SilentlyContinue
if (-not $hasCopilotApi -and $hasNode) {
    Write-Host ""
    Write-Host "copilot-api not found." -ForegroundColor Yellow
    $installCopilot = Read-Host "Install copilot-api? (Y/n)"
    if ($installCopilot -ne "n") {
        Write-Host "Installing copilot-api..." -ForegroundColor Yellow
        npm install -g copilot-api
        if ($LASTEXITCODE -eq 0) {
            Write-Host "copilot-api installed!" -ForegroundColor Green
            $auth = Read-Host "Authenticate with GitHub Copilot now? (Y/n)"
            if ($auth -ne "n") {
                Write-Host "Starting authentication..." -ForegroundColor Yellow
                copilot-api auth
            }
        }
        else {
            Write-Host "Failed to install copilot-api. Try: npm install -g copilot-api" -ForegroundColor Red
        }
    }
}
elseif ($hasCopilotApi) {
    Write-Host "copilot-api already installed" -ForegroundColor Green
}

$janPath = "$env:LOCALAPPDATA\Programs\Jan\Jan.exe"
if (-not (Test-Path $janPath)) {
    Write-Host ""
    Write-Host "Jan app not found." -ForegroundColor Yellow
    $installJan = Read-Host "Download and install Jan? (Y/n)"
    if ($installJan -ne "n") {
        $janUrl = "https://github.com/janhq/jan/releases/download/v0.7.9/jan-win-x64-0.7.9.exe"
        $janInstaller = "$env:TEMP\jan-installer.exe"
        Write-Host "Downloading Jan..." -ForegroundColor Yellow
        Invoke-WebRequest -Uri $janUrl -OutFile $janInstaller
        Write-Host "Running Jan installer..." -ForegroundColor Yellow
        Start-Process -FilePath $janInstaller -Wait
        Remove-Item $janInstaller -ErrorAction SilentlyContinue
        Write-Host "Jan installed!" -ForegroundColor Green
    }
}
else {
    Write-Host "Jan app already installed" -ForegroundColor Green
}

$settingsPath = "$claudeDir\settings.json"
if (-not (Test-Path $settingsPath)) {
    $settings = @{
        env = @{
            ANTHROPIC_BASE_URL = "http://localhost:4141"
            ANTHROPIC_AUTH_TOKEN = "sk-dummy"
            ANTHROPIC_MODEL = "claude-sonnet-4.5"
            ANTHROPIC_DEFAULT_SONNET_MODEL = "claude-sonnet-4.5"
            ANTHROPIC_DEFAULT_OPUS_MODEL = "claude-opus-4.5"
            ANTHROPIC_DEFAULT_HAIKU_MODEL = "claude-haiku-4.5"
            DISABLE_NON_ESSENTIAL_MODEL_CALLS = "1"
            CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC = "1"
            CLAUDE_CODE_ATTRIBUTION_HEADER = "0"
        }
        permissions = @{ allow = @() }
        effortLevel = "high"
        autoUpdatesChannel = "latest"
    }
    $settings | ConvertTo-Json -Depth 10 | Set-Content $settingsPath -Encoding utf8
    Write-Host "Created default settings.json (Copilot mode)" -ForegroundColor Green
}

Write-Host ""
Write-Host "==================================================" -ForegroundColor Cyan
Write-Host "  Installation Complete!" -ForegroundColor Green
Write-Host "==================================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Usage:" -ForegroundColor White
Write-Host "  s              Toggle between Copilot and Jan" -ForegroundColor Gray
Write-Host "  s copilot      Switch to Copilot Pro" -ForegroundColor Gray
Write-Host "  s jan          Switch to Jan" -ForegroundColor Gray
Write-Host "  s status       Show current provider" -ForegroundColor Gray
Write-Host "  s settings     Display current settings.json" -ForegroundColor Gray
Write-Host ""
Write-Host "Restart your terminal for PATH changes to take effect." -ForegroundColor Yellow
