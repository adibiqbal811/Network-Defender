@tool
extends SceneTree

func _init() -> void:
	var p_arrow = ProjectSettings.globalize_path("res://assets/musuh/skeleton/Skeleton_Archer/Arrow.png")
	var img = Image.load_from_file(p_arrow)
	print("--- ARROW.PNG PIXEL VIEW (y=22..26, x=0..47) ---")
	for y in range(21, 28):
		var line = ""
		for x in range(48):
			var c = img.get_pixel(x, y)
			if c.a < 0.1:
				line += " "
			elif c.r > 0.6 and c.g < 0.4:
				line += "^" # bulu/fletching merah
			elif c.r > 0.5 and c.g > 0.5:
				line += ">" # mata panah / kayu
			else:
				line += "#"
		print("%2d: %s" % [y, line])
	quit(0)
