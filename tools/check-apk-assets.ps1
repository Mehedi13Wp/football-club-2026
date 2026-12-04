param([Parameter(Mandatory=$true)][string]$ApkPath)
$ErrorActionPreference='Stop'
# Windows PowerShell 5.1 does not load ZipFile's assembly automatically.
if (-not ('System.IO.Compression.ZipFile' -as [type])) {
    Add-Type -AssemblyName System.IO.Compression.FileSystem
}
$archive=[System.IO.Compression.ZipFile]::OpenRead($ApkPath)
try {
    $required=@('assets/players/adult/athlete.glb.import','assets/players/adult/athlete-mobile.glb.import','assets/players/jersey-numbers.png.import','assets/audio/music/prematch.ogg.import')
    foreach ($resource in $required) {
        $entry=$archive.GetEntry('assets/'+$resource)
        if (!$entry) { throw ('Missing required APK resource: '+$resource) }
        $reader=[IO.StreamReader]::new($entry.Open())
        try { $metadata=$reader.ReadToEnd() } finally { $reader.Dispose() }
        $mapping=[regex]::Match($metadata,'(?m)^path="res://([^\r\n"]+)"')
        if (!$mapping.Success -or !$archive.GetEntry('assets/'+$mapping.Groups[1].Value)) { throw ('Missing imported payload for APK resource: '+$resource) }
    }
    if (!$archive.GetEntry('assets/assets/players/athlete_kit.shader')) { throw 'Missing player kit shader' }
    Write-Output 'APK required player and music resources verified.'
} finally { $archive.Dispose() }