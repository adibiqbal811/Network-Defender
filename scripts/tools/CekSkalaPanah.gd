@tool
extends SceneTree

func _init() -> void:
	var tex = load("res://resources/texture_panah.tres") as AtlasTexture
	var img = tex.get_image()
	print("Ukuran asli texture_panah: %dx%d" % [img.get_width(), img.get_height()])
	
	for skala in [0.5, 0.6, 0.7, 0.8]:
		var target_w = int(img.get_width() * skala)
		var target_h = maxi(2, int(img.get_height() * skala))
		var img_scaled = Image.create(img.get_width(), img.get_height(), false, img.get_format())
		img_scaled.copy_from(img)
		img_scaled.resize(target_w, target_h, Image.INTERPOLATE_BILINEAR)
		print("\nSkala %.2f -> ukuran %dx%d:" % [skala, target_w, target_h])
		for y in range(target_h):
			var line = ""
			for x in range(target_w):
				var a = img_scaled.get_pixel(x, y).a
				if a < 0.1:
					line += " "
				elif a < 0.5:
					line += "."
				else:
					line += "#"
			print(line)
			
	quit(0)
