extends SceneTree
var failures:=0
func check(ok: bool,title: String):
 if not ok:
  failures+=1
  printerr("FAIL: "+title)
func _init():call_deferred("checks")
func checks():
 var music=load("res://scripts/prematch_music.gd").new()
 get_root().add_child(music)
 music.set_process(false)
 if not music.available():check(not music.start_once(),"absent clip stays silent without failing")
 var sample=AudioStreamSample.new()
 sample.mix_rate=22050
 sample.format=AudioStreamSample.FORMAT_8_BITS
 sample.loop_mode=AudioStreamSample.LOOP_FORWARD
 sample.loop_end=22050
 var bytes=PoolByteArray()
 bytes.resize(22050)
 sample.data=bytes
 check(music.start_once(sample),"supplied clip starts")
 music._process(0.4)
 check(music.active and abs(music.player.volume_db+12)<0.1,"fade-in reaches music mix level")
 music.set_suspended(true)
 var elapsed: float=music.elapsed
 music._process(4.0)
 check(music.elapsed==elapsed and music.player.stream_paused,"focus pause freezes clip duration")
 music.set_suspended(false)
 music.set_muted(true)
 music._process(1.0)
 check(music.player.volume_db==-80,"sound setting mutes pregame music")
 music.set_muted(false)
 music._process(10.0)
 check(music.active and abs(music.player.volume_db+12)<0.1,"menu music stays at mix level")
 music._process(1.0)
 check(music.active and music.player.playing,"menu music continues after twelve seconds")
 music.stop()
 check(not music.active and not music.player.playing,"explicit stop ends music")
 check(not music.start_once(sample),"menu navigation cannot repeatedly restart music")
 music.free()
 var bundled=load("res://scripts/prematch_music.gd").new()
 get_root().add_child(bundled)
 bundled.set_process(false)
 check(bundled.available() and bundled.start_once(),"selected music is imported and playable")
 check(bundled.player.stream is AudioStreamOGGVorbis,"selected clip uses imported OGG stream")
 check(bundled.player.stream.loop,"bundled menu music loops until Play")
 check(abs(bundled.player.stream.get_length()-12.0)<0.1,"bundled excerpt is twelve seconds")
 bundled.free()
 var club=get_root().get_node("Club")
 var previous_profile: Dictionary=club.profile.duplicate(true)
 var previous_path: String=club.save_path
 club.profile=club.defaults()
 club.profile.name="Music United"
 club.save_path="D:/football-club-2026/Logs/test-music-home.json"
 var home=load("res://scenes/home.tscn").instance()
 get_root().add_child(home)
 check(home.prematch_music.active and home.music_skip.visible,"real Home starts clip with Skip")
 home._notification(MainLoop.NOTIFICATION_WM_FOCUS_OUT)
 check(home.prematch_music.suspended,"Home focus loss suspends music")
 home._notification(MainLoop.NOTIFICATION_WM_FOCUS_IN)
 home.toggle_setting("sound")
 check(home.prematch_music.muted,"existing Sound control mutes Home music")
 home.show_home()
 home.skip_music()
 check(not home.prematch_music.active and not home.music_skip.visible,"Home Skip stops music")
 home.show_home()
 check(not home.prematch_music.active,"menu navigation does not replay skipped music")
 var other=load("res://scenes/home.tscn").instance()
 get_root().add_child(other)
 check(other.prematch_music.active,"fresh Home has music")
 other.play_now()
 check(not other.prematch_music.active and other.page=="loading","Play stops music before loading")
 other.free()
 home.free()
 club.profile=previous_profile
 club.save_path=previous_path
 if failures==0:print("PREMATCH_MUSIC_PASS")
 quit(failures)