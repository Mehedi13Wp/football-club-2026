param([string]$GodotPath = 'D:\Godot\3.6.3\Godot_v3.6.3-stable_win64.exe', [switch]$IncludeSimulation, [string[]]$Only = @())
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$logs = Join-Path $root ('Logs\motion-tests-' + (Get-Date -Format 'yyyyMMdd-HHmmss'))
New-Item -ItemType Directory -Force -Path $logs | Out-Null
$checks = @(
    @{ Script = 'match_leave_test.gd'; Marker = 'MATCH_LEAVE_PASS' },
    @{ Script = 'possession_camera_test.gd'; Marker = 'POSSESSION_CAMERA_PASS' },
    @{ Script = 'gameplay_test.gd'; Marker = 'ELEVEN_V_ELEVEN_CHECKS_PASS' },
    @{ Script = 'broadcast_possession_test.gd'; Marker = 'BROADCAST_POSSESSION_PASS' },
    @{ Script = 'ai_comfort_test.gd'; Marker = 'AI_COMFORT_PASS' },
    @{ Script = 'presentation_audio_test.gd'; Marker = 'PRESENTATION_AUDIO_PASS' },
    @{ Script = 'prematch_music_test.gd'; Marker = 'PREMATCH_MUSIC_PASS' },
    @{ Script = 'practice_test.gd'; Marker = 'PLAYER_LAB_PASS' },
    @{ Script = 'replay_test.gd'; Marker = 'GOAL_REPLAY_PASS' },
    @{ Script = 'team_shape_test.gd'; Marker = 'TEAM_SHAPE_GAIT_PASS' },
    @{ Script = 'live_spacing_test.gd'; Marker = 'LIVE_SPACING_PASS' },
    @{ Script = 'intro_stadium_test.gd'; Marker = 'INTRO_STADIUM_PASS' },
    @{ Script = 'commentary_build_test.gd'; Marker = 'COMMENTARY_BUILD_PASS' },
    @{ Script = 'natural_motion_test.gd'; Marker = 'NATURAL_MOTION_PASS' },
    @{ Script = 'player_art_test.gd'; Marker = 'PLAYER_ART_PASS' },
    @{ Script = 'arm_posture_test.gd'; Marker = 'ARM_POSTURE_PASS' },
    @{ Script = 'keeper_motion_test.gd'; Marker = 'KEEPER_MOTION_PASS' },
    @{ Script = 'keeper_hands_test.gd'; Marker = 'KEEPER_HANDS_PASS' },
    @{ Script = 'keeper_one_v_one_test.gd'; Marker = 'KEEPER_ONE_V_ONE_PASS' },
    @{ Script = 'restarts_power_test.gd'; Marker = 'RESTARTS_POWER_PASS' },
    @{ Script = 'club_flow_test.gd'; Marker = 'CLUB_FLOW_PASS' },
    @{ Script = 'coin_economy_test.gd'; Marker = 'COIN_ECONOMY_PASS' },
    @{ Script = 'club_match_test.gd'; Marker = 'CLUB_MATCH_PASS' }
)
if ($IncludeSimulation) { $checks += @{ Script = 'simulation_test.gd'; Marker = 'LIVE_MATCH_PASS' } }
if ($Only.Count -gt 0) { $checks = @($checks | Where-Object { $Only -contains $_.Script }) }
foreach ($check in $checks) {
    $stdout = Join-Path $logs ($check.Script + '.stdout.log')
    $stderr = Join-Path $logs ($check.Script + '.stderr.log')
    [System.IO.File]::WriteAllText($stdout, '')
    [System.IO.File]::WriteAllText($stderr, '')
    $arguments = @('--path', ('"{0}"' -f $root), '--video-driver', 'GLES2', '--no-window', '--disable-render-loop', '--script', ('res://tests/' + $check.Script))
    $process = Start-Process -FilePath $GodotPath -ArgumentList $arguments -PassThru -WindowStyle Hidden -RedirectStandardOutput $stdout -RedirectStandardError $stderr
    if (!$process.WaitForExit(120000)) {
        $process.Kill()
        throw ("Godot timed out in " + $check.Script + "; see its stdout/stderr logs.")
    }
    $process.WaitForExit()
    $output = Get-Content -LiteralPath $stdout -Raw
    $errors = Get-Content -LiteralPath $stderr -Raw
    if ($process.ExitCode -ne 0 -or $output -notmatch [regex]::Escape($check.Marker) -or ($output + $errors) -match 'SCRIPT ERROR:|(^|\s)ERROR:') {
        throw ("Check failed: " + $check.Script + "`n" + $output + "`n" + $errors)
    }
    Write-Output ('PASS: ' + $check.Script)
}
