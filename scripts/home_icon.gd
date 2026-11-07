extends Control
# Small original line illustrations, drawn natively rather than baked into buttons.
var glyph:="play"
var tint:=Color.white
func _ready():mouse_filter=Control.MOUSE_FILTER_IGNORE
func oval(center: Vector2,radius: Vector2,color: Color,width:=2.0):
 var points:=PoolVector2Array()
 for i in range(33):points.append(center+Vector2(cos(i*TAU/32),sin(i*TAU/32))*radius)
 draw_polyline(points,color,width,true)
func _draw():
 match glyph:
  "play":draw_colored_polygon(PoolVector2Array([Vector2(5,1),Vector2(29,16),Vector2(5,31)]),tint)
  "settings":
   var points:=PoolVector2Array()
   for i in range(32):
    var radius: float=15.0 if i%4 in [0,1] else 11.5
    points.append(Vector2(16,16)+Vector2(cos(i*TAU/32),sin(i*TAU/32))*radius)
   draw_colored_polygon(points,tint)
   draw_circle(Vector2(16,16),6,Color(0.06,0.07,0.09))
  "squad":
   draw_circle(Vector2(16,7),5,tint)
   draw_circle(Vector2(5,11),4,tint)
   draw_circle(Vector2(27,11),4,tint)
   draw_style_box(style(tint),Rect2(9,15,14,15))
   draw_style_box(style(tint.darkened(0.15)),Rect2(0,18,7,12))
   draw_style_box(style(tint.darkened(0.15)),Rect2(25,18,7,12))
  "shirt":
   var points=PoolVector2Array([Vector2(10,3),Vector2(3,6),Vector2(0,14),Vector2(7,17),Vector2(10,12),Vector2(10,30),Vector2(24,30),Vector2(24,12),Vector2(27,17),Vector2(32,14),Vector2(29,6),Vector2(23,3),Vector2(20,7),Vector2(14,7),Vector2(10,3)])
   draw_polyline(points,tint,2.2,true)
  "coins":
   for y in [25,19,13]:
    oval(Vector2(13,y),Vector2(11,4),tint)
    draw_line(Vector2(2,y-5),Vector2(2,y),tint,2,true)
    draw_line(Vector2(24,y-5),Vector2(24,y),tint,2,true)
   oval(Vector2(21,6),Vector2(10,4),tint)
  "league":
   for y in [11,14,18]:oval(Vector2(16,y),Vector2(15,8),tint,1.5)
   draw_colored_polygon(PoolVector2Array([Vector2(5,18),Vector2(17,11),Vector2(27,18),Vector2(16,25)]),Color(0.12,0.4,0.23))
   draw_line(Vector2(9,19),Vector2(21,15),Color(0.75,0.9,0.8),1,true)
  "cup":
   draw_colored_polygon(PoolVector2Array([Vector2(9,2),Vector2(23,2),Vector2(22,14),Vector2(16,20),Vector2(10,14)]),tint)
   draw_arc(Vector2(9,8),7,PI*0.5,PI*1.5,16,tint,2,true)
   draw_arc(Vector2(23,8),7,-PI*0.5,PI*0.5,16,tint,2,true)
   draw_line(Vector2(16,18),Vector2(16,27),tint,3,true)
   draw_rect(Rect2(8,27,16,3),tint)
  "training":
   draw_colored_polygon(PoolVector2Array([Vector2(16,1),Vector2(28,28),Vector2(4,28)]),Color(0.94,0.22,0.1))
   draw_colored_polygon(PoolVector2Array([Vector2(11,13),Vector2(21,13),Vector2(23,18),Vector2(9,18)]),Color(1,0.86,0.78))
   draw_rect(Rect2(0,28,32,3),Color(0.75,0.12,0.08))
  "lock":
   draw_arc(Vector2(16,12),8,PI,TAU,16,tint,2.5,true)
   draw_style_box(style(tint),Rect2(5,13,22,17))
   draw_circle(Vector2(16,20),2,Color(0.1,0.11,0.14))
  "preview":
   draw_circle(Vector2(16,7),6,tint)
   draw_arc(Vector2(16,30),12,PI,TAU,24,tint,2.5,true)
func style(color: Color) -> StyleBoxFlat:
 var value:=StyleBoxFlat.new()
 value.bg_color=color
 value.corner_radius_top_left=3
 value.corner_radius_top_right=3
 value.corner_radius_bottom_left=3
 value.corner_radius_bottom_right=3
 return value
