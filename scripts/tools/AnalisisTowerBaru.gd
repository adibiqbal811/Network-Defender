@tool
extends SceneTree

func _init() -> void:
	print("=== ANALISIS ASET TOWER BARU ===")
	
	# 1. Cek file-file di assets/tower-baru/PNG/
	var dir_png = "res://assets/tower-baru/PNG/"
	for num in [1, 2, 3, 4, 5, 6, 7]:
		var path = dir_png + "%d.png" % num
		var global_p = ProjectSettings.globalize_path(path)
		var img = Image.load_from_file(global_p)
		if img:
			var w = img.get_width()
			var h = img.get_height()
			var min_x = 999
			var max_x = -1
			var min_y = 999
			var max_y = -1
			for y in range(h):
				for x in range(w):
					if img.get_pixel(x, y).a > 0.01:
						min_x = mini(min_x, x)
						max_x = maxi(max_x, x)
						min_y = mini(min_y, y)
						max_y = maxi(max_y, y)
			print("File %d.png: ukuran=%dx%d, opaque bbox: x=[%d..%d] (lebar=%d), y=[%d..%d] (tinggi=%d)" % [
				num, w, h, min_x, max_x, (max_x - min_x + 1) if max_x >= 0 else 0,
				min_y, max_y, (max_y - min_y + 1) if max_y >= 0 else 0
			])
		else:
			print("File %d.png: TIDAK BISA DIBUKA!" % num)
			
	# 2. Cek tower_preview.png.png
	var p_preview = ProjectSettings.globalize_path("res://references/tower_preview.png.png")
	var img_prev = Image.load_from_file(p_preview)
	if img_prev:
		print("\ntower_preview.png.png: ukuran=%dx%d" % [img_prev.get_width(), img_prev.get_height()])
	else:
		print("\ntower_preview: GAGAL DIBUKA!")
		
	# 3. Cek bantalan di SlotTower
	var p_slot = "res://scenes/objek/SlotTower.tscn"
	var scn_slot = load(p_slot) as PackedScene
	if scn_slot:
		var slot_inst = scn_slot.instantiate()
		var spr_bantalan = slot_inst.find_child("Bantalan", true, false) as Sprite2D
		if spr_bantalan and spr_bantalan.texture:
			var tex_p = spr_bantalan.texture.resource_path
			var img_b = Image.load_from_file(ProjectSettings.globalize_path(tex_p))
			if img_b:
				var min_x = 999
				var max_x = -1
				var min_y = 999
				var max_y = -1
				for y in range(img_b.get_height()):
					for x in range(img_b.get_width()):
						if img_b.get_pixel(x, y).a > 0.01:
							min_x = mini(min_x, x)
							max_x = maxi(max_x, x)
							min_y = mini(min_y, y)
							max_y = maxi(max_y, y)
				print("\nBantalan SlotTower (%s): ukuran=%dx%d, scale=%s, opaque bbox: x=[%d..%d] (lebar=%d), y=[%d..%d] (tinggi=%d)" % [
					tex_p, img_b.get_width(), img_b.get_height(), spr_bantalan.scale,
					min_x, max_x, max_x - min_x + 1, min_y, max_y, max_y - min_y + 1
				])
				var lebar_efektif = (max_x - min_x + 1) * spr_bantalan.scale.x
				var tinggi_efektif = (max_y - min_y + 1) * spr_bantalan.scale.y
				print("  Ukuran efektif bantalan di layar: lebar=%.2f px, tinggi=%.2f px" % [lebar_efektif, tinggi_efektif])
	quit(0)
