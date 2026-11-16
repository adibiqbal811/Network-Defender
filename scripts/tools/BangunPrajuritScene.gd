@tool
extends SceneTree

func _init() -> void:
	print("Membangun scene Prajurit.tscn...")
	var root = Node2D.new()
	root.name = "Prajurit"
	root.y_sort_enabled = true
	root.z_index = 9
	root.set_script(load("res://scripts/Prajurit.gd"))
	root.add_to_group("prajurit")
	
	var spr = AnimatedSprite2D.new()
	spr.name = "AnimatedSprite2D"
	spr.sprite_frames = load("res://resources/frames_prajurit.tres")
	spr.animation = &"idle"
	spr.autoplay = "idle"
	spr.offset = Vector2(0, -64)
	var s = 44.0 / 66.0
	spr.scale = Vector2(s, s)
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	root.add_child(spr)
	spr.owner = root
	
	var bar_hp = Node2D.new()
	bar_hp.name = "BarHP"
	bar_hp.position = Vector2(0, -48)
	root.add_child(bar_hp)
	bar_hp.owner = root
	
	var latar = ColorRect.new()
	latar.name = "Latar"
	latar.position = Vector2(-17, -3)
	latar.size = Vector2(34, 6)
	latar.color = Color(0.08, 0.08, 0.12, 0.85)
	bar_hp.add_child(latar)
	latar.owner = root
	
	var isi = ColorRect.new()
	isi.name = "Isi"
	isi.position = Vector2(1, 1)
	isi.size = Vector2(32, 4)
	isi.color = Color(0.2, 0.85, 0.3, 1.0)
	latar.add_child(isi)
	isi.owner = root
	
	var sasaran = Marker2D.new()
	sasaran.name = "TitikSasaran"
	sasaran.position = Vector2(0, -22)
	root.add_child(sasaran)
	sasaran.owner = root
	
	var scene = PackedScene.new()
	var err = scene.pack(root)
	if err != OK:
		printerr("Gagal pack scene: ", err)
		quit(1)
		return
		
	err = ResourceSaver.save(scene, "res://scenes/objek/Prajurit.tscn")
	if err != OK:
		printerr("Gagal simpan scene: ", err)
		quit(1)
		return
		
	print("Sukses menyimpan res://scenes/objek/Prajurit.tscn!")
	quit(0)
