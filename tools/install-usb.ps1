param([string]$AdbPath = "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe", [string]$Serial)
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$apk = Join-Path $root 'Builds\Android\Agenting-Football-debug.apk'
if (!(Test-Path -LiteralPath $apk)) { throw 'APK missing. Run tools/build-android.ps1 first.' }
if (!(Test-Path -LiteralPath $AdbPath)) { throw 'ADB missing. Supply -AdbPath.' }
$devices = & $AdbPath devices
if ($LASTEXITCODE -ne 0) { throw 'ADB device detection failed.' }
$ready = @($devices | Where-Object { $_ -match '^\S+\s+device$' } | ForEach-Object { ($_ -split '\s+')[0] })
if (!$Serial) {
    if ($ready.Count -ne 1) { throw 'Connect exactly one authorized USB phone, or supply -Serial. Unlock the phone and accept USB debugging.' }
    $Serial = $ready[0]
}
if ($Serial -notin $ready) { throw 'Selected device is disconnected or unauthorized.' }
& $AdbPath -s $Serial install -r $apk
if ($LASTEXITCODE -ne 0) { throw 'Installation failed. Review the ADB error; existing app data was not removed.' }
$launchOutput = & $AdbPath -s $Serial shell am start -W -n com.agenticfootball.game.dev/com.godot.game.GodotApp
if ($LASTEXITCODE -ne 0 -or ($launchOutput -join ' ') -match 'Error:') { throw ('App launch failed: ' + ($launchOutput -join ' ')) }
Write-Output $launchOutput

