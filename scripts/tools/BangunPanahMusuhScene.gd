@tool
extends SceneTree

func _init() -> void:
	print("Membangun scene PanahMusuh.tscn...")
	var root = Node2D.new()
	root.name = "PanahMusuh"
	root.z_index = 15
	root.set_script(load("res://scripts/PanahMusuh.gd"))
	
	var spr = Sprite2D.new()
	spr.name = "Sprite2D"
	spr.texture = load("res://resources/texture_panah.tres")
	spr.centered = true
	spr.scale = Vector2(2.0, 2.0)
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	root.add_child(spr)
	spr.owner = root
	
	var scene = PackedScene.new()
	var err = scene.pack(root)
	if err != OK:
		printerr("Gagal pack PanahMusuh: ", err)
		quit(1)
		return
		
	var path_scene = "res://scenes/objek/PanahMusuh.tscn"
	err = ResourceSaver.save(scene, path_scene)
	if err != OK:
		printerr("Gagal simpan PanahMusuh.tscn: ", err)
		quit(1)
		return
		
	print("OK: Berhasil membangun %s" % path_scene)
	quit(0)
