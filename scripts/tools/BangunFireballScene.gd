@tool
extends SceneTree

func _init() -> void:
	print("Membangun resource dan scene Fireball...")
	
	# 1. Gradient Texture
	var grad = Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.35, 0.7, 1.0])
	grad.colors = PackedColorArray([
		Color(1.0, 1.0, 0.8, 1.0),
		Color(1.0, 0.8, 0.15, 1.0),
		Color(1.0, 0.35, 0.05, 0.85),
		Color(0.8, 0.1, 0.0, 0.0)
	])
	
	var tex = GradientTexture2D.new()
	tex.gradient = grad
	tex.width = 32
	tex.height = 32
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	
	var res_path = "res://resources/texture_fireball.tres"
	var err = ResourceSaver.save(tex, res_path)
	if err != OK:
		printerr("Gagal simpan texture_fireball: ", err)
		quit(1)
		return
	print("OK: Simpan %s" % res_path)
	
	# 2. Scene Fireball
	var root = Node2D.new()
	root.name = "Fireball"
	root.z_index = 15
	root.set_script(load("res://scripts/Fireball.gd"))
	
	# Ekor Line2D
	var ekor = Line2D.new()
	ekor.name = "Ekor"
	ekor.width = 12.0
	var ekor_curve = Curve.new()
	ekor_curve.add_point(Vector2(0.0, 1.0))
	ekor_curve.add_point(Vector2(1.0, 0.1))
	ekor.width_curve = ekor_curve
	
	var ekor_grad = Gradient.new()
	ekor_grad.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
	ekor_grad.colors = PackedColorArray([
		Color(1.0, 0.8, 0.2, 0.9),
		Color(1.0, 0.4, 0.05, 0.6),
		Color(0.7, 0.1, 0.0, 0.0)
	])
	ekor.gradient = ekor_grad
	root.add_child(ekor)
	ekor.owner = root
	
	# Sprite2D
	var spr = Sprite2D.new()
	spr.name = "Sprite2D"
	spr.texture = load(res_path)
	root.add_child(spr)
	spr.owner = root
	
	var scn = PackedScene.new()
	err = scn.pack(root)
	if err != OK:
		printerr("Gagal pack Fireball: ", err)
		quit(1)
		return
		
	var scn_path = "res://scenes/objek/Fireball.tscn"
	err = ResourceSaver.save(scn, scn_path)
	if err != OK:
		printerr("Gagal simpan Fireball.tscn: ", err)
		quit(1)
		return
		
	print("OK: Berhasil membangun %s" % scn_path)
	quit(0)
