extends SceneTree
var failures:=0
func check(ok: bool,title: String):
 if not ok:
  failures+=1
  printerr("FAIL: "+title)
func _init():call_deferred("checks")
func checks():
 var store=load("res://scripts/club_store.gd").new()
 store.profile=store.defaults()
 store.save_path="D:/football-club-2026/Logs/test-coins.json"
 check(store.profile.coins==2000000,"first club gets 2M")
 store.create_club("Coin United",0,0)
 check(not store.coin_request_status(2000000000).eligible,"2M balance cannot request")
 store.begin_match("quick",1)
 store.finish_match([2,0])
 store.finish_match([2,0])
 check(store.profile.coins==3000000,"win adds 1M exactly once")
 store.begin_match("quick",1)
 store.finish_match([0,1])
 check(store.profile.coins==2000000,"loss subtracts 1M")
 store.begin_match("quick",1)
 store.finish_match([1,1])
 check(store.profile.coins==2000000,"draw preserves coins")
 store.start_cup()
 store.begin_match("cup",store.opponent("cup"))
 store.finish_match([1,1])
 check(store.profile.coins==2000000,"tied cup waits for shootout before coin settlement")
 store.last_result.penalties=true
 store.commit_result(true)
 store.commit_result(true)
 check(store.profile.coins==3000000,"shootout win credits coins exactly once")
 store.profile.coins=400000
 store.begin_match("quick",1)
 store.finish_match([0,1])
 check(store.profile.coins==0,"loss cannot create negative balance")
 var now:=2000000000
 for i in range(3):
  store.profile.coins=0
  check(store.request_coins(now+i*100).ok,"each eligible request awards 2M")
  check(store.profile.coins==2000000,"claim amount 2M")
  check(not store.request_coins(now+i*100).ok,"claim cannot repeat with 2M balance")
 store.profile.coins=0
 check(not store.request_coins(now+500).ok,"fourth claim blocked within 24 hours")
 store.save()
 store.load_profile()
 check(store.coin_request_status(now+500).used==3,"claim history persists")
 check(not store.request_coins(now-100).ok,"clock rollback does not restore requests")
 check(store.request_coins(now+86400).ok,"oldest claim expires after 24 hours")
 store.profile.coins=1200000
 store.create_club("Renamed Club",2,1)
 check(store.profile.coins==1200000,"rename preserves spent balance without another starter grant")
 # Migrate an existing club without losing its name or progress.
 var old=store.defaults()
 old.erase("coins")
 old.erase("coin_claims")
 old.erase("coin_clock")
 old.erase("economy_version")
 old.name="Existing Club"
 old.played=8
 var file=File.new()
 file.open(store.save_path,File.WRITE)
 file.store_string(to_json(old))
 file.close()
 store.load_profile()
 check(store.profile.coins==2000000 and store.profile.played==8,"old club migrated with one 2M grant")
 store.profile.coins=1000000
 store.save()
 store.load_profile()
 check(store.profile.coins==1000000,"reload does not regrant starter coins")
 store.free()
 if failures==0:print("COIN_ECONOMY_PASS")
 quit(failures)
