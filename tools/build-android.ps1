param([string]$GodotPath = 'D:\Godot\3.6.3\Godot_v3.6.3-stable_win64.exe', [string]$ApkName = 'Agenting-Football-debug.apk')
$ErrorActionPreference = 'Stop'
$env:JAVA_HOME = 'D:\Godot\AndroidTools\jdk17'
$env:PATH = (Join-Path $env:JAVA_HOME 'bin') + ';' + $env:PATH
$projectRoot = Split-Path $PSScriptRoot -Parent
if (!(Test-Path -LiteralPath $GodotPath)) { throw 'Godot executable missing. Supply -GodotPath.' }
$logs = Join-Path $projectRoot 'Logs'
$builds = Join-Path $projectRoot 'Builds\Android'
New-Item -ItemType Directory -Force -Path $logs,$builds | Out-Null
$env:TEMP = Join-Path $builds ('temp-' + [guid]::NewGuid().ToString('N'))
$env:TMP = $env:TEMP
New-Item -ItemType Directory -Force -Path $env:TEMP | Out-Null
$started = Get-Date
$apk = Join-Path $builds $ApkName
$arguments = @('--path', ('"{0}"' -f $projectRoot), '--video-driver', 'GLES2', '--no-window', '--export-debug', 'Android', ('"{0}"' -f $apk))
$process = Start-Process -FilePath $GodotPath -ArgumentList $arguments -PassThru -Wait -WindowStyle Hidden -RedirectStandardOutput (Join-Path $logs 'android-export.log') -RedirectStandardError (Join-Path $logs 'android-export-errors.log')
if ($process.ExitCode -ne 0) { throw 'Android export failed. See Logs/android-export-errors.log.' }
$engineErrors = Get-Content -LiteralPath (Join-Path $logs 'android-export-errors.log') -Raw
if ($engineErrors -match 'SCRIPT ERROR:|(^|\s)ERROR:') { throw ('Android export reported an engine error: ' + $engineErrors) }
if (!(Test-Path -LiteralPath $apk) -or (Get-Item -LiteralPath $apk).LastWriteTime -lt $started) { throw 'No fresh APK was generated. Check export templates and local Android editor settings.' }
& (Join-Path $PSScriptRoot 'check-apk-assets.ps1') -ApkPath $apk
Write-Output "APK ready: $apk"


