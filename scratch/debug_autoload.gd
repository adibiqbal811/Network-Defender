extends SceneTree

func _init() -> void:
	print("Root children count: ", root.get_child_count())
	for c in root.get_children():
		print(" - Child: ", c.name, " type: ", c.get_class())
	
	if Engine.has_singleton("GameState"):
		print("Has singleton GameState")
	else:
		print("No singleton GameState")
		
	print("Checking global GameState directly:")
	var global_gs = GameState
	print("global_gs: ", global_gs)
	if global_gs != null:
		print("global_gs.level_saat_ini: ", global_gs.level_saat_ini)
	quit(0)
