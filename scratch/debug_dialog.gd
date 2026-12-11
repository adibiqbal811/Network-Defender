extends SceneTree

func _init() -> void:
	var gs_scene = load("res://scripts/GameState.gd")
	var gs = gs_scene.new()
	gs.name = "GameState"
	root.add_child(gs)
	
	var scene_dlg = load("res://scenes/layar/DialogBox.tscn")
	var dlg = scene_dlg.instantiate()
	root.add_child(dlg)
	
	print("dlg.is_inside_tree(): ", dlg.is_inside_tree())
	print("dlg.get_tree(): ", dlg.get_tree())
	print("dlg.GameState: ", dlg.GameState)
	print("dlg.naskah.size(): ", dlg.naskah.size())
	if dlg.naskah.size() > 0:
		print("dlg.naskah[0].teks: ", dlg.naskah[0]["teks"])
	quit(0)
