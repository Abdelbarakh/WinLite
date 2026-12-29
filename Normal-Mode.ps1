# Windows 11 Normal Mode - reopen executable paths recorded by Minimal-Mode.ps1.
# No admin, registry changes, service changes, or forced process termination.
$stateFile = Join-Path $PSScriptRoot 'last-session.json'
if (-not (Test-Path -LiteralPath $stateFile)) {
    Write-Host 'No saved session. Run Minimal-Mode.ps1 first.'
    Read-Host 'Press Enter to exit' | Out-Null
    return
}
try { $records = @(Get-Content -LiteralPath $stateFile -Raw | ConvertFrom-Json) }
catch { Write-Host 'Invalid session file. Nothing launched.'; return }
$allowedNames = @('Discord','Spotify','Steam','Epic Games Launcher','Telegram','WhatsApp','Chrome (check open tabs first)','Edge (check open tabs first)')
Write-Host '=== Normal Mode: reopen recorded applications ===' -ForegroundColor Cyan
foreach ($app in $records) {
    if ($app.Name -notin $allowedNames) { continue }
    $path = [string]$app.Executable
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) {
        Write-Host "Skipped $($app.Name): executable unavailable."
        continue
    }
    $existing = @(Get-CimInstance Win32_Process -Filter "Name = '$([IO.Path]::GetFileName($path).Replace("'", "''"))'" -ErrorAction SilentlyContinue | Where-Object { $_.ExecutablePath -eq $path })
    if ($existing.Count -gt 0) { Write-Host "Already running: $($app.Name)"; continue }
    try { Start-Process -FilePath $path -ErrorAction Stop; Write-Host "Started: $($app.Name)" }
    catch { Write-Host "Could not restart $($app.Name). Open it normally from Start menu." }
}
Write-Host 'Normal Mode done. Startup settings and Windows services were never changed.' -ForegroundColor Green
Read-Host 'Press Enter to exit' | Out-Null
