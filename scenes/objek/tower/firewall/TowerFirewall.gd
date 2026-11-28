class_name TowerFirewall
extends TowerBase

## Tower Pertama: Firewall Tower (Tower Batu)
## Menggunakan aset resmi dari assets/tower-baru/PNG/:
## - Level 1:
##     * Base Tower: 3.png (alas batu + 2 tiang kayu)
##     * Platform Belakang: 1.png (lapisan belakang tiang, z_index = 0)
##     * Platform Depan: 2.png (lapisan depan tiang, z_index = 2)
##     * Peluru Siaga & Proyektil: 40.png (batu bulat berduri HD, z_index = 3)
##     * Efek Hit Ledakan Serpihan: 41.png - 44.png
## - Level 2:
##     * Base Tower: 6.png
##     * Cincin Belakang: 4.png
##     * Cincin Depan: 5.png
##     * Peluru: 40.png
## - Level 3 (FINAL):
##     * Base Tower: 7.png
##     * Cincin Belakang: 4.png
##     * Cincin Depan: 5.png
##     * Peluru: 40.png

# Preload Tekstur Resmi
const TEX_BASE_LV1 = preload("res://assets/tower-baru/PNG/3.png")
const TEX_RING_BELAKANG_LV1 = preload("res://assets/tower-baru/PNG/1.png")
const TEX_RING_DEPAN_LV1 = preload("res://assets/tower-baru/PNG/2.png")

const TEX_BASE_LV2 = preload("res://assets/tower-baru/PNG/6.png")
const TEX_RING_BELAKANG_LV2 = preload("res://assets/tower-baru/PNG/4.png")
const TEX_RING_DEPAN_LV2 = preload("res://assets/tower-baru/PNG/5.png")

const TEX_BASE_LV3 = preload("res://assets/tower-baru/PNG/7.png")
const TEX_RING_BELAKANG_LV3 = preload("res://assets/tower-baru/PNG/4.png")
const TEX_RING_DEPAN_LV3 = preload("res://assets/tower-baru/PNG/5.png")

const TEX_PELURU_BATU = preload("res://assets/tower-baru/PNG/40.png")

func _init() -> void:
	tower_type = "FIREWALL"
	tower_name = "Firewall"
	cost = 5
	color_theme = Color.WHITE
	level = 1
	base_damage = 30
	attack_range = 160.0
	fire_rate = 0.85
	idle_pelontar_y = -22.0
	recoil_pelontar_y = -16.0
	launch_pelontar_y = -64.0
	peluru_offset_y = -5.5
	skala_peluru_siaga = Vector2.ONE

func terapkan_visual_level() -> void:
	match level:
		1:
			attack_range = 160.0
			if base_sprite:
				base_sprite.texture = TEX_BASE_LV1
				base_sprite.position = Vector2(0, -28.0)
			if pelontar_belakang:
				pelontar_belakang.texture = TEX_RING_BELAKANG_LV1
			if pelontar_depan:
				pelontar_depan.texture = TEX_RING_DEPAN_LV1
		2:
			attack_range = 190.0
			if base_sprite:
				base_sprite.texture = TEX_BASE_LV2
				base_sprite.position = Vector2(0, -30.6)
			if pelontar_belakang:
				pelontar_belakang.texture = TEX_RING_BELAKANG_LV2
			if pelontar_depan:
				pelontar_depan.texture = TEX_RING_DEPAN_LV2
		3:
			attack_range = 250.0
			if base_sprite:
				base_sprite.texture = TEX_BASE_LV3
				base_sprite.position = Vector2(0, -30.6)
			if pelontar_belakang:
				pelontar_belakang.texture = TEX_RING_BELAKANG_LV3
			if pelontar_depan:
				pelontar_depan.texture = TEX_RING_DEPAN_LV3
			
	# Kunci posisi idle dan skala di semua level agar stabil dan tidak loncat/geser
	idle_pelontar_y = -22.0
	recoil_pelontar_y = -16.0
	launch_pelontar_y = -64.0
	peluru_offset_y = -5.5
	skala_peluru_siaga = Vector2.ONE
	
	if node_pelontar_aktif:
		node_pelontar_aktif.position = Vector2(0, idle_pelontar_y)
		node_pelontar_aktif.scale = Vector2(0.52, 0.52)
	if base_sprite:
		base_sprite.scale = Vector2(0.52, 0.52)
		base_sprite.z_as_relative = true
		base_sprite.z_index = 0
		base_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	if pelontar_belakang:
		pelontar_belakang.z_as_relative = true
		pelontar_belakang.z_index = -1
		pelontar_belakang.position = Vector2(0, -9.5)
		pelontar_belakang.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	if pelontar_depan:
		pelontar_depan.z_as_relative = true
		pelontar_depan.z_index = 1
		pelontar_depan.position = Vector2(0, 9.5)
		pelontar_depan.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	if peluru_siaga_sprite:
		peluru_siaga_sprite.z_as_relative = true
		peluru_siaga_sprite.z_index = 2
		peluru_siaga_sprite.position = Vector2(0, -5.5)
		peluru_siaga_sprite.scale = skala_peluru_siaga
		peluru_siaga_sprite.visible = true
		peluru_siaga_sprite.modulate = Color.WHITE
		if peluru_siaga_sprite is Sprite2D:
			peluru_siaga_sprite.texture = TEX_PELURU_BATU
		if "texture_filter" in peluru_siaga_sprite:
			peluru_siaga_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS

func terapkan_upgrade_stats() -> void:
	if level == 2:
		base_damage = 50
		attack_range = 190.0
		fire_rate = 0.70
	elif level == 3:
		base_damage = 80
		attack_range = 250.0
		fire_rate = 0.60
	perbarui_jangkauan_shape()
	terapkan_visual_level()

func get_damage_multiplier(enemy_attack_type: String) -> float:
	var clean_type = enemy_attack_type.strip_edges().to_upper()
	if clean_type == "PHISHING" or clean_type == "DDOS":
		return 2.0
	# Brute Force & SQL Injection masih netral. Tower konter-nya menyusul.
	if clean_type == "BRUTE_FORCE" or clean_type == "SQL_INJECTION":
		return 1.0
	return 0.5
