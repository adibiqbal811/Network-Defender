@tool
extends SceneTree

func _init() -> void:
	var skel_dir = "res://assets/musuh/skeleton/Skeleton_Archer/"
	var img1 = Image.load_from_file(ProjectSettings.globalize_path(skel_dir + "Shot_1.png"))
	var img2 = Image.load_from_file(ProjectSettings.globalize_path(skel_dir + "Shot_2.png"))
	
	# Mari kita cek di frame mana panah terlepas pada Shot_1 vs Shot_2
	# Kita cari di frame 6..11 piksel panah / tangan terentang ke kanan
	print("--- SHOT_1 (15 frame) ---")
	for f in range(15):
		var min_x = 999
		var max_x = -1
		for y in range(54, 90):
			for x in range(f*128, (f+1)*128):
				if img1.get_pixel(x, y).a > 0.1:
					var lx = x - f*128
					min_x = mini(min_x, lx)
					max_x = maxi(max_x, lx)
		print("Frame %2d: x=[%2d..%2d], span=%2d" % [f, min_x, max_x, max_x - min_x + 1])
		
	print("\n--- SHOT_2 (15 frame) ---")
	for f in range(15):
		var min_x = 999
		var max_x = -1
		for y in range(65, 100):
			for x in range(f*128, (f+1)*128):
				if img2.get_pixel(x, y).a > 0.1:
					var lx = x - f*128
					min_x = mini(min_x, lx)
					max_x = maxi(max_x, lx)
		print("Frame %2d: x=[%2d..%2d], span=%2d" % [f, min_x, max_x, max_x - min_x + 1])
	quit(0)
