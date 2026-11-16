@tool
extends SceneTree

func _init() -> void:
	print("=== MEMPERBARUI RESOURCE SPRITEFRAMES FASE 3 ===")
	
	# 1. frames_phishing.tres (Skeleton Archer)
	var path_skel = "res://resources/frames_phishing.tres"
	var sf_skel = load(path_skel) as SpriteFrames
	if not sf_skel:
		printerr("Gagal memuat frames_phishing.tres")
		quit(1)
		return
		
	var tex_shot1 = load("res://assets/musuh/skeleton/Skeleton_Archer/Shot_1.png") as Texture2D
	if not sf_skel.has_animation("serang"):
		sf_skel.add_animation("serang")
	sf_skel.set_animation_loop("serang", false)
	sf_skel.set_animation_speed("serang", 10.0)
	sf_skel.clear("serang")
	for i in range(15):
		var at = AtlasTexture.new()
		at.atlas = tex_shot1
		at.region = Rect2(i * 128, 0, 128, 128)
		sf_skel.add_frame("serang", at)
		
	var err1 = ResourceSaver.save(sf_skel, path_skel)
	if err1 != OK:
		printerr("Gagal menyimpan frames_phishing.tres: ", err1)
		quit(1)
		return
	print("OK: frames_phishing.tres berhasil ditambahkan animasi 'serang' (15 frame).")
	
	# 2. frames_prajurit.tres (Fire Wizard)
	var path_wiz = "res://resources/frames_prajurit.tres"
	var sf_wiz = load(path_wiz) as SpriteFrames
	if not sf_wiz:
		printerr("Gagal memuat frames_prajurit.tres")
		quit(1)
		return
		
	var tex_hurt = load("res://assets/prajurit-tower/wizard/Fire Wizard/Hurt.png") as Texture2D
	var tex_dead = load("res://assets/prajurit-tower/wizard/Fire Wizard/Dead.png") as Texture2D
	
	# Animasi hurt (3 frame, 128x128)
	if not sf_wiz.has_animation("hurt"):
		sf_wiz.add_animation("hurt")
	sf_wiz.set_animation_loop("hurt", false)
	sf_wiz.set_animation_speed("hurt", 8.0)
	sf_wiz.clear("hurt")
	for i in range(3):
		var at = AtlasTexture.new()
		at.atlas = tex_hurt
		at.region = Rect2(i * 128, 0, 128, 128)
		sf_wiz.add_frame("hurt", at)
		
	# Animasi dead (6 frame, 128x128)
	if not sf_wiz.has_animation("dead"):
		sf_wiz.add_animation("dead")
	sf_wiz.set_animation_loop("dead", false)
	sf_wiz.set_animation_speed("dead", 8.0)
	sf_wiz.clear("dead")
	for i in range(6):
		var at = AtlasTexture.new()
		at.atlas = tex_dead
		at.region = Rect2(i * 128, 0, 128, 128)
		sf_wiz.add_frame("dead", at)
		
	var err2 = ResourceSaver.save(sf_wiz, path_wiz)
	if err2 != OK:
		printerr("Gagal menyimpan frames_prajurit.tres: ", err2)
		quit(1)
		return
	print("OK: frames_prajurit.tres berhasil ditambahkan animasi 'hurt' (3 frame) dan 'dead' (6 frame).")
	
	# 3. Buat texture_panah.tres dari Arrow.png (AtlasTexture region Rect2(2, 23, 45, 3))
	var tex_arrow_atlas = AtlasTexture.new()
	tex_arrow_atlas.atlas = load("res://assets/musuh/skeleton/Skeleton_Archer/Arrow.png")
	tex_arrow_atlas.region = Rect2(2, 23, 45, 3)
	var err3 = ResourceSaver.save(tex_arrow_atlas, "res://resources/texture_panah.tres")
	if err3 != OK:
		printerr("Gagal menyimpan texture_panah.tres: ", err3)
		quit(1)
		return
	print("OK: texture_panah.tres berhasil dibuat dari Arrow.png dengan region Rect2(2, 23, 45, 3).")
	
	quit(0)
