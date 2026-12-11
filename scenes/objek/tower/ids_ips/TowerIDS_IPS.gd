class_name TowerIDS_IPS
extends TowerBase

## Tower Ketiga: Tower IDS / IPS (Intrusion Detection & Prevention System)
## Tower spesialis Level 3 untuk menangkal serangan Brute Force & SQL Injection.
## Menggunakan aset resmi dari assets/tower-baru/PNG/:
## - Level 1:
##     * Badan (Base Tower): 15.png
##     * Pelontar Belakang: 20.png
##     * Pelontar Depan: 21.png
##     * Peluru Siaga & Proyektil: 45.png
##     * Efek Serangan: 54.png - 61.png
## - Level 2:
##     * Badan: 16.png
##     * Pelontar Belakang: 22.png
##     * Pelontar Depan: 23.png
##     * Peluru & Efek: sama dengan level 1 (45.png & 54-61.png)
## - Level 3 (FINAL):
##     * Badan: 17.png
##     * Pelontar Belakang: 18.png
##     * Pelontar Depan: 19.png
##     * Peluru & Efek: sama dengan level 1 (45.png & 54-61.png)

# Preload Tekstur Resmi
const TEX_BASE_LV1 = preload("res://assets/tower-baru/PNG/15.png")
const TEX_RING_BELAKANG_LV1 = preload("res://assets/tower-baru/PNG/20.png")
const TEX_RING_DEPAN_LV1 = preload("res://assets/tower-baru/PNG/21.png")

const TEX_BASE_LV2 = preload("res://assets/tower-baru/PNG/16.png")
const TEX_RING_BELAKANG_LV2 = preload("res://assets/tower-baru/PNG/22.png")
const TEX_RING_DEPAN_LV2 = preload("res://assets/tower-baru/PNG/23.png")

const TEX_BASE_LV3 = preload("res://assets/tower-baru/PNG/17.png")
const TEX_RING_BELAKANG_LV3 = preload("res://assets/tower-baru/PNG/18.png")
const TEX_RING_DEPAN_LV3 = preload("res://assets/tower-baru/PNG/19.png")

const TEX_PELURU = preload("res://assets/tower-baru/PNG/45.png")

func _init() -> void:
	tower_type = "IDS_IPS"
	tower_name = "Tower IDS / IPS"
	cost = 5
	color_theme = Color.WHITE
	level = 1
	base_damage = 35
	attack_range = 180.0
	fire_rate = 0.80
	
	idle_pelontar_y = -22.0
	recoil_pelontar_y = -16.0
	launch_pelontar_y = -64.0
	peluru_offset_y = -6.0
	skala_peluru_siaga = Vector2(0.42, 0.42)

func terapkan_visual_level() -> void:
	match level:
		1:
			attack_range = 180.0
			if base_sprite:
				base_sprite.texture = TEX_BASE_LV1
			if pelontar_belakang:
				pelontar_belakang.texture = TEX_RING_BELAKANG_LV1
			if pelontar_depan:
				pelontar_depan.texture = TEX_RING_DEPAN_LV1
		2:
			attack_range = 220.0
			if base_sprite:
				base_sprite.texture = TEX_BASE_LV2
			if pelontar_belakang:
				pelontar_belakang.texture = TEX_RING_BELAKANG_LV2
			if pelontar_depan:
				pelontar_depan.texture = TEX_RING_DEPAN_LV2
		3:
			attack_range = 280.0
			if base_sprite:
				base_sprite.texture = TEX_BASE_LV3
			if pelontar_belakang:
				pelontar_belakang.texture = TEX_RING_BELAKANG_LV3
			if pelontar_depan:
				pelontar_depan.texture = TEX_RING_DEPAN_LV3
			
	# Samakan gerak melontar dengan Tower Firewall dan Antivirus
	idle_pelontar_y = -22.0
	recoil_pelontar_y = -16.0
	launch_pelontar_y = -64.0
	peluru_offset_y = -6.0
	skala_peluru_siaga = Vector2(0.42, 0.42)

	if node_pelontar_aktif:
		node_pelontar_aktif.position = Vector2(0, idle_pelontar_y)
		node_pelontar_aktif.scale = Vector2(0.52, 0.52)
		
	if base_sprite:
		base_sprite.scale = Vector2(0.52, 0.52)
		base_sprite.position = Vector2(0, -30.0)
		base_sprite.z_index = 0
		base_sprite.z_as_relative = true
		base_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		
	if pelontar_belakang:
		pelontar_belakang.position = Vector2(0, -8.0)
		pelontar_belakang.z_index = -1
		pelontar_belakang.z_as_relative = true
		pelontar_belakang.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		
	if pelontar_depan:
		pelontar_depan.position = Vector2(0, 8.0)
		pelontar_depan.z_index = 2
		pelontar_depan.z_as_relative = true
		pelontar_depan.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		
	if peluru_siaga_sprite:
		peluru_siaga_sprite.texture = TEX_PELURU
		peluru_siaga_sprite.scale = skala_peluru_siaga
		peluru_siaga_sprite.z_index = 1
		peluru_siaga_sprite.z_as_relative = true
		peluru_siaga_sprite.position = Vector2(0, peluru_offset_y)
		peluru_siaga_sprite.visible = true
		peluru_siaga_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS

func terapkan_upgrade_stats() -> void:
	if level == 2:
		base_damage = 60
		attack_range = 220.0
		fire_rate = 0.65
	elif level == 3:
		base_damage = 95
		attack_range = 280.0
		fire_rate = 0.50
	perbarui_jangkauan_shape()
	terapkan_visual_level()

## Efektivitas Tower IDS/IPS:
## Sangat efektif (2.0x Damage) melawan serangan Level 3: BRUTE FORCE & SQL INJECTION.
func get_damage_multiplier(enemy_attack_type: String) -> float:
	var clean_type = enemy_attack_type.strip_edges().to_upper()
	if clean_type == "BRUTE_FORCE" or clean_type == "SQL_INJECTION":
		return 2.0
	elif clean_type == "MALWARE" or clean_type == "RANSOMWARE":
		return 1.0
	elif clean_type == "PHISHING" or clean_type == "DDOS":
		return 0.75
	return 1.0
