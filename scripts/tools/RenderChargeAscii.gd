@tool
extends SceneTree

func _init() -> void:
	var p = ProjectSettings.globalize_path("res://assets/prajurit-tower/wizard/Fire Wizard/Charge.png")
	var img = Image.load_from_file(p)
	for f in [6, 7]:
		print("--- Charge Frame %d ---" % f)
		for y in range(10, 55):
			var line = ""
			for x in range(f*64 + 20, f*64 + 60):
				var c = img.get_pixel(x, y)
				if c.a < 0.1:
					line += " "
				elif c.r > 0.8 and c.g > 0.7:
					line += "*" # kuning/putih inti
				elif c.r > 0.7:
					line += "#" # oranye/merah api
				else:
					line += "."
			print(line)
	quit(0)
