extends Node
var voice: AudioStreamPlayer
var crowd: AudioStreamPlayer
var cheer: AudioStreamPlayer
var effects: AudioStreamPlayer
var pending := []
var history := []
var caption := ""
var muted := false
var suspended := false
var last_cue := -100.0
var elapsed := 0.0
var current_priority := 0
var lines := {
	"kickoff": "Welcome to the match. Blue against Black. And we're underway.",
	"pass_blue": "Blue move the ball forward.",
	"pass_blue_2": "A neat pass from Blue.",
	"shot_blue": "Blue with a chance. He shoots!",
	"shot_red": "Black are going for goal!",
	"goal_blue": "Goal for Blue! A tremendous finish!",
	"goal_red": "Goal for Black! They have found the net!",
	"keeper": "The goalkeeper gets there and clears.",
	"out": "The ball is out of play. We restart from the centre.",
	"minute_one": "One minute played.",
	"minute_two": "Two minutes gone.",
	"thirty_left": "Thirty seconds remain. This is the final stretch.",
	"goalless": "Still goalless here.",
	"full_time": "And there is the final whistle.",
	"win_blue": "Blue take the victory today.",
	"win_red": "Black take the victory today.",
	"draw": "The teams finish level."
}
var clips := {}

func _ready():
	voice = AudioStreamPlayer.new()
	crowd = AudioStreamPlayer.new()
	cheer = AudioStreamPlayer.new()
	effects = AudioStreamPlayer.new()
	for channel in [voice, crowd, cheer, effects]:
		add_child(channel)
	for name in lines:
		clips[name] = load("res://assets/audio/commentary/%s.wav" % name)
	clips["goal_blue"] = load("res://assets/audio/announcer/goal.wav")
	clips["goal_red"] = clips["goal_blue"]
	lines["goal_blue"] = "Goal!"
	lines["goal_red"] = "Goal!"
	crowd.stream = load("res://assets/audio/effects/stadium.mp3")
	crowd.stream.loop = true
	cheer.stream = load("res://assets/audio/effects/cheer.mp3")
	voice.volume_db = -2
	crowd.volume_db = -23
	cheer.volume_db = -9
	effects.volume_db = -8
	voice.connect("finished", self, "_voice_finished")

func _process(delta):
	if suspended:
		return
	elapsed += delta
	crowd.volume_db = -80 if muted else (-29 if voice.playing else -23)

func cue(name: String, priority := 0):
	if Club.profile.get("name","")!="":
		if not Club.profile.commentary:return
		# Existing recordings name kit colours; avoid incorrect colour calls for custom kits.
		if Club.profile.kit!=0 and name in ["kickoff","pass_blue","pass_blue_2","shot_blue","win_blue"]:return
	# Out-of-play recording describes the old centre reset, not actual restarts.
	if name=="out":return
	if not clips.has(name):
		return
	if priority < 2 and (voice.playing or elapsed - last_cue < 3.0):
		return
	if voice.playing and priority < current_priority:
		if pending.size() < 2:
			pending.append({"name": name, "time": elapsed, "priority": priority})
		return
	if priority >= 2:
		voice.stop()
		pending.clear()
	_play(name, priority)

func _play(name: String, priority := 0):
	if Club.profile.get("name","")!="":
		if not Club.profile.commentary:return
		if Club.profile.kit!=0 and name in ["kickoff","pass_blue","pass_blue_2","shot_blue","win_blue"]:return
	current_priority = priority
	history.append(name)
	if history.size() > 128:
		history.pop_front()
	voice.stream = clips[name]
	caption = lines[name]
	last_cue = elapsed
	voice.play()

func _voice_finished():
	caption = ""
	while not pending.empty():
		var entry = pending.pop_front()
		if elapsed - entry.time < 6 or entry.priority >= 3:
			_play(entry.name, entry.priority)
			return

func restart(play_kickoff := true):
	voice.stop()
	cheer.stop()
	effects.stop()
	pending.clear()
	history.clear()
	caption = ""
	elapsed = 0
	last_cue = -100
	set_suspended(false)
	if not crowd.playing:
		crowd.play()
	if play_kickoff:
		fx("whistle")
		cue("kickoff", 3)

func goal(side: int):
	cheer.play()
	cue("goal_blue" if side == 0 else "goal_red", 3)

func finish(scores: Array):
	fx("whistle")
	cue("full_time", 3)
	var result := "win_blue" if scores[0] > scores[1] else ("win_red" if scores[1] > scores[0] else "draw")
	pending.append({"name": result, "time": elapsed, "priority": 3})

func fx(name: String):
	effects.stream = load("res://assets/audio/effects/%s.wav" % name)
	effects.play()

func set_suspended(value: bool):
	suspended = value
	for channel in [voice, crowd, cheer, effects]:
		channel.stream_paused = value

func toggle_mute():
	muted = not muted
	voice.volume_db = -80 if muted else -2
	cheer.volume_db = -80 if muted else -9
	effects.volume_db = -80 if muted else -8
	crowd.volume_db = -80 if muted else -23


