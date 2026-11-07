extends Control
var game
var font: DynamicFont
var small: DynamicFont
var clock_label: Label
var score_label: Label
func _ready():
 mouse_filter=Control.MOUSE_FILTER_IGNORE
 font=DynamicFont.new()
 font.font_data=load("res://assets/fonts/BarlowCondensed-SemiBold.ttf")
 font.size=30
 small=DynamicFont.new()
 small.font_data=font.font_data
 small.size=18
 clock_label=Label.new()
 clock_label.rect_position=Vector2(492,18)
 clock_label.rect_size=Vector2(120,62)
 clock_label.align=Label.ALIGN_CENTER
 clock_label.valign=Label.VALIGN_CENTER
 clock_label.add_font_override("font",font)
 add_child(clock_label)
 add_panel_label(Club.profile.name.substr(0,11) if game.club_context else "YOU",Rect2(30,18,166,62),Color.white)
 add_panel_label(Club.name_for(int(Club.active.opponent)).substr(0,11) if game.club_context else "CPU",Rect2(332,18,160,62),Color.white)
 score_label=add_panel_label("0 : 0",Rect2(196,18,136,62),Color(0.025,0.04,0.075))
func _process(_delta):
 if is_instance_valid(game):
  score_label.text="%d : %d" % game.score
  clock_label.text="FT" if game.finished else "%02d:%02d" % [int(ceil(game.remaining))/60,int(ceil(game.remaining))%60]
 update()
func add_panel_label(value: String, rect: Rect2, color: Color) -> Label:
 var label:=Label.new()
 label.text=value
 label.rect_position=rect.position
 label.rect_size=rect.size
 label.align=Label.ALIGN_CENTER
 label.valign=Label.VALIGN_CENTER
 label.add_font_override("font",font)
 label.add_color_override("font_color",color)
 add_child(label)
 return label
func text_center(value: String, center: Vector2, type: Font, color: Color):
 draw_string(type,center-Vector2(type.get_string_size(value).x/2,0),value,color)
func _draw():
 if not is_instance_valid(game):return
 var navy:=Color(0.025,0.04,0.075,0.96)
 draw_rect(Rect2(24,18,588,62),navy)
 draw_rect(Rect2(24,18,6,62),Color(0.15,0.65,1))
 draw_rect(Rect2(196,18,136,62),Color(0.96,0.97,1))
 draw_rect(Rect2(492,18,120,62),Color(0.08,0.14,0.22))
 draw_rect(Rect2(24,80,588,3),Color(0.16,0.24,0.35))
 draw_rect(Rect2(24,80,588*game.remaining/180.0,3),Color(0.2,0.75,1))
 if game.replay.active:
  draw_rect(Rect2(0,0,1280,8),Color(0,0,0,0.85))
  draw_rect(Rect2(0,712,1280,8),Color(0,0,0,0.85))
  draw_rect(Rect2(1030,145,210,46),navy)
  draw_circle(Vector2(1055,168),5,Color(1,0.25,0.2))
  text_center("GOAL REPLAY",Vector2(1150,176),small,Color.white)
  if game.replay.elapsed<1.25:
   draw_rect(Rect2(360,220,560,142),navy)
   draw_rect(Rect2(360,220,6,142),Color(0.2,0.75,1))
   text_center("GOAL!",Vector2(640,275),font,Color(0.35,0.85,1))
   text_center("YOU  %d  :  %d  CPU" % game.score,Vector2(640,324),font,Color.white)

 if game.intro.active:
  draw_rect(Rect2(360,615,560,62),navy)
  text_center("TEAMS ENTERING THE PITCH" if game.intro.elapsed<9.8 else ((Club.profile.name+" | LINE-UP") if game.club_context else "BLUE  vs  BLACK  |  LINE-UP"),Vector2(640,654),font,Color.white)
