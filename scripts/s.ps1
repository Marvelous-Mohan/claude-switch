param(
    [Parameter(Position = 0)]
    [ValidateSet("copilot", "jan", "status", "settings", "clean", "")]
    [string]$Action = ""
)

$settingsPath = "$env:USERPROFILE\.claude\settings.json"

if (-not (Test-Path $settingsPath)) {
    Write-Host "Error: settings.json not found at $settingsPath" -ForegroundColor Red
    exit 1
}

$json = Get-Content $settingsPath -Raw | ConvertFrom-Json

$isCurrentlyCopilot = $json.PSObject.Properties.Name -contains "env" -and
                      $json.env.PSObject.Properties.Name -contains "ANTHROPIC_BASE_URL" -and
                      $json.env.ANTHROPIC_BASE_URL -eq "http://localhost:4141"

function Save-Settings {
    param($data)
    $data | ConvertTo-Json -Depth 10 | Set-Content -Path $settingsPath -Encoding utf8
}

function Show-Status {
    if ($isCurrentlyCopilot) {
        Write-Host "Current provider: " -NoNewline
        Write-Host "Copilot Pro" -ForegroundColor Green
        Write-Host "Base URL: $($json.env.ANTHROPIC_BASE_URL)"
        Write-Host "Model: $($json.env.ANTHROPIC_MODEL)"
    }
    else {
        Write-Host "Current provider: " -NoNewline
        Write-Host "Jan" -ForegroundColor Cyan
        if ($json.PSObject.Properties.Name -contains "model") {
            Write-Host "Model: $($json.model)"
        }
    }
}

function Switch-ToCopilot {
    $json.PSObject.Properties.Remove("model")

    $envObj = @{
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
    $json | Add-Member -NotePropertyName "env" -NotePropertyValue $envObj -Force

    if (-not ($json.PSObject.Properties.Name -contains "permissions")) {
        $json | Add-Member -NotePropertyName "permissions" -NotePropertyValue @{ allow = @() }
    }
    if (-not ($json.PSObject.Properties.Name -contains "effortLevel")) {
        $json | Add-Member -NotePropertyName "effortLevel" -NotePropertyValue "high"
    }
    if (-not ($json.PSObject.Properties.Name -contains "autoUpdatesChannel")) {
        $json | Add-Member -NotePropertyName "autoUpdatesChannel" -NotePropertyValue "latest"
    }

    Save-Settings $json
    Write-Host "Switched to " -NoNewline
    Write-Host "Copilot Pro" -ForegroundColor Green
    Write-Host "Restart Claude Code for changes to take effect." -ForegroundColor Yellow
}

function Switch-ToJan {
    $json.PSObject.Properties.Remove("env")
    $json.PSObject.Properties.Remove("permissions")
    $json.PSObject.Properties.Remove("effortLevel")

    $json | Add-Member -NotePropertyName "model" -NotePropertyValue "opus[1m]" -Force

    if (-not ($json.PSObject.Properties.Name -contains "autoUpdatesChannel")) {
        $json | Add-Member -NotePropertyName "autoUpdatesChannel" -NotePropertyValue "latest"
    }

    Save-Settings $json
    Write-Host "Switched to " -NoNewline
    Write-Host "Jan" -ForegroundColor Cyan
    Write-Host "Restart Claude Code for changes to take effect." -ForegroundColor Yellow
}

function Clean-Model {
    if ($json.PSObject.Properties.Name -contains "model") {
        $json.PSObject.Properties.Remove("model")
        Save-Settings $json
        Write-Host "Cleaned rogue 'model' key from settings.json" -ForegroundColor Green
    }
    else {
        Write-Host "No rogue keys found." -ForegroundColor Gray
    }
}

switch ($Action) {
    "copilot" { Switch-ToCopilot }
    "jan"     { Switch-ToJan }
    "status"  { Show-Status }
    "settings" {
        Write-Host "=== settings.json ===" -ForegroundColor Magenta
        Get-Content $settingsPath
        Write-Host "=====================" -ForegroundColor Magenta
    }
    "clean"   { Clean-Model }
    default {
        if ($isCurrentlyCopilot) {
            Switch-ToJan
        }
        else {
            Switch-ToCopilot
        }
    }
}
