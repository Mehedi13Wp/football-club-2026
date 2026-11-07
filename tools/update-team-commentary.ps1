# Original offline synthetic preview lines; English voice installed in Windows.
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Speech
$voice = New-Object System.Speech.Synthesis.SpeechSynthesizer
$voice.Rate = 0
$format = New-Object System.Speech.AudioFormat.SpeechAudioFormatInfo(16000,[System.Speech.AudioFormat.AudioBitsPerSample]::Sixteen,[System.Speech.AudioFormat.AudioChannel]::Mono)
$lines = @{ kickoff='Welcome to the match. Blue against Black. And we are underway.'; shot_red='Black are going for goal!'; goal_red='Goal for Black! They have found the net!'; win_red='Black take the victory today.' }
$root = Split-Path $PSScriptRoot -Parent
try {
 foreach ($key in $lines.Keys) {
  $voice.SetOutputToWaveFile((Join-Path $root ('assets/audio/commentary/'+$key+'.wav')),$format)
  $voice.Speak($lines[$key])
  $voice.SetOutputToNull()
 }
} finally { $voice.Dispose() }
