@tool
extends SceneTree

func _init() -> void:
	print("=== MEMPERBARUI SPRITEFRAMES FASE 2 ===")
	
	# 1. Update frames_phishing.tres (Skeleton Archer)
	var path_phishing = "res://resources/frames_phishing.tres"
	var sf_phishing = load(path_phishing) as SpriteFrames
	if not sf_phishing:
		printerr("Gagal memuat frames_phishing.tres")
		quit(1)
		return
		
	var tex_hurt = load("res://assets/musuh/skeleton/Skeleton_Archer/Hurt.png") as Texture2D
	var tex_dead = load("res://assets/musuh/skeleton/Skeleton_Archer/Dead.png") as Texture2D
	
	# Animasi hurt (2 frame, 128x128)
	if not sf_phishing.has_animation("hurt"):
		sf_phishing.add_animation("hurt")
	sf_phishing.set_animation_loop("hurt", false)
	sf_phishing.set_animation_speed("hurt", 8.0)
	sf_phishing.clear("hurt")
	for i in range(2):
		var at = AtlasTexture.new()
		at.atlas = tex_hurt
		at.region = Rect2(i * 128, 0, 128, 128)
		sf_phishing.add_frame("hurt", at)
		
	# Animasi dead (5 frame, 128x128)
	if not sf_phishing.has_animation("dead"):
		sf_phishing.add_animation("dead")
	sf_phishing.set_animation_loop("dead", false)
	sf_phishing.set_animation_speed("dead", 8.0)
	sf_phishing.clear("dead")
	for i in range(5):
		var at = AtlasTexture.new()
		at.atlas = tex_dead
		at.region = Rect2(i * 128, 0, 128, 128)
		sf_phishing.add_frame("dead", at)
		
	var err1 = ResourceSaver.save(sf_phishing, path_phishing)
	if err1 != OK:
		printerr("Gagal menyimpan frames_phishing.tres: ", err1)
		quit(1)
		return
	print("OK: frames_phishing.tres berhasil diperbarui dengan animasi hurt dan dead.")
	
	# 2. Update frames_prajurit.tres (Fire Wizard)
	var path_prajurit = "res://resources/frames_prajurit.tres"
	var sf_prajurit = load(path_prajurit) as SpriteFrames
	if not sf_prajurit:
		printerr("Gagal memuat frames_prajurit.tres")
		quit(1)
		return
		
	var tex_pisau = load("res://assets/prajurit-tower/wizard/Fire Wizard/Attack_2.png") as Texture2D
	var tex_fireball = load("res://assets/prajurit-tower/wizard/Fire Wizard/Fireball.png") as Texture2D
	
	# Animasi pisau (4 frame, 128x128)
	if not sf_prajurit.has_animation("pisau"):
		sf_prajurit.add_animation("pisau")
	sf_prajurit.set_animation_loop("pisau", false)
	sf_prajurit.set_animation_speed("pisau", 8.0)
	sf_prajurit.clear("pisau")
	for i in range(4):
		var at = AtlasTexture.new()
		at.atlas = tex_pisau
		at.region = Rect2(i * 128, 0, 128, 128)
		sf_prajurit.add_frame("pisau", at)
		
	# Animasi fireball (8 frame, 128x128)
	if not sf_prajurit.has_animation("fireball"):
		sf_prajurit.add_animation("fireball")
	sf_prajurit.set_animation_loop("fireball", false)
	sf_prajurit.set_animation_speed("fireball", 10.0)
	sf_prajurit.clear("fireball")
	for i in range(8):
		var at = AtlasTexture.new()
		at.atlas = tex_fireball
		at.region = Rect2(i * 128, 0, 128, 128)
		sf_prajurit.add_frame("fireball", at)
		
	var err2 = ResourceSaver.save(sf_prajurit, path_prajurit)
	if err2 != OK:
		printerr("Gagal menyimpan frames_prajurit.tres: ", err2)
		quit(1)
		return
	print("OK: frames_prajurit.tres berhasil diperbarui dengan animasi pisau dan fireball.")
	
	quit(0)
