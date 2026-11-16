@tool
extends SceneTree

func _init() -> void:
	print("=== ANALISIS ASET FASE 2 ===")
	
	# 1. Wizard
	var wiz_path = "res://assets/prajurit-tower/wizard/Fire Wizard/"
	var wiz_files = ["Attack_1.png", "Attack_2.png", "Charge.png", "Fireball.png", "Flame_jet.png"]
	for fname in wiz_files:
		var p = ProjectSettings.globalize_path(wiz_path + fname)
		var img = Image.load_from_file(p)
		if img:
			var w = img.get_width()
			var h = img.get_height()
			var frames = w / 128 if h == 128 else (w / h)
			print("\nWizard %s: ukuran=%dx%d, perkiraan_frame=%d (frame_h=%d)" % [fname, w, h, frames, h])
			# Cek bounding box per frame jika h == 128 atau w >= 128
			var frame_w = 128 if h == 128 else h
			var n = w / frame_w
			for f in range(mini(n, 10)):
				var min_x = 999
				var max_x = -1
				var min_y = 999
				var max_y = -1
				for y in range(h):
					for x in range(f * frame_w, (f + 1) * frame_w):
						if img.get_pixel(x, y).a > 0.05:
							var lx = x - f * frame_w
							min_x = mini(min_x, lx)
							max_x = maxi(max_x, lx)
							min_y = mini(min_y, y)
							max_y = maxi(max_y, y)
				print("  Frame %d: x=[%d..%d] (mid=%.1f), y=[%d..%d]" % [f, min_x, max_x, (min_x+max_x)*0.5, min_y, max_y])
				
	# 2. Skeleton Archer
	var skel_path = "res://assets/musuh/skeleton/Skeleton_Archer/"
	var skel_files = ["Walk.png", "Hurt.png", "Dead.png"]
	for fname in skel_files:
		var p = ProjectSettings.globalize_path(skel_path + fname)
		var img = Image.load_from_file(p)
		if img:
			var w = img.get_width()
			var h = img.get_height()
			var frame_w = 128 if h == 128 else h
			var n = w / frame_w
			print("\nSkeleton %s: ukuran=%dx%d, jumlah_frame=%d (frame_size=%dx%d)" % [fname, w, h, n, frame_w, h])
			for f in range(n):
				var min_x = 999
				var max_x = -1
				var min_y = 999
				var max_y = -1
				for y in range(h):
					for x in range(f * frame_w, (f + 1) * frame_w):
						if img.get_pixel(x, y).a > 0.05:
							var lx = x - f * frame_w
							min_x = mini(min_x, lx)
							max_x = maxi(max_x, lx)
							min_y = mini(min_y, y)
							max_y = maxi(max_y, y)
				print("  Frame %d: x=[%d..%d] (mid=%.1f), y=[%d..%d]" % [f, min_x, max_x, (min_x+max_x)*0.5, min_y, max_y])
				
	quit(0)
