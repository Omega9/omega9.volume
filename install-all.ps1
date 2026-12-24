# install-all.ps1 - installs all 17 omega9.* YASB addons from GitHub.
# Existing addon folders are never overwritten: if a folder already exists, the addon is skipped.
# config.yaml is not changed.
# Run: powershell -NoProfile -ExecutionPolicy Bypass -File .\install-all.ps1

$ErrorActionPreference = 'Continue'

$addons = @(
    @{ Id = 'omega9.clock';         Kind = 'widget'; Url = 'https://github.com/Omega9/omega9.clock' },
    @{ Id = 'omega9.cpu';           Kind = 'widget'; Url = 'https://github.com/Omega9/omega9.cpu' },
    @{ Id = 'omega9.desktops';      Kind = 'widget'; Url = 'https://github.com/Omega9/omega9.desktops' },
    @{ Id = 'omega9.language';      Kind = 'widget'; Url = 'https://github.com/Omega9/omega9.language' },
    @{ Id = 'omega9.media';         Kind = 'widget'; Url = 'https://github.com/Omega9/omega9.media' },
    @{ Id = 'omega9.memory';        Kind = 'widget'; Url = 'https://github.com/Omega9/omega9.memory' },
    @{ Id = 'omega9.microphone';    Kind = 'widget'; Url = 'https://github.com/Omega9/omega9.microphone' },
    @{ Id = 'omega9.notifications'; Kind = 'widget'; Url = 'https://github.com/Omega9/omega9.notifications' },
    @{ Id = 'omega9.systray';       Kind = 'widget'; Url = 'https://github.com/Omega9/omega9.systray' },
    @{ Id = 'omega9.taskbar';       Kind = 'widget'; Url = 'https://github.com/Omega9/omega9.taskbar' },
    @{ Id = 'omega9.volume';        Kind = 'widget'; Url = 'https://github.com/Omega9/omega9.volume' },
    @{ Id = 'omega9.weather';       Kind = 'widget'; Url = 'https://github.com/Omega9/omega9.weather' },
    @{ Id = 'omega9.openshell';     Kind = 'widget'; Url = 'https://github.com/Omega9/omega9.openshell' },
    @{ Id = 'omega9.cmdpal';        Kind = 'widget'; Url = 'https://github.com/Omega9/omega9.cmdpal' },
    @{ Id = 'omega9.separator';     Kind = 'widget'; Url = 'https://github.com/Omega9/omega9.separator' },
    @{ Id = 'omega9.compact';       Kind = 'layout'; Url = 'https://github.com/Omega9/omega9.compact' },
    @{ Id = 'omega9.nord';          Kind = 'theme';  Url = 'https://github.com/Omega9/omega9.nord' }
)

$yasbc = $null
foreach ($name in @('yasbc.exe', 'yasbc')) {
    $found = Get-Command $name -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($found) { $yasbc = $found.Source; break }
}
if (-not $yasbc) {
    foreach ($root in @($env:ProgramFiles, ${env:ProgramFiles(x86)})) {
        if (-not $root) { continue }
        $candidate = Join-Path $root 'YASB\yasbc.exe'
        if (Test-Path -LiteralPath $candidate) { $yasbc = $candidate; break }
    }
}
if (-not $yasbc) {
    Write-Host 'yasbc.exe was not found. Install YASB 3.0 or later first.'
    return
}

$configDir = if ($env:YASB_CONFIG_HOME) { $env:YASB_CONFIG_HOME } else { Join-Path $env:USERPROFILE '.config\yasb' }

$installed = 0
$skipped = 0
$failed = 0

foreach ($addon in $addons) {
    $sub = switch ($addon.Kind) { 'widget' { 'widgets' } 'layout' { 'layouts' } 'theme' { 'themes' } }
    $target = Join-Path (Join-Path $configDir $sub) $addon.Id
    if (Test-Path -LiteralPath $target) {
        Write-Host ("skip    {0} (already exists: {1})" -f $addon.Id, $target)
        $skipped++
        continue
    }
    Write-Host ("install {0}" -f $addon.Id)
    $global:LASTEXITCODE = 0
    $cmdLine = 'echo y| "' + $yasbc + '" addons install "' + $addon.Url + '"'
    $out = & cmd.exe /c $cmdLine 2>&1 | Out-String
    if ($LASTEXITCODE -eq 0) {
        Write-Host ("ok      {0}" -f $addon.Id)
        $installed++
    } else {
        Write-Host ("FAILED  {0}" -f $addon.Id)
        ($out.Trim() -split "`r?`n") | Where-Object { $_ } | ForEach-Object { Write-Host ("        " + $_) }
        $failed++
    }
}

Write-Host ''
Write-Host ("Done. installed: {0}, skipped: {1}, failed: {2}" -f $installed, $skipped, $failed)
Write-Host 'config.yaml was not changed: add the ids you need to your bar yourself.'
if ($installed -gt 0) {
    Write-Host 'Layout: layout: omega9.compact    Theme: theme: omega9.nord'
}
return
