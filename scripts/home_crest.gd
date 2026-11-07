extends Control
var kit_color:=Color(0.12,0.5,1)
var badge_kind:=0
func _ready():mouse_filter=Control.MOUSE_FILTER_IGNORE
func _draw():
 var outline=PoolVector2Array([Vector2(4,7),Vector2(39,0),Vector2(74,7),Vector2(70,54),Vector2(39,81),Vector2(8,54)])
 if badge_kind==2:outline=PoolVector2Array([Vector2(39,0),Vector2(78,40),Vector2(39,82),Vector2(0,40)])
 if badge_kind==1:
  draw_circle(Vector2(39,40),38,kit_color)
  draw_circle(Vector2(39,40),32,Color(0.055,0.055,0.07))
 else:
  draw_colored_polygon(outline,kit_color)
  var inner=PoolVector2Array()
  for point in outline:inner.append(Vector2(39,40)+(point-Vector2(39,40))*0.82)
  draw_colored_polygon(inner,Color(0.055,0.055,0.07))
 draw_circle(Vector2(39,40),15,Color.white)
 draw_colored_polygon(PoolVector2Array([Vector2(39,30),Vector2(48,37),Vector2(44,47),Vector2(34,47),Vector2(30,37)]),Color(0.12,0.12,0.15))
