# Windows 11 Minimal Mode - user applications only; no admin required.
# Saves launch paths for apps that receive a close request.
$ErrorActionPreference = 'Continue'
$stateFile = Join-Path $PSScriptRoot 'last-session.json'
$apps = @(
    [pscustomobject]@{ Name='Discord'; Process='Discord' },
    [pscustomobject]@{ Name='Spotify'; Process='Spotify' },
    [pscustomobject]@{ Name='Steam'; Process='steam' },
    [pscustomobject]@{ Name='Epic Games Launcher'; Process='EpicGamesLauncher' },
    [pscustomobject]@{ Name='Telegram'; Process='Telegram' },
    [pscustomobject]@{ Name='WhatsApp'; Process='WhatsApp' },
    [pscustomobject]@{ Name='Chrome (check open tabs first)'; Process='chrome' },
    [pscustomobject]@{ Name='Edge (check open tabs first)'; Process='msedge' }
)
Write-Host '=== Minimal Mode: select apps to CLOSE ===' -ForegroundColor Cyan
Write-Host 'Save your work first. Apps with no visible main window will be skipped.'
for ($i=0; $i -lt $apps.Count; $i++) {
    $running = @(Get-Process -Name $apps[$i].Process -ErrorAction SilentlyContinue).Count -gt 0
    Write-Host ('{0}. {1} [{2}]' -f ($i+1), $apps[$i].Name, $(if ($running) {'running'} else {'not running'}))
}
Write-Host 'Example: 1,2,3    or press Enter to cancel.'
$answer = Read-Host 'App numbers'
if ([string]::IsNullOrWhiteSpace($answer)) { Write-Host 'Cancelled.'; return }
$numbers = @($answer -split '[,; ]+' | Where-Object { $_ -match '^\d+$' } | ForEach-Object { [int]$_ } | Where-Object { $_ -ge 1 -and $_ -le $apps.Count } | Select-Object -Unique)
if ($numbers.Count -eq 0) { Write-Host 'No valid choices.'; return }
$records = @()
foreach ($number in $numbers) {
    $app = $apps[$number-1]
    $processes = @(Get-Process -Name $app.Process -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowHandle -ne 0 })
    if ($processes.Count -eq 0) { Write-Host "Skipped $($app.Name): no visible window."; continue }
    foreach ($p in $processes) {
        $path = $null
        try { $path = $p.Path } catch {}
        if (-not $path -or -not (Test-Path -LiteralPath $path -PathType Leaf)) {
            Write-Host "Skipped $($app.Name) PID $($p.Id): cannot safely capture executable path."
            continue
        }
        try {
            if ($p.CloseMainWindow()) {
                Write-Host "Close requested: $($app.Name) PID $($p.Id)"
                $records += [pscustomobject]@{ Name=$app.Name; Executable=$path }
            } else { Write-Host "No close signal sent to $($app.Name) PID $($p.Id)." }
        } catch { Write-Host "Could not request close: $($app.Name) PID $($p.Id)" }
    }
}
# Record only paths for apps selected during this run; overwritten each time.
@($records | Sort-Object Executable -Unique) | ConvertTo-Json -Depth 3 | Set-Content -LiteralPath $stateFile -Encoding UTF8
Write-Host 'Minimal Mode done. Windows itself was not changed.' -ForegroundColor Green
Write-Host 'Some apps may remain in the tray or background: disable their in-app background settings.'
Write-Host 'Normal-Mode.ps1 can reopen recorded apps, but cannot recover unsaved data or browser tabs.'
Read-Host 'Press Enter to exit' | Out-Null
