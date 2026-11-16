@tool
extends SceneTree

func _init() -> void:
	print("Membangun scene TowerFirewall.tscn...")
	
	var root = Node2D.new()
	root.name = "TowerFirewall"
	root.y_sort_enabled = true
	
	# 1. Badan (3.png di belakang)
	var badan = Sprite2D.new()
	badan.name = "Badan"
	badan.texture = load("res://assets/tower-baru/PNG/3.png")
	badan.centered = true
	badan.position = Vector2(0, -88.5)
	badan.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	root.add_child(badan)
	badan.owner = root
	
	# 2. Pelat (1.png di depan)
	var pelat = Sprite2D.new()
	pelat.name = "Pelat"
	pelat.texture = load("res://assets/tower-baru/PNG/1.png")
	pelat.centered = true
	pelat.position = Vector2(0, -177.0)
	pelat.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	root.add_child(pelat)
	pelat.owner = root
	
	# 3. TitikTembak (Marker2D di tengah pelat bagian atas)
	var titik_tembak = Marker2D.new()
	titik_tembak.name = "TitikTembak"
	titik_tembak.position = Vector2(0, -190.0)
	root.add_child(titik_tembak)
	titik_tembak.owner = root
	
	var scene = PackedScene.new()
	var err = scene.pack(root)
	if err != OK:
		printerr("Gagal pack TowerFirewall: ", err)
		quit(1)
		return
		
	var path_scene = "res://scenes/objek/TowerFirewall.tscn"
	err = ResourceSaver.save(scene, path_scene)
	if err != OK:
		printerr("Gagal simpan TowerFirewall.tscn: ", err)
		quit(1)
		return
		
	print("OK: Berhasil membangun %s" % path_scene)
	quit(0)
