param([ValidateSet('main','navigation','corridor')][string]$Mode = 'main')
$ErrorActionPreference = 'Stop'
$gameExe = $env:GODOT_EXE
if (-not $gameExe) {
    foreach ($name in @('godot', 'godot4')) {
        $candidate = Get-Command $name -CommandType Application -ErrorAction SilentlyContinue
        if ($candidate) { $gameExe = $candidate.Source; break }
    }
}
if (-not $gameExe -and $env:LOCALAPPDATA) {
    $packages = Join-Path $env:LOCALAPPDATA 'Microsoft/WinGet/Packages'
    if (Test-Path -LiteralPath $packages) {
        $candidate = Get-ChildItem -Path "$packages/GodotEngine.GodotEngine_*" -Filter 'Godot_v*_win64.exe' -Recurse -File -ErrorAction SilentlyContinue | Sort-Object FullName -Descending | Select-Object -First 1
        if ($candidate) { $gameExe = $candidate.FullName }
    }
}
if (-not $gameExe -or -not (Test-Path -LiteralPath $gameExe)) {
    Write-Host 'Install Godot 4.7.2 standard, add godot to PATH, or set GODOT_EXE to its executable.'
    Write-Host 'Alternatively import project.godot directly in the Godot editor.'
    exit 1
}
$gameArgs = @('--path', $PSScriptRoot)
if ($Mode -eq 'navigation') { $gameArgs += @('--', '--navigation') }
if ($Mode -eq 'corridor') { $gameArgs += 'res://corridor.tscn' }
& $gameExe @gameArgs
exit $LASTEXITCODE
