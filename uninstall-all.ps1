# uninstall-all.ps1 - removes the 17 omega9.* YASB addons from your config folder.
# Only folders whose manifest.json has the matching id are touched; they go to the Recycle Bin.
# config.yaml is not changed.
# Run: powershell -NoProfile -ExecutionPolicy Bypass -File .\uninstall-all.ps1

$ErrorActionPreference = 'Continue'

Add-Type -AssemblyName Microsoft.VisualBasic

$addons = @(
    @{ Id = 'omega9.clock';         Kind = 'widget' },
    @{ Id = 'omega9.cpu';           Kind = 'widget' },
    @{ Id = 'omega9.desktops';      Kind = 'widget' },
    @{ Id = 'omega9.language';      Kind = 'widget' },
    @{ Id = 'omega9.media';         Kind = 'widget' },
    @{ Id = 'omega9.memory';        Kind = 'widget' },
    @{ Id = 'omega9.microphone';    Kind = 'widget' },
    @{ Id = 'omega9.notifications'; Kind = 'widget' },
    @{ Id = 'omega9.systray';       Kind = 'widget' },
    @{ Id = 'omega9.taskbar';       Kind = 'widget' },
    @{ Id = 'omega9.volume';        Kind = 'widget' },
    @{ Id = 'omega9.weather';       Kind = 'widget' },
    @{ Id = 'omega9.openshell';     Kind = 'widget' },
    @{ Id = 'omega9.cmdpal';        Kind = 'widget' },
    @{ Id = 'omega9.separator';     Kind = 'widget' },
    @{ Id = 'omega9.compact';       Kind = 'layout' },
    @{ Id = 'omega9.nord';          Kind = 'theme' }
)

$configDir = if ($env:YASB_CONFIG_HOME) { $env:YASB_CONFIG_HOME } else { Join-Path $env:USERPROFILE '.config\yasb' }

function Remove-ToRecycleBin([string]$path) {
    [Microsoft.VisualBasic.FileIO.FileSystem]::DeleteDirectory(
        $path,
        [Microsoft.VisualBasic.FileIO.UIOption]::OnlyErrorDialogs,
        [Microsoft.VisualBasic.FileIO.RecycleOption]::SendToRecycleBin)
}

$removed = 0
$skipped = 0
$failed = 0

foreach ($addon in $addons) {
    $sub = switch ($addon.Kind) { 'widget' { 'widgets' } 'layout' { 'layouts' } 'theme' { 'themes' } }
    $target = Join-Path (Join-Path $configDir $sub) $addon.Id
    if (-not (Test-Path -LiteralPath $target -PathType Container)) {
        $skipped++
        continue
    }
    $manifestPath = Join-Path $target 'manifest.json'
    $matched = $false
    if (Test-Path -LiteralPath $manifestPath -PathType Leaf) {
        try {
            $data = Get-Content -LiteralPath $manifestPath -Raw | ConvertFrom-Json
            if ($data.id -eq $addon.Id) { $matched = $true }
        } catch { }
    }
    if (-not $matched) {
        Write-Host ("skip    {0} (no matching manifest.json: {1})" -f $addon.Id, $target)
        $skipped++
        continue
    }
    try {
        Remove-ToRecycleBin $target
        Write-Host ("removed {0} (Recycle Bin)" -f $addon.Id)
        $removed++
    } catch {
        Write-Host ("FAILED  {0}: {1}" -f $addon.Id, $_.Exception.Message)
        $failed++
    }
    if ($env:LOCALAPPDATA) {
        $dataDir = Join-Path (Join-Path $env:LOCALAPPDATA 'YASB\data') $addon.Id
        if (Test-Path -LiteralPath $dataDir -PathType Container) {
            try { Remove-ToRecycleBin $dataDir; Write-Host ("removed data {0}" -f $addon.Id) } catch { }
        }
    }
}

Write-Host ''
Write-Host ("Done. removed: {0}, skipped: {1}, failed: {2}" -f $removed, $skipped, $failed)
Write-Host 'config.yaml was not changed: remove the omega9.* widget ids from it yourself.'
return
