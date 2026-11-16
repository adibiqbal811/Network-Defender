@tool
extends SceneTree

func _init() -> void:
	print("=== ANALISIS ASET FASE 3 ===")
	
	# 1. Skeleton Archer attack animations
	var skel_dir = "res://assets/musuh/skeleton/Skeleton_Archer/"
	var anim_files = ["Shot_1.png", "Shot_2.png", "Attack_1.png", "Attack_2.png", "Attack_3.png"]
	for fname in anim_files:
		var p = ProjectSettings.globalize_path(skel_dir + fname)
		var img = Image.load_from_file(p)
		if img:
			var w = img.get_width()
			var h = img.get_height()
			var frame_w = 128 if h == 128 else h
			var n = w / frame_w
			print("\nSkeleton %s: ukuran=%dx%d, frame_count=%d (frame_size=%dx%d)" % [fname, w, h, n, frame_w, h])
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
				
	# 2. Skeleton Archer Arrow.png
	var p_arrow = ProjectSettings.globalize_path(skel_dir + "Arrow.png")
	var img_arrow = Image.load_from_file(p_arrow)
	if img_arrow:
		var w = img_arrow.get_width()
		var h = img_arrow.get_height()
		print("\nArrow.png: ukuran=%dx%d" % [w, h])
		var min_x = 999
		var max_x = -1
		var min_y = 999
		var max_y = -1
		for y in range(h):
			for x in range(w):
				if img_arrow.get_pixel(x, y).a > 0.05:
					min_x = mini(min_x, x)
					max_x = maxi(max_x, x)
					min_y = mini(min_y, y)
					max_y = maxi(max_y, y)
		print("  Opaque bounding box: x=[%d..%d] (lebar=%d), y=[%d..%d] (tinggi=%d)" % [min_x, max_x, max_x - min_x + 1, min_y, max_y, max_y - min_y + 1])
		
	# 3. Fire Wizard Hurt.png & Dead.png
	var wiz_dir = "res://assets/prajurit-tower/wizard/Fire Wizard/"
	var wiz_files = ["Hurt.png", "Dead.png"]
	for fname in wiz_files:
		var p = ProjectSettings.globalize_path(wiz_dir + fname)
		var img = Image.load_from_file(p)
		if img:
			var w = img.get_width()
			var h = img.get_height()
			var frame_w = 128 if h == 128 else h
			var n = w / frame_w
			print("\nWizard %s: ukuran=%dx%d, frame_count=%d (frame_size=%dx%d)" % [fname, w, h, n, frame_w, h])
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
