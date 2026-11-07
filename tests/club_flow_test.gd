extends SceneTree
var failures:=0
func check(ok: bool,title: String):
 if not ok:
  failures+=1
  printerr("FAIL: "+title)
func _init():call_deferred("checks")
func checks():
 var store=load("res://scripts/club_store.gd").new()
 store.save_path="D:/football-club-2026/Logs/test-club-save.json"
 store.profile=store.defaults()
 check(not store.create_club(" ",0,0),"blank names rejected")
 check(store.create_club("  Bengal United  ",2,1),"club creation saves without account")
 store.profile={}
 store.load_profile()
 check(store.profile.name=="Bengal United" and store.profile.kit==2,"name kit and badge survive reload")
 store.start_league()
 var pairs={}
 for round_matches in store.profile.league.rounds:
  var present=[]
  for pair in round_matches:
   present+=pair
   var key="%d-%d"%[min(pair[0],pair[1]),max(pair[0],pair[1])]
   pairs[key]=true
  check(present.size()==8,"eight teams play every round")
 check(pairs.size()==28,"round robin contains all 28 unique fixtures")
 var rivals=[]
 for round_index in range(7):
  var rival: int=store.opponent("league")
  rivals.append(rival)
  store.begin_match("league",rival)
  store.finish_match([3,1])
  store.finish_match([3,1])
 check(store.profile.league.round==7 and store.profile.league.table[0].pts==21,"seven wins score 21 points without duplicate results")
 check(store.standings()[0].id==0 and store.opponent("league")==-1,"league completes with correct champion")
 store.load_profile()
 check(store.profile.league.round==7,"season completion persists across restart")
 store.start_cup()
 for stage in range(3):
  store.begin_match("cup",store.opponent("cup"))
  store.finish_match([2,0])
 check(store.profile.cup.champion==0,"three cup wins reach champion")
 store.start_cup()
 store.begin_match("cup",store.opponent("cup"))
 store.finish_match([1,1])
 check(store.profile.cup.has("pending") and store.profile.cup.stage==0,"cup draw waits for shootout")
 store.load_profile()
 check(store.profile.cup.has("pending"),"pending penalties survive reload")
 store.last_result=store.profile.cup.pending.duplicate(true)
 store.commit_result(false)
 store.commit_result(false)
 check(store.profile.cup.eliminated and store.profile.cup.stage==1,"penalty result advances once and records elimination")
 # Validate on-screen navigation without changing the real club save.
 var global=get_root().get_node("Club")
 var old_profile: Dictionary=global.profile.duplicate(true)
 var old_path: String=global.save_path
 global.profile=store.defaults()
 global.save_path="D:/football-club-2026/Logs/test-ui-save.json"
 var home=load("res://scenes/home.tscn").instance()
 get_root().add_child(home)
 check(home.page=="club","first launch opens club creation")
 home.name_input.text="Bengal United"
 home.save_club()
 check(home.page=="home","successful creation opens home")
 home.show_squad()
 check(home.page=="squad","squad navigation opens existing XI")
 home.show_transfers()
 check(home.page=="transfers","transfer centre available for future players")
 home.show_coins()
 check(home.wallet_claim.disabled,"2M wallet claim button disabled")
 global.profile.coins=1000000
 home.show_coins()
 check(not home.wallet_claim.disabled,"wallet claim available below 2M")
 home.claim_coins()
 check(global.profile.coins==3000000 and home.wallet_claim.disabled,"wallet button credits coins once and locks at threshold")
 home.show_quick()
 check(home.rival_choice.get_item_count()==7,"seven quick-match opponents")
 home.show_settings()
 home.toggle_setting("sound")
 check(not global.profile.sound,"sound setting toggles and saves")
 home.show_league()
 home.new_league()
 check(global.opponent("league")>=1,"league start provides playable fixture")
 home.show_cup()
 home.new_cup()
 check(global.opponent("cup")>=1,"cup start provides playable fixture")
 home.free()
 global.profile=old_profile
 global.save_path=old_path
 global.active={}
 global.last_result={}
 store.free()
 if failures==0:print("CLUB_FLOW_PASS")
 quit(failures)
