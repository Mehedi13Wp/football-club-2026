extends Control
var page:="home"
var content: Control
var name_input: LineEdit
var kit_choice:=0
var badge_choice:=0
var error_label: Label
var rival_choice: OptionButton
var difficulty_choice: OptionButton
var loader
var load_label: Label
var loading_note: Label
var loading_actual:=0.0
var loading_display:=0.0
var loading_hold:=0.25
var loading_scene
var loading_failed:=false
var penalty_score:=[0,0]
var penalty_kicks:=0
var penalty_message:=""
var penalty_over:=false
var hero: Control
var coin_notice:=""
var wallet_status: Label
var wallet_count: Label
var wallet_claim: Button
var wallet_tick:=-1
var prematch_music: Node
var music_skip: Button
var preview_button: Button
var preview_opening:=false
var home_art: TextureRect
const PRIVACY_URL="https://mehedi13wp.github.io/football-club-2026/privacy-policy.html"
const SUPPORT_URL="https://github.com/Mehedi13Wp/football-club-2026/issues/new"
const INK=Color(0.035,0.035,0.048)
const CARD=Color(0.078,0.078,0.10)
const ACCENT=Color(0.91,0.09,0.19)
func brand_name() -> String:
 return "Agenting Football" if OS.has_feature("development") else str(ProjectSettings.get_setting("application/config/name"))
func brand_initials() -> String:
 return "AF" if OS.has_feature("development") else "FC"
func _ready():
 OS.keep_screen_on=true
 prematch_music=load("res://scripts/prematch_music.gd").new()
 add_child(prematch_music)
 prematch_music.set_muted(not Club.profile.sound)
 prematch_music.start_once()
 kit_choice=Club.profile.kit
 badge_choice=Club.profile.badge
 if Club.profile.name=="":show_club()
 elif Club.profile.cup.has("pending"):
  Club.last_result=Club.profile.cup.pending.duplicate(true)
  start_penalties()
 elif not Club.last_result.empty():show_result()
 else:show_home()
func font(size: int) -> DynamicFont:
 var value=DynamicFont.new()
 value.font_data=load("res://assets/fonts/BarlowCondensed-SemiBold.ttf")
 value.size=size
 return value
func box(color: Color) -> StyleBoxFlat:
 var value=StyleBoxFlat.new()
 value.bg_color=color
 value.corner_radius_top_left=8
 value.corner_radius_top_right=8
 value.corner_radius_bottom_left=8
 value.corner_radius_bottom_right=8
 value.content_margin_left=18
 value.content_margin_right=18
 return value
func label(text: String,pos: Vector2,size:=24,color:=Color.white) -> Label:
 var item=Label.new()
 item.text=text
 item.mouse_filter=Control.MOUSE_FILTER_IGNORE
 item.rect_position=pos
 item.add_font_override("font",font(size))
 item.add_color_override("font_color",color)
 content.add_child(item)
 return item
func button(text: String,rect: Rect2,method: String,args:=[],accent:=false) -> Button:
 var item=Button.new()
 item.text=text
 item.rect_position=rect.position
 item.rect_size=rect.size
 item.focus_mode=Control.FOCUS_NONE
 item.add_font_override("font",font(26))
 var normal=box(ACCENT if accent else CARD)
 normal.border_width_left=1
 normal.border_width_right=1
 normal.border_width_top=1
 normal.border_width_bottom=1
 normal.border_color=Color(1,0.25,0.33) if accent else Color(0.19,0.19,0.23)
 normal.shadow_color=Color(0,0,0,0.24)
 normal.shadow_size=4
 normal.shadow_offset=Vector2(0,3)
 item.add_stylebox_override("normal",normal)
 item.add_stylebox_override("hover",box(ACCENT.lightened(0.12) if accent else Color(0.19,0.10,0.14)))
 item.add_stylebox_override("pressed",box(ACCENT.darkened(0.16) if accent else Color(0.25,0.09,0.13)))
 item.add_stylebox_override("disabled",box(Color(0.07,0.10,0.12)))
 item.add_color_override("font_color_disabled",Color(0.4,0.48,0.52))
 item.add_color_override("font_color",Color.white)
 item.add_color_override("font_color_hover",Color.white)
 item.add_color_override("font_color_pressed",Color.white)
 item.connect("pressed",self,method,args)
 content.add_child(item)
 return item
func base(title: String,subtitle: String,back:=true):
 if is_instance_valid(hero):hero.stop()
 hero=null
 if is_instance_valid(content):
  remove_child(content)
  content.queue_free()
 content=Control.new()
 content.set_anchors_and_margins_preset(Control.PRESET_WIDE)
 add_child(content)
 if page!="home":
  label(brand_initials()+"  /  "+brand_name().to_upper(),Vector2(48,27),24,ACCENT)
  label(title,Vector2(48,95),48)
  label(subtitle,Vector2(50,157),23,Color(0.65,0.75,0.84))
 if back:button("HOME",Rect2(1080,28,150,48),"show_home")
 if page!="home":label("OFFLINE FOOTBALL  /  YOUR CLUB. YOUR MATCH.",Vector2(48,680),18,Color(0.45,0.59,0.67))
 if Club.save_error!="":label(Club.save_error,Vector2(48,640),22,Color(1,0.6,0.45))
 update()
func mode_card(title: String,note: String,index: String,rect: Rect2,method: String):
 button("",rect,method)
 label(index+"  /  MATCHDAY",rect.position+Vector2(18,12),15,Color(0.5,0.63,0.66))
 label(title,rect.position+Vector2(18,32),30)
 label(note,rect.position+Vector2(18,77),18,Color(0.64,0.73,0.76))
func home_panel(rect: Rect2,color: Color):
 var panel=Panel.new()
 panel.rect_position=rect.position
 panel.rect_size=rect.size
 panel.mouse_filter=Control.MOUSE_FILTER_IGNORE
 var style=box(color)
 style.border_width_bottom=1
 style.border_color=Color(0.24,0.15,0.19)
 panel.add_stylebox_override("panel",style)
 content.add_child(panel)
func add_home_icon(parent: Control,glyph: String,position: Vector2,scale:=1.0,tint:=Color.white):
 var icon=load("res://scripts/home_icon.gd").new()
 icon.glyph=glyph
 icon.tint=tint
 icon.rect_position=position
 icon.rect_scale=Vector2.ONE*scale
 parent.add_child(icon)
 return icon
func home_action(text: String,rect: Rect2,method: String,glyph: String,accent:=false) -> Button:
 var item=button(text,rect,method,[],accent)
 item.align=Button.ALIGN_LEFT
 for state in ["normal","hover","pressed","disabled"]:
  var style=item.get_stylebox(state).duplicate()
  style.content_margin_left=68 if glyph!="" else 18
  style.content_margin_right=14
  if not accent and state=="normal":style.bg_color=Color(0.035,0.045,0.06,0.92)
  item.add_stylebox_override(state,style)
 if glyph!="":add_home_icon(item,glyph,Vector2(22,(rect.size.y-28)/2.0),0.9,Color(1,0.82,0.32) if glyph=="coins" else Color.white)
 return item
func home_tile(title: String,note: String,rect: Rect2,method: String,enabled:=true):
 var item=home_action("",rect,method,"")
 item.name="Home"+title.capitalize().replace(" ","")
 item.disabled=not enabled
 label(title,rect.position+Vector2(18,18),30,Color.white if enabled else Color(0.46,0.48,0.54))
 label(note,rect.position+Vector2(18,65),17,Color(0.65,0.7,0.76))
 var glyph={"LEAGUE":"league","CUP":"cup","TRAINING":"training","TRANSFERS":"lock"}[title]
 add_home_icon(item,glyph,Vector2(rect.size.x-82,17),1.9,Color(0.8,0.84,0.9) if enabled else Color(0.3,0.34,0.4))
 if enabled:label(">",rect.position+Vector2(rect.size.x-24,38),30,ACCENT)
func show_home():
 page="home"
 Club.active={}
 Club.last_result={}
 base("","",false)
 home_art=TextureRect.new()
 home_art.name="CinematicHomeArt"
 home_art.texture=load("res://assets/ui/home/cinematic-home-v2.png")
 home_art.expand=true
 home_art.stretch_mode=TextureRect.STRETCH_SCALE
 home_art.rect_size=Vector2(1280,720)
 home_art.mouse_filter=Control.MOUSE_FILTER_IGNORE
 content.add_child(home_art)
 # All labels, balances and touch targets are native UI above the static menu art.
 home_panel(Rect2(0,0,1280,80),Color(0.01,0.02,0.035,0.36))
 label("//",Vector2(44,16),43,ACCENT)
 label(brand_name().to_upper(),Vector2(100,23),32)
 var line=ColorRect.new()
 line.color=ACCENT
 line.rect_position=Vector2(44,74)
 line.rect_size=Vector2(180,3)
 line.mouse_filter=Control.MOUSE_FILTER_IGNORE
 content.add_child(line)
 var coins=home_action(Club.coin_text(Club.profile.coins)+" COINS",Rect2(864,24,198,48),"show_coins","coins")
 coins.name="HomeWallet"
 coins.add_color_override("font_color",Color(1,0.83,0.38))
 home_action("SETTINGS",Rect2(1080,24,156,48),"show_settings","settings").add_font_override("font",font(23))
 label("YOUR CLUB.",Vector2(43,108),65)
 label("YOUR GAME.",Vector2(43,183),65,ACCENT)
 home_panel(Rect2(44,282,502,106),Color(0.02,0.03,0.045,0.91))
 var crest=load("res://scripts/home_crest.gd").new()
 crest.rect_position=Vector2(64,295)
 crest.rect_size=Vector2(78,82)
 crest.kit_color=Club.KITS[Club.profile.kit]
 crest.badge_kind=Club.profile.badge
 content.add_child(crest)
 var club_name=label(Club.profile.name.to_upper(),Vector2(166,297),36)
 club_name.rect_size=Vector2(354,45)
 club_name.clip_text=true
 label("YOUR ELEVEN  /  "+str(Club.profile.played)+" MATCHES  /  "+str(Club.profile.wins)+" WINS",Vector2(168,349),16,Color(0.68,0.72,0.78))
 var play=home_action("PLAY MATCH        >",Rect2(44,404,502,80),"play_now","play",true)
 play.name="HomePlayMatch"
 play.add_font_override("font",font(38))
 var setup=home_action("MATCH SETUP",Rect2(44,494,182,38),"show_quick","")
 setup.add_font_override("font",font(18))
 label("11 v 11   /   3 MINUTES",Vector2(247,502),18,Color(0.78,0.8,0.84))
 for spec in [["MY SQUAD","show_squad","squad"],["EDIT CLUB","show_club","shirt"],["COIN REQUEST","show_coins","coins"]]:
  var index=["MY SQUAD","EDIT CLUB","COIN REQUEST"].find(spec[0])
  var item=home_action(spec[0]+"    >",Rect2(982,123+index*84,254,74),spec[1],spec[2])
  item.add_font_override("font",font(26))
 if preview_available():
  preview_button=home_action("PLAYER PREVIEW",Rect2(982,392,254,50),"open_player_preview","preview")
  preview_button.add_font_override("font",font(22))
 home_tile("LEAGUE","Chase the title",Rect2(44,551,286,104),"show_league")
 home_tile("CUP","Knockout football",Rect2(346,551,286,104),"show_cup")
 home_tile("TRAINING","Find your rhythm",Rect2(648,551,286,104),"start_training")
 home_tile("TRANSFERS","COMING SOON",Rect2(950,551,286,104),"show_transfers",false)
 label("OFFLINE FOOTBALL  /  YOUR CLUB. YOUR MATCH.",Vector2(45,684),17,Color(0.64,0.73,0.8))
 var privacy=home_action("PRIVACY POLICY",Rect2(879,678,182,32),"show_privacy","")
 privacy.add_font_override("font",font(17))
 prematch_music.set_muted(not Club.profile.sound)
 prematch_music.start_once()
 if prematch_music.active:
  music_skip=home_action("SKIP MUSIC",Rect2(1080,678,156,32),"skip_music","")
  music_skip.add_font_override("font",font(17))
func show_privacy():
 page="privacy"
 base("PRIVACY POLICY","Football Club 2026 / offline game")
 var policy=RichTextLabel.new()
 policy.name="PrivacyText"
 policy.rect_position=Vector2(50,205)
 policy.rect_size=Vector2(1180,385)
 policy.add_font_override("normal_font",font(23))
 policy.add_color_override("default_color",Color(0.8,0.85,0.9))
 var file=File.new()
 if file.open("res://assets/legal/privacy-policy.txt",File.READ)==OK:
  policy.text=file.get_as_text()
  file.close()
 else:policy.text="Read the current privacy policy using OPEN ONLINE POLICY below."
 content.add_child(policy)
 button("OPEN ONLINE POLICY",Rect2(48,610,450,54),"open_external",[PRIVACY_URL],true)
 button("CONTACT DEVELOPER",Rect2(520,610,390,54),"open_external",[SUPPORT_URL])
func open_external(url: String):
 OS.shell_open(url)
func preview_available() -> bool:
 return OS.has_feature("development") or OS.has_feature("editor")
func open_player_preview():
 if not preview_available() or preview_opening:return
 preview_opening=true
 prematch_music.stop()
 if is_instance_valid(hero):hero.stop()
 set_process(false)
 get_tree().call_deferred("change_scene","res://scenes/PlayerPreview.tscn")
func skip_music():
 prematch_music.stop()
 if is_instance_valid(music_skip):music_skip.visible=false
func _notification(what):
 if not is_instance_valid(prematch_music):return
 if what==MainLoop.NOTIFICATION_WM_FOCUS_OUT:prematch_music.set_suspended(true)
 elif what==MainLoop.NOTIFICATION_WM_FOCUS_IN:prematch_music.set_suspended(false)
func _exit_tree():
 if is_instance_valid(prematch_music):prematch_music.stop()
func play_now():
 start_match("quick",int(Club.profile.quick_opponent))
func show_coins():
 page="coins"
 base("CLUB WALLET","Earn coins on the pitch. Build your next chapter.")
 label(Club.coin_text(Club.profile.coins),Vector2(50,215),78,Color(1,0.83,0.38))
 label("COINS AVAILABLE",Vector2(55,310),19,Color(0.6,0.72,0.76))
 wallet_count=label("",Vector2(50,365),25,ACCENT)
 wallet_status=label("",Vector2(50,410),22,Color(0.66,0.76,0.8))
 wallet_claim=button("REQUEST 2M COINS",Rect2(48,485,575,78),"claim_coins",[],true)
 label("New club welcome",Vector2(775,245),25)
 label("+2M COINS",Vector2(1030,245),26,Color(1,0.83,0.38))
 label("Win a match",Vector2(775,315),25)
 label("+1M COINS",Vector2(1030,315),26,ACCENT)
 label("Lose a match",Vector2(775,385),25)
 label("-1M COINS",Vector2(1030,385),26,Color(1,0.56,0.44))
 label("Draw",Vector2(775,455),25)
 label("NO CHANGE",Vector2(1030,455),25,Color(0.6,0.72,0.76))
 label("Claim 2M up to 3 times in any 24 hours.\nAvailable only below a 2M balance.",Vector2(50,585),21,Color(0.6,0.72,0.76))
 if coin_notice!="":label(coin_notice,Vector2(775,550),22,ACCENT)
 refresh_wallet()
func refresh_wallet():
 var state:=Club.coin_request_status()
 wallet_count.text="%d / 3 REQUESTS USED IN THE LAST 24 HOURS"%state.used
 wallet_status.text=state.reason
 wallet_claim.disabled=not state.eligible
 wallet_tick=int(OS.get_ticks_msec()/1000)
func claim_coins():
 var result:=Club.request_coins()
 coin_notice=result.message
 show_coins()
func show_transfers():
 page="transfers"
 base("TRANSFER CENTRE","New signings are on the way.")
 label(Club.coin_text(Club.profile.coins)+" COINS",Vector2(50,220),34,Color(1,0.83,0.38))
 label("COMING SOON",Vector2(50,320),43,ACCENT)
 label("Player transfers and purchases will be available here.",Vector2(52,385),26,Color(0.65,0.75,0.8))
 var upcoming=button("BUY PLAYERS  /  COMING SOON",Rect2(50,450,570,70),"show_transfers")
 upcoming.disabled=true
 button("VIEW MY SQUAD",Rect2(50,550,330,65),"show_squad",[],true)
 button("CLUB WALLET",Rect2(400,550,220,65),"show_coins")
func show_squad():
 page="squad"
 base("MY SQUAD","Your starting eleven. Make every position count.")
 var points=[Vector2(365,588),Vector2(160,487),Vector2(295,487),Vector2(435,487),Vector2(570,487),Vector2(235,383),Vector2(365,405),Vector2(495,383),Vector2(200,270),Vector2(365,258),Vector2(530,270)]
 var roles=["GK","LB","CB","CB","RB","CM","CM","CM","LW","ST","RW"]
 for i in range(11):label("#%d  %s"%[i+1,roles[i]],points[i]+Vector2(-25,8),21)
 label("STARTING XI",Vector2(850,240),21,ACCENT)
 label("4 - 3 - 3",Vector2(850,280),54)
 label("11 PLAYERS\n1 GOALKEEPER",Vector2(850,365),28,Color(0.65,0.75,0.8))
 button("TRANSFER CENTRE",Rect2(850,490,350,74),"show_transfers",[],true)
func show_club():
 page="club"
 base("CREATE YOUR CLUB" if Club.profile.name=="" else "MY CLUB","Your name, your colours. No account needed.",Club.profile.name!="")
 label("CLUB NAME",Vector2(50,225),23,ACCENT)
 name_input=LineEdit.new()
 name_input.rect_position=Vector2(48,268)
 name_input.rect_size=Vector2(660,64)
 name_input.max_length=22
 name_input.placeholder_text="Enter your team name"
 name_input.text=Club.profile.name
 name_input.add_font_override("font",font(30))
 name_input.add_stylebox_override("normal",box(CARD))
 content.add_child(name_input)
 label("HOME KIT",Vector2(50,365),23,ACCENT)
 for i in range(4):
  var item=button(["BLUE","GREEN","ORANGE","ROSE"][i],Rect2(48+i*170,410,150,58),"choose_kit",[i])
  item.add_stylebox_override("normal",box(Club.KITS[i]))
 label("CLUB BADGE",Vector2(50,495),23,ACCENT)
 for i in range(3):button(["SHIELD","ROUND","DIAMOND"][i],Rect2(48+i*170,537,150,52),"choose_badge",[i])
 button("SAVE CLUB & CONTINUE",Rect2(820,550,410,66),"save_club",[],true)
 if Club.profile.name=="":label("2M WELCOME COINS FOR YOUR FIRST CLUB",Vector2(820,495),22,Color(1,0.83,0.38))
 error_label=label("",Vector2(50,610),22,Color(1,0.6,0.45))
func choose_kit(index: int):
 kit_choice=index
 update()
func choose_badge(index: int):
 badge_choice=index
 update()
func save_club():
 if Club.create_club(name_input.text,kit_choice,badge_choice):show_home()
 else:error_label.text=Club.save_error
func dropdown(pos: Vector2,items: Array) -> OptionButton:
 var item=OptionButton.new()
 item.rect_position=pos
 item.rect_size=Vector2(510,60)
 item.add_font_override("font",font(27))
 item.add_stylebox_override("normal",box(CARD))
 for value in items:item.add_item(str(value))
 content.add_child(item)
 return item
func show_quick():
 page="quick"
 base("QUICK MATCH","Choose an opponent and play a three-minute match.")
 label("OPPONENT",Vector2(50,235),24,ACCENT)
 var names=[]
 for i in range(1,8):names.append(Club.name_for(i))
 rival_choice=dropdown(Vector2(48,280),names)
 rival_choice.select(int(Club.profile.quick_opponent)-1)
 label("DIFFICULTY",Vector2(50,380),24,ACCENT)
 difficulty_choice=dropdown(Vector2(48,425),["EASY","NORMAL","HARD"])
 difficulty_choice.select(Club.profile.difficulty)
 button("KICK OFF   >",Rect2(48,545,510,75),"quick_play",[],true)
 label("YOUR CLUB",Vector2(850,235),22,ACCENT)
 label(Club.profile.name,Vector2(850,275),36)
 label("11 PLAYERS  /  4-3-3",Vector2(850,330),25)
 label("WIN +1M  /  LOSS -1M  /  DRAW 0",Vector2(850,400),21,Color(1,0.83,0.38))
func quick_play():
 Club.profile.difficulty=difficulty_choice.selected
 Club.profile.quick_opponent=rival_choice.selected+1
 Club.save()
 start_match("quick",rival_choice.selected+1)
func show_league():
 page="league"
 base("FOUNDERS LEAGUE","8 clubs. 7 matches. Three points for a win.")
 if Club.profile.league.empty():
  label("Start your first season",Vector2(50,250),35)
  label("Your fixtures and standings save after each completed match.",Vector2(50,310),25)
  button("START SEASON",Rect2(50,420,490,80),"new_league",[],true)
  return
 label("CLUB",Vector2(60,215),24,ACCENT)
 for col in range(6):label(["P","W","D","L","GD","PTS"][col],Vector2(460+col*55,215),24,ACCENT)
 var rank:=1
 for row in Club.standings():
  var y:=252+(rank-1)*43
  label("%d   %s"%[rank,Club.name_for(int(row.id))],Vector2(60,y),25,ACCENT if int(row.id)==0 else Color.white)
  var values=[row.p,row.w,row.d,row.l,row.gf-row.ga,row.pts]
  for col in range(6):label(str(values[col]),Vector2(460+col*55,y),25)
  rank+=1
 var rival:=Club.opponent("league")
 if rival>=0:
  label("MATCH %d / 7"%[Club.profile.league.round+1],Vector2(930,265),25,ACCENT)
  label("vs "+Club.name_for(rival),Vector2(900,315),28)
  button("PLAY NEXT",Rect2(900,400,320,80),"start_match",["league",rival],true)
 else:
  label("SEASON COMPLETE",Vector2(900,270),28,ACCENT)
  label("Winner: "+Club.name_for(int(Club.standings()[0].id)),Vector2(880,320),23)
  button("NEW SEASON",Rect2(900,400,320,80),"new_league",[],true)
func new_league():
 Club.start_league()
 show_league()
func show_cup():
 page="cup"
 base("RISING CUP","8 clubs. Knockout football. Draws go to penalties.")
 if Club.profile.cup.empty():
  button("ENTER CUP",Rect2(50,280,550,100),"new_cup",[],true)
  return
 var cup: Dictionary=Club.profile.cup
 if cup.has("pending"):
  Club.last_result=cup.pending.duplicate(true)
  button("CONTINUE PENALTIES",Rect2(50,280,550,100),"start_penalties",[],true)
  return
 label(["QUARTER-FINALS","SEMI-FINALS","FINAL","CHAMPION"][int(clamp(cup.stage,0,3))],Vector2(50,220),28,ACCENT)
 for i in range(0,cup.teams.size(),2):
  var text: String=Club.name_for(int(cup.teams[i]))
  if i+1<cup.teams.size():text+="   vs   "+Club.name_for(int(cup.teams[i+1]))
  label(text,Vector2(60,280+i*43),30)
 var rival:=Club.opponent("cup")
 if rival>=0:button("PLAY CUP MATCH",Rect2(850,370,370,90),"start_match",["cup",rival],true)
 else:
  label("CUP WINNER!" if cup.champion==0 else "KNOCKED OUT",Vector2(850,280),32,ACCENT)
  button("NEW CUP",Rect2(850,370,370,90),"new_cup",[],true)
func new_cup():
 Club.start_cup()
 show_cup()
func show_settings():
 page="settings"
 base("SETTINGS","Saved automatically on this device.")
 button("SOUND: "+("ON" if Club.profile.sound else "OFF"),Rect2(50,240,540,80),"toggle_setting",["sound"])
 button("COMMENTARY: "+("ON" if Club.profile.commentary else "OFF"),Rect2(50,345,540,80),"toggle_setting",["commentary"])
 button("DIFFICULTY: "+["EASY","NORMAL","HARD"][Club.profile.difficulty],Rect2(50,450,540,80),"cycle_difficulty")
 button("PRIVACY POLICY",Rect2(50,555,540,60),"show_privacy")
 label("NO EMAIL. NO SIGN-IN.",Vector2(760,255),30,ACCENT)
 label("Club and completed matches save on this phone.\nUninstalling can remove your saved progress.\nAn unfinished match restarts from kick-off.",Vector2(760,320),24)
func toggle_setting(key: String):
 Club.profile[key]=not Club.profile[key]
 if key=="sound":prematch_music.set_muted(not Club.profile.sound)
 Club.save()
 show_settings()
func cycle_difficulty():
 Club.profile.difficulty=(Club.profile.difficulty+1)%3
 Club.save()
 show_settings()
func start_training():
 Club.active={}
 start_loading("res://scenes/player_practice.tscn")
func start_match(mode: String,rival: int):
 Club.begin_match(mode,rival)
 start_loading("res://scenes/main.tscn")
func start_loading(path: String):
 prematch_music.stop()
 page="loading"
 loading_actual=0.0
 loading_display=0.0
 loading_hold=0.25
 loading_scene=null
 loading_failed=false
 base("YOUR MATCH IS LOADING","Matchday is one touch away.",false)
 label("PREPARING MATCHDAY",Vector2(80,264),19,ACCENT)
 label(Club.profile.name if Club.profile.name!="" else brand_name().to_upper(),Vector2(80,311),37)
 label("Loading...",Vector2(80,380),30)
 load_label=label("0%",Vector2(1060,361),55,ACCENT)
 loading_note=label("Loading match resources...",Vector2(80,483),22,Color(0.62,0.74,0.76))
 label("TIP  /  Hold SHOOT to build power. Release to strike.",Vector2(80,548),21,Color(0.5,0.65,0.67))
 loader=ResourceLoader.load_interactive(path)
 if loader==null:loading_error()
func loading_error():
 loading_failed=true
 loader=null
 loading_scene=null
 loading_note.text="Could not load the match. Please try again."
 button("HOME",Rect2(820,530,360,60),"show_home")
func _process(delta):
 if is_instance_valid(music_skip):music_skip.visible=page=="home" and prematch_music.active
 if page=="coins" and is_instance_valid(wallet_status) and int(OS.get_ticks_msec()/1000)!=wallet_tick:refresh_wallet()
 if page!="loading" or loading_failed:return
 if loader!=null:
  var status: int=loader.poll()
  if status==ERR_FILE_EOF:
   loading_scene=loader.get_resource()
   loader=null
   loading_actual=1.0
  elif status==OK:
   loading_actual=max(loading_actual,float(loader.get_stage())/max(1,loader.get_stage_count()))
   loading_actual=min(loading_actual,0.99)
  else:
   loading_error()
   return
 # Smooth visual progress follows completed resources and never runs ahead of them.
 loading_display=min(loading_actual,move_toward(loading_display,1.0,delta*0.85))
 load_label.text="%d%%"%int(loading_display*100)
 update()
 if loading_scene!=null and loading_display>=1.0:
  loading_note.text="100% complete. Ready for kick-off."
  loading_hold-=delta
  if loading_hold<=0:
   var scene=loading_scene
   loading_scene=null
   set_process(false)
   get_tree().call_deferred("change_scene_to",scene)
func show_result():
 page="result"
 var result: Dictionary=Club.last_result
 base("FULL TIME","Match result saved on this device.")
 label(Club.profile.name+"    vs    "+Club.name_for(int(result.opponent)),Vector2(80,250),32)
 label("%d  :  %d"%result.score,Vector2(80,320),80,ACCENT)
 if result.has("coin_delta"):
  var delta: int=result.coin_delta
  label(("+" if delta>0 else "")+Club.coin_text(delta)+" COINS  /  BALANCE "+Club.coin_text(Club.profile.coins),Vector2(670,340),28,Color(1,0.83,0.38))
 if result.get("penalties",false):label("Won on penalties" if result.get("won",false) else "Lost on penalties",Vector2(80,425),28)
 if result.mode=="league":button("LEAGUE TABLE",Rect2(80,520,460,80),"show_league",[],true)
 elif result.mode=="cup":button("CUP PROGRESS",Rect2(80,520,460,80),"show_cup",[],true)
 else:button("REMATCH",Rect2(80,520,460,80),"start_match",["quick",int(result.opponent)],true)
func start_penalties():
 penalty_score=[0,0]
 penalty_kicks=0
 penalty_message="Choose where to shoot. Then the opponent takes a kick."
 penalty_over=false
 show_penalties()
func show_penalties():
 page="penalties"
 base("PENALTY SHOOTOUT","Five kicks each, then sudden death. Pick your shot direction.")
 label("YOU  %d : %d  CPU"%penalty_score,Vector2(70,235),56,ACCENT)
 label("KICKS TAKEN: %d EACH"%penalty_kicks,Vector2(70,320),25)
 label(penalty_message,Vector2(70,385),28)
 if not penalty_over:
  for i in range(3):button(["LEFT","CENTRE","RIGHT"][i],Rect2(70+i*370,500,340,80),"penalty_kick",[i],true)
 else:button("CONTINUE",Rect2(70,500,500,80),"show_result",[],true)
func penalty_kick(direction: int):
 if penalty_over:return
 var rng:=RandomNumberGenerator.new()
 rng.randomize()
 var scored: bool=direction!=rng.randi_range(0,2)
 var cpu_scored: bool=rng.randf()<0.67
 if scored:penalty_score[0]+=1
 if cpu_scored:penalty_score[1]+=1
 penalty_kicks+=1
 penalty_message=("GOAL!" if scored else "SAVED!")+"   Opponent: "+("goal" if cpu_scored else "saved")
 var left: int=max(0,5-penalty_kicks)
 penalty_over=abs(penalty_score[0]-penalty_score[1])>left if penalty_kicks<=5 else penalty_score[0]!=penalty_score[1]
 if penalty_over:
  Club.last_result.penalties=true
  Club.last_result.won=penalty_score[0]>penalty_score[1]
  Club.commit_result(Club.last_result.won)
 show_penalties()
func _draw():
 for band in range(24):draw_rect(Rect2(0,band*30,1280,30),INK.linear_interpolate(Color(0.065,0.045,0.065),float(band)/23.0))
 draw_colored_polygon(PoolVector2Array([Vector2(780,0),Vector2(1280,0),Vector2(1280,720),Vector2(1050,720)]),Color(0.10,0.045,0.065))
 draw_line(Vector2(48,78),Vector2(1230,78),Color(0.23,0.16,0.19),2)

 if page=="loading":
  draw_style_box(box(CARD),Rect2(48,230,1184,375))
  draw_style_box(box(Color(0.12,0.20,0.22)),Rect2(80,443,1110,16))
  if loading_display>0:draw_style_box(box(ACCENT),Rect2(80,443,1110*loading_display,16))
 if page=="squad":
  draw_style_box(box(Color(0.035,0.15,0.12)),Rect2(80,215,570,425))
  draw_rect(Rect2(102,230,526,390),Color(0.18,0.37,0.29),false,2)
  draw_line(Vector2(102,425),Vector2(628,425),Color(0.18,0.37,0.29),2)
  draw_arc(Vector2(365,425),62,0,TAU,64,Color(0.18,0.37,0.29),2)
  var points=[Vector2(365,588),Vector2(160,487),Vector2(295,487),Vector2(435,487),Vector2(570,487),Vector2(235,383),Vector2(365,405),Vector2(495,383),Vector2(200,270),Vector2(365,258),Vector2(530,270)]
  for point in points:draw_circle(point,15,Club.KITS[Club.profile.kit])
 if page=="club":
  var center:=Vector2(1015,315)
  var color: Color=Club.KITS[kit_choice]
  var points=PoolVector2Array([Vector2(-60,-100),Vector2(-105,-75),Vector2(-125,-15),Vector2(-78,5),Vector2(-62,-25),Vector2(-62,95),Vector2(62,95),Vector2(62,-25),Vector2(78,5),Vector2(125,-15),Vector2(105,-75),Vector2(60,-100),Vector2(24,-80),Vector2(-24,-80)])
  for i in range(points.size()):points[i]+=center
  draw_colored_polygon(points,color)
  draw_line(center+Vector2(-18,-75),center+Vector2(18,-75),Color.white,5)
  var badge:=center+Vector2(32,-40)
  if badge_choice==1:draw_circle(badge,12,Color(1,0.85,0.35))
  else:
   var shape=PoolVector2Array([badge+Vector2(-12,-12),badge+Vector2(12,-12),badge+Vector2(12,6),badge+Vector2(0,18),badge+Vector2(-12,6)])
   if badge_choice==2:shape=PoolVector2Array([badge+Vector2(0,-17),badge+Vector2(14,0),badge+Vector2(0,17),badge+Vector2(-14,0)])
   draw_colored_polygon(shape,Color(1,0.85,0.35))
