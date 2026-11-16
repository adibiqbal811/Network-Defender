@tool
extends SceneTree

func _init() -> void:
	var p = ProjectSettings.globalize_path("res://assets/prajurit-tower/wizard/Fire Wizard/Charge.png")
	var img = Image.load_from_file(p)
	print("Charge.png: 768x64. 12 frame 64x64.")
	for f in range(12):
		var min_x = 999
		var max_x = -1
		var min_y = 999
		var max_y = -1
		var count = 0
		for y in range(64):
			for x in range(f*64, (f+1)*64):
				var c = img.get_pixel(x, y)
				if c.a > 0.1:
					var lx = x - f*64
					min_x = mini(min_x, lx)
					max_x = maxi(max_x, lx)
					min_y = mini(min_y, y)
					max_y = maxi(max_y, y)
					count += 1
		print("Frame %d: count=%d, x=[%d..%d], y=[%d..%d]" % [f, count, min_x, max_x, min_y, max_y])
	quit(0)
