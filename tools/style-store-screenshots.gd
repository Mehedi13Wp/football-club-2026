extends SceneTree
const SOURCE="res://Builds/PlayStore/Football-Club-2026-0.14.7/"
const OUT="res://Builds/PlayStore/Football-Club-2026-Screenshots-Pro/"
var viewport: Viewport
var canvas: Control
class Backdrop:
 extends Control
 func _draw():
  draw_rect(Rect2(0,0,1920,1080),Color("090c13"))
  draw_polygon(PoolVector2Array([Vector2(1360,0),Vector2(1920,0),Vector2(1920,1080),Vector2(1750,1080)]),PoolColorArray([Color("1d0c17")]))
  draw_polygon(PoolVector2Array([Vector2(0,680),Vector2(118,540),Vector2(118,1080),Vector2(0,1080)]),PoolColorArray([Color("e9143d")]))
  draw_line(Vector2(44,280),Vector2(118,192),Color("4c1b2b"),3,true)
  draw_line(Vector2(44,315),Vector2(118,227),Color("4c1b2b"),3,true)
  draw_rect(Rect2(160,23,44,5),Color("f01741"))
  draw_line(Vector2(160,157),Vector2(1760,157),Color("30303b"),1,true)
func _init():call_deferred("render_all")
func label(value: String,position: Vector2,size: int,color: Color,width=1500):
 var node=Label.new()
 node.text=value
 node.rect_position=position
 node.rect_size=Vector2(width,0)
 var font=DynamicFont.new()
 font.font_data=load("res://assets/fonts/BarlowCondensed-SemiBold.ttf")
 font.size=size
 font.use_filter=true
 node.add_font_override("font",font)
 node.add_color_override("font_color",color)
 canvas.add_child(node)
 return node
func render_all():
 viewport=Viewport.new()
 viewport.size=Vector2(1920,1080)
 viewport.render_target_update_mode=Viewport.UPDATE_ALWAYS
 viewport.render_target_clear_mode=Viewport.CLEAR_MODE_ALWAYS
 viewport.render_target_v_flip=true
 get_root().add_child(viewport)
 var shots=[
  ["01-home-1920x1080.png","01-your-club.png","YOUR CLUB. YOUR GAME.","Choose your name, colours and badge.","CLUB"],
  ["02-match-1920x1080.png","02-offline-match.png","11 v 11. OFFLINE FOOTBALL.","Move, pass, sprint and shoot with touch controls.","MATCH"],
  ["03-goal-area-1920x1080.png","03-goal-chance.png","MAKE EVERY CHANCE COUNT.","Charge your shot. Aim for the goal.","ATTACK"],
  ["04-league-1920x1080.png","04-league.png","CHASE THE TITLE.","Eight clubs. Seven matches. One league table.","LEAGUE"]
 ]
 for i in range(shots.size()):
  var item=shots[i]
  canvas=Backdrop.new()
  canvas.rect_size=Vector2(1920,1080)
  viewport.add_child(canvas)
  label("FOOTBALL CLUB 2026",Vector2(217,10),26,Color("d5d9e2"))
  label(item[2],Vector2(160,40),65,Color("f7f7fa"))
  label(item[3],Vector2(163,116),27,Color("aeb9cc"))
  var mode=label(item[4],Vector2(1510,14),25,Color("c1c8d5"),250)
  mode.align=Label.ALIGN_RIGHT
  var number=label("0"+str(i+1),Vector2(1630,48),71,Color("ed173f"),130)
  number.align=Label.ALIGN_RIGHT
  var border=ColorRect.new()
  border.rect_position=Vector2(158,164)
  border.rect_size=Vector2(1604,904)
  border.color=Color("3b3d4b")
  canvas.add_child(border)
  var image=Image.new()
  assert(image.load(SOURCE+item[0])==OK)
  assert(image.get_width()==1920 and image.get_height()==1080)
  var texture=ImageTexture.new()
  texture.create_from_image(image,Texture.FLAG_FILTER)
  var picture=TextureRect.new()
  picture.texture=texture
  picture.expand=true
  picture.rect_position=Vector2(160,166)
  picture.rect_size=Vector2(1600,900)
  canvas.add_child(picture)
  for j in range(5):yield(self,"idle_frame")
  var output=viewport.get_texture().get_data()
  assert(output.get_width()==1920 and output.get_height()==1080)
  output.convert(Image.FORMAT_RGB8)
  assert(output.save_png(OUT+item[1])==OK)
  print("STORE_SCREENSHOT_READY ",item[1])
  viewport.remove_child(canvas)
  canvas.queue_free()
 print("PRO_SCREENSHOTS_COMPLETE")
 quit()
