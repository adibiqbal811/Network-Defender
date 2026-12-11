extends SceneTree

func _initialize() -> void:
	print("Inside _initialize")
	var gs_scene = load("res://scripts/GameState.gd")
	var gs = gs_scene.new()
	gs.name = "GameState"
	root.add_child(gs)
	
	var scene_dlg = load("res://scenes/layar/DialogBox.tscn")
	var dlg = scene_dlg.instantiate()
	root.add_child(dlg)
	
	print("dlg.is_inside_tree(): ", dlg.is_inside_tree())
	print("dlg.GameState: ", dlg.GameState)
	quit(0)
