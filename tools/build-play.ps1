param([string]$GodotPath='D:\Godot\3.6.3\Godot_v3.6.3-stable_win64.exe', [string]$PythonPath="$env:LOCALAPPDATA\Programs\Python\Python313\python.exe")
$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot -Parent
$env:JAVA_HOME='D:\Godot\AndroidTools\jdk17'
$env:PATH="$env:JAVA_HOME\bin;$env:PATH"
$env:GRADLE_USER_HOME='D:\DevCaches\Gradle'
$env:ANDROID_USER_HOME='D:\DevCaches\Gradle\android'
$env:TEMP='D:\Godot\AndroidTools\temp'
$env:TMP=$env:TEMP
$preset=Get-Content (Join-Path $root 'export_presets.cfg') -Raw
$play=$preset.Substring($preset.IndexOf('[preset.1]'))
$version=[regex]::Match($play,'version/name="([^"]+)"').Groups[1].Value
if (!$version) { throw 'Google Play version missing' }
$minimumSdk=[regex]::Match($play,'custom_build/min_sdk="([0-9]+)"').Groups[1].Value
if (!$minimumSdk -or [int]$minimumSdk -lt 24) { throw 'Google Play automatic protection requires an explicit minimum SDK of at least24 in the Play export preset.' }

$relativeOutput=[regex]::Match($play,'export_path="([^"]+)"').Groups[1].Value
if (!$relativeOutput -or [IO.Path]::GetExtension($relativeOutput) -ne '.aab') { throw 'Google Play AAB output path missing.' }
$out=Join-Path $root $relativeOutput
$start=Get-Date
$p=Start-Process -FilePath $GodotPath -ArgumentList @('--path',('"{0}"' -f $root),'--video-driver','GLES2','--no-window','--export','"Google Play"',('"{0}"' -f $out)) -PassThru -Wait -WindowStyle Hidden -RedirectStandardOutput "$root\Logs\play-export.log" -RedirectStandardError "$root\Logs\play-export-errors.log"
if ($p.ExitCode -ne 0 -or !(Test-Path $out) -or (Get-Item $out).LastWriteTime -lt $start) { throw 'Play export failed; see Logs/play-export*.log' }
$errors=Get-Content -LiteralPath "$root\Logs\play-export-errors.log" -Raw
if ($errors -match 'SCRIPT ERROR:|(^|\s)ERROR:') { throw 'Engine export errors; inspect play-export-errors.log' }
$key='D:\Godot\AndroidTools\keys\agentic-football-upload.jks'
$secret='D:\Godot\AndroidTools\keys\agentic-football-upload.password'
if (!(Test-Path $key)) {
    if (Test-Path $secret) { throw 'Orphan password file: inspect before creating a new upload key.' }
    $bytes=New-Object byte[] 32
    [Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($bytes)
    [IO.File]::WriteAllText($secret,[Convert]::ToBase64String($bytes))
    $env:AGENTIC_UPLOAD_PASSWORD=[IO.File]::ReadAllText($secret)
    & "$env:JAVA_HOME\bin\keytool.exe" -genkeypair -keystore $key -storetype JKS -alias upload -keyalg RSA -keysize 3072 -validity 10000 -dname 'CN=Agentic Football Upload, OU=Mobile, O=Agentic Football' -storepass:env AGENTIC_UPLOAD_PASSWORD -keypass:env AGENTIC_UPLOAD_PASSWORD
    if ($LASTEXITCODE -ne 0) { throw 'Upload key creation failed' }
}
try {
    $env:AGENTIC_UPLOAD_PASSWORD=[IO.File]::ReadAllText($secret)
    & "$env:JAVA_HOME\bin\jarsigner.exe" -keystore $key -storepass:env AGENTIC_UPLOAD_PASSWORD -keypass:env AGENTIC_UPLOAD_PASSWORD -sigalg SHA256withRSA -digestalg SHA-256 $out upload
    if ($LASTEXITCODE -ne 0) { throw 'AAB signing failed' }
    & "$env:JAVA_HOME\bin\jarsigner.exe" -verify $out
    if ($LASTEXITCODE -ne 0) { throw 'AAB verification failed' }
} finally { Remove-Item Env:\AGENTIC_UPLOAD_PASSWORD -ErrorAction SilentlyContinue }
$bundletool=Join-Path $root 'tools/downloads/bundletool.jar'
if (!(Test-Path -LiteralPath $bundletool)) { throw 'Install official google/bundletool as tools/downloads/bundletool.jar before final validation.' }
& "$env:JAVA_HOME\bin\java.exe" -jar $bundletool validate "--bundle=$out" > "$root\Logs\play-bundle-validation.log" 2>&1
if ($LASTEXITCODE -ne 0) { throw 'Bundletool validation failed; see Logs/play-bundle-validation.log.' }
& "$env:JAVA_HOME\bin\java.exe" -jar $bundletool dump manifest "--bundle=$out" --module=base > "$root\Logs\play-release-manifest.xml"
if ($LASTEXITCODE -ne 0) { throw 'Release manifest extraction failed.' }
& $PythonPath (Join-Path $PSScriptRoot 'check-play-bundle.py') $out --manifest "$root\Logs\play-release-manifest.xml"
if ($LASTEXITCODE -ne 0) { throw 'Release bundle checks failed.' }
Get-FileHash $out
Write-Output "Signed Play bundle ready: $out"
