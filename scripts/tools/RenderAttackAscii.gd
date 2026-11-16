@tool
extends SceneTree

func _init() -> void:
	var wiz_path = "res://assets/prajurit-tower/wizard/Fire Wizard/"
	var img1 = Image.load_from_file(ProjectSettings.globalize_path(wiz_path + "Attack_1.png"))
	var img2 = Image.load_from_file(ProjectSettings.globalize_path(wiz_path + "Attack_2.png"))
	
	print("--- Attack_1 Frame 2 ---")
	render_frame(img1, 2)
	print("\n--- Attack_2 Frame 2 ---")
	render_frame(img2, 2)
	quit(0)

func render_frame(img: Image, f: int) -> void:
	for y in range(70, 115, 2):
		var line = ""
		for x in range(f*128 + 30, f*128 + 120, 2):
			var c = img.get_pixel(x, y)
			if c.a < 0.2:
				line += " "
			elif c.r > 0.6 and c.g > 0.6 and c.b > 0.6:
				line += "#" # pedang/pisau
			else:
				line += "."
		print(line)
