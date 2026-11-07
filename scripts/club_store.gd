extends Node
const CLUBS=["Your Club","Harbor Athletic","Metro Rovers","Summit United","Coastal FC","River City","Northstar FC","Valley Rangers"]
const KITS=[Color(0.12,0.5,1),Color(0.12,0.7,0.4),Color(0.95,0.42,0.12),Color(0.8,0.22,0.4)]
var profile:={}
var active:={}
var last_result:={}
var save_error:=""
var save_path:="user://club.json"
func defaults() -> Dictionary:
 return {"version":1,"name":"","kit":0,"badge":0,"sound":true,"commentary":true,"difficulty":1,"quick_opponent":1,"league":{},"cup":{},"played":0,"wins":0,"coins":2000000,"coin_claims":[],"coin_clock":0,"economy_version":1}
func _ready():
 if OS.get_name()=="Windows":save_path="D:/football-club-2026/Saves/club.json"
 load_profile()
func load_profile():
 profile=defaults()
 var file=File.new()
 for path in [save_path,save_path+".bak"]:
  if file.open(path,File.READ)!=OK:continue
  var data=parse_json(file.get_as_text())
  file.close()
  if typeof(data)!=TYPE_DICTIONARY or data.get("version",0)!=1:continue
  for key in profile:
   if data.has(key) and typeof(data[key])==typeof(profile[key]):profile[key]=data[key]
  # JSON numbers are floats; accept numeric profile values explicitly.
  for key in ["kit","badge","difficulty","quick_opponent","played","wins"]:profile[key]=int(clamp(float(data.get(key,profile[key])),0,99999))
  profile.kit=int(clamp(profile.kit,0,3))
  profile.badge=int(clamp(profile.badge,0,2))
  profile.difficulty=int(clamp(profile.difficulty,0,2))
  profile.quick_opponent=int(clamp(profile.quick_opponent,1,7))
  profile.name=clean_name(str(profile.name))
  profile.coins=int(max(0,float(data.get("coins",2000000))))
  profile.coin_clock=int(max(0,float(data.get("coin_clock",0))))
  profile.economy_version=1
  var claims:=[]
  for value in profile.coin_claims:
   if typeof(value) in [TYPE_INT,TYPE_REAL] and value>=0:claims.append(int(value))
  profile.coin_claims=claims
  if not data.has("economy_version"):save()
  return
func clean_name(value: String) -> String:
 return value.replace("\n"," ").replace("\r"," ").replace("\t"," ").strip_edges().substr(0,22)
func save() -> bool:
 save_error=""
 var directory=Directory.new()
 directory.make_dir_recursive(save_path.get_base_dir())
 var file=File.new()
 if file.open(save_path+".tmp",File.WRITE)!=OK:
  save_error="Could not save. Your current progress is still open."
  return false
 file.store_string(to_json(profile))
 file.close()
 if directory.file_exists(save_path):
  if directory.file_exists(save_path+".bak"):directory.remove(save_path+".bak")
  if directory.rename(save_path,save_path+".bak")!=OK:
   save_error="Could not back up club save."
   return false
 if directory.rename(save_path+".tmp",save_path)!=OK:
  save_error="Could not finish saving."
  return false
 return true
func name_for(index: int) -> String:
 return profile.name if index==0 and profile.name!="" else CLUBS[index]
func create_club(value: String,kit: int,badge: int) -> bool:
 var title=clean_name(value)
 if title.length()<2:
  save_error="Use a club name with 2 to 22 characters."
  return false
 profile.name=title
 profile.kit=kit
 profile.badge=badge
 return save()
func start_league():
 var order=[0,1,2,3,4,5,6,7]
 var rounds=[]
 for r in range(7):
  var fixtures=[]
  for i in range(4):fixtures.append([order[i],order[7-i]])
  rounds.append(fixtures)
  order.insert(1,order.pop_back())
 var rows=[]
 for i in range(8):rows.append({"id":i,"p":0,"w":0,"d":0,"l":0,"gf":0,"ga":0,"pts":0})
 profile.league={"round":0,"rounds":rounds,"table":rows,"results":[]}
 save()
func start_cup():
 profile.cup={"stage":0,"teams":[0,1,2,3,4,5,6,7],"results":[],"eliminated":false,"champion":-1}
 save()
func opponent(mode: String) -> int:
 if mode=="league":
  var league: Dictionary=profile.league
  if league.empty() or league.round>=7:return -1
  for pair in league.rounds[int(league.round)]:
   if int(pair[0])==0:return int(pair[1])
   if int(pair[1])==0:return int(pair[0])
 if mode=="cup":
  var cup: Dictionary=profile.cup
  if cup.empty() or cup.eliminated or cup.champion>=0:return -1
  var index: int=cup.teams.find(0)
  if index>=0:return int(cup.teams[index+1 if index%2==0 else index-1])
 return -1
func begin_match(mode: String,rival: int):
 active={"mode":mode,"opponent":rival,"done":false}
 last_result={}
func abandon_match() -> Dictionary:
 if active.empty() or active.get("done",false) or not active.get("mode","") in ["quick","league","cup"]:
  return {"ok":true,"charged":0}
 var previous: Dictionary=profile.duplicate(true)
 var balance: int=profile.coins
 profile.coins=max(0,balance-1000000)
 if not save():
  profile=previous
  return {"ok":false,"charged":0,"message":save_error}
 active.done=true
 active.abandoned=true
 return {"ok":true,"charged":balance-profile.coins}
func apply_result(rows: Array,a: int,b: int,ga: int,gb: int):
 for pair in [[a,ga,gb],[b,gb,ga]]:
  var row: Dictionary=rows[int(pair[0])]
  row.p+=1
  row.gf+=pair[1]
  row.ga+=pair[2]
  if pair[1]>pair[2]:
   row.w+=1
   row.pts+=3
  elif pair[1]==pair[2]:
   row.d+=1
   row.pts+=1
  else:row.l+=1
func finish_match(goals: Array):
 if active.empty() or active.done:return
 active.done=true
 last_result={"mode":active.mode,"opponent":active.opponent,"score":goals.duplicate(),"penalties":false}
 if active.mode=="cup" and goals[0]==goals[1]:
  # Persist pending shootout so closing the app cannot erase a tied cup result.
  profile.cup.pending=last_result.duplicate(true)
  save()
  return
 commit_result(goals[0]>goals[1])
func commit_result(user_won: bool):
 if last_result.get("committed",false):return
 last_result.committed=true
 var mode: String=last_result.mode
 profile.played+=1
 if user_won:profile.wins+=1
 var previous_coins: int=profile.coins
 var lost: bool=not user_won and (last_result.score[0]<last_result.score[1] or mode=="cup")
 profile.coins=max(0,profile.coins+(1000000 if user_won else (-1000000 if lost else 0)))
 last_result.coin_delta=profile.coins-previous_coins
 last_result.balance=profile.coins
 var rng:=RandomNumberGenerator.new()
 rng.randomize()
 if mode=="league":
  var league: Dictionary=profile.league
  var results=[]
  for pair in league.rounds[int(league.round)]:
   var ga:=rng.randi_range(0,3)
   var gb:=rng.randi_range(0,3)
   if int(pair[0])==0:
    ga=last_result.score[0]
    gb=last_result.score[1]
   elif int(pair[1])==0:
    gb=last_result.score[0]
    ga=last_result.score[1]
   apply_result(league.table,int(pair[0]),int(pair[1]),ga,gb)
   results.append([pair[0],pair[1],ga,gb])
  league.results.append(results)
  league.round+=1
 elif mode=="cup":
  var cup: Dictionary=profile.cup
  var winners=[]
  for i in range(0,cup.teams.size(),2):
   var a: int=cup.teams[i]
   var b: int=cup.teams[i+1]
   var winner: int=a if rng.randf()<0.5 else b
   if a==0 or b==0:winner=0 if user_won else int(last_result.opponent)
   winners.append(winner)
  cup.results.append(last_result.duplicate(true))
  cup.teams=winners
  cup.stage+=1
  cup.eliminated=not user_won
  if winners.size()==1:cup.champion=winners[0]
  cup.erase("pending")
 save()
func standings() -> Array:
 var rows: Array=profile.league.table.duplicate(true)
 rows.sort_custom(self,"rank_before")
 return rows
func rank_before(a: Dictionary,b: Dictionary) -> bool:
 if a.pts!=b.pts:return a.pts>b.pts
 if a.gf-a.ga!=b.gf-b.ga:return a.gf-a.ga>b.gf-b.ga
 if a.gf!=b.gf:return a.gf>b.gf
 return a.id<b.id

func coin_text(value: int) -> String:
 if abs(value)>=1000000:
  var display: float=floor(abs(value)/10000.0)/100.0*(-1.0 if value<0 else 1.0)
  var text: String=("%.2f"%display).trim_suffix("0").trim_suffix("0").trim_suffix(".")
  return text+"M"
 if abs(value)>=1000:return "%dK"%int(value/1000)
 return str(value)
func coin_request_status(now: int=-1) -> Dictionary:
 var current: int=max(int(OS.get_unix_time()) if now<0 else now,int(profile.coin_clock))
 var recent:=[]
 for claim in profile.coin_claims:
  if int(claim)>current-86400:recent.append(int(claim))
 recent.sort()
 var wait: int=max(0,int(recent[0])+86400-current) if recent.size()>=3 else 0
 var eligible: bool=profile.coins<2000000 and recent.size()<3
 var reason:="Ready to claim 2M coins."
 if profile.coins>=2000000:reason="Available when your balance is below 2M."
 elif recent.size()>=3:reason="Three requests used. Next claim in %02d:%02d:%02d."%[wait/3600,(wait%3600)/60,wait%60]
 return {"eligible":eligible,"reason":reason,"used":recent.size(),"remaining":max(0,3-recent.size()),"wait":wait,"time":current,"recent":recent}
func request_coins(now: int=-1) -> Dictionary:
 var status:=coin_request_status(now)
 if not status.eligible:return {"ok":false,"message":status.reason}
 var previous: Dictionary=profile.duplicate(true)
 profile.coins+=2000000
 profile.coin_clock=status.time
 profile.coin_claims=status.recent.duplicate()
 profile.coin_claims.append(status.time)
 if not save():
  profile=previous
  return {"ok":false,"message":save_error}
 return {"ok":true,"message":"2M coins added to your club."}
