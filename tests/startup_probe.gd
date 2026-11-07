extends SceneTree
func _init():
 var game=load("res://scenes/main.tscn").instance()
 get_root().add_child(game)
 print("BEFORE CANCEL")
 game.intro.cancel(game)
 print("BEFORE RESET")
 game._apply_reset()
 print("DONE")
 quit()
