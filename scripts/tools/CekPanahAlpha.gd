@tool
extends SceneTree

func _init() -> void:
	var p_arrow = ProjectSettings.globalize_path("res://assets/musuh/skeleton/Skeleton_Archer/Arrow.png")
	var img = Image.load_from_file(p_arrow)
	print("Mengecek alpha di sekitar panah:")
	for y in range(20, 28):
		var line = ""
		for x in range(48):
			var a = img.get_pixel(x, y).a
			if a == 0.0:
				line += "."
			elif a < 0.5:
				line += "~"
			else:
				line += "O"
		print("%2d: %s" % [y, line])
	quit(0)
