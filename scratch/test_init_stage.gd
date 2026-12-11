extends SceneTree

func _initialize() -> void:
	print("Checking tree in _initialize")
	var gs_scene = load("res://scripts/GameState.gd")
	var gs = gs_scene.new()
	gs.name = "GameState"
	root.add_child(gs)
	
	var am_scene = load("res://scripts/AudioManager.gd")
	var am = am_scene.new()
	am.name = "AudioManager"
	root.add_child(am)
	
	gs.level_saat_ini = 3
	var scene_dlg = load("res://scenes/layar/DialogBox.tscn")
	var dlg = scene_dlg.instantiate()
	root.add_child(dlg)
	
	print("dlg.naskah size: ", dlg.naskah.size())
	if dlg.naskah.size() > 0:
		print("dlg.naskah[0]: ", dlg.naskah[0]["teks"])
	quit(0)
