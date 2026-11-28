class_name TowerIDS
extends TowerBase

## Tower Kedua: IDS / IPS Tower (Tower Api / Furnace)
## Menggunakan aset resmi dari assets/tower-baru/PNG/:
## - Level 1:
##     * Base Tower: 12.png (Tungku merah muda & tiang kayu cokelat)
##     * Cincin Belakang: 8.png (Baja abu-abu gelap)
##     * Cincin Depan: 9.png (Baja abu-abu gelap)
##     * Api Siaga di Dalam Mangkuk: 35.png
##     * Proyektil: 35.png (Bola api memimpin ke depan)
##     * Efek Hit Partikel Plasma: 36.png - 39.png
## - Level 2:
##     * Base Tower: 13.png (Tiang garpu emas/kuning cerah)
##     * Cincin Belakang: 8.png
##     * Cincin Depan: 9.png
##     * Api Siaga: 35.png
## - Level 3 (FINAL):
##     * Base Tower: 14.png (Tiang garpu perak/abu-abu baja, basis merah keunguan)
##     * Cincin Belakang: 10.png (Tembaga / merah keunguan gelap)
##     * Cincin Depan: 11.png (Tembaga / merah keunguan gelap)
##     * Api Siaga: 35.png

# Preload Tekstur Resmi
const TEX_BASE_LV1 = preload("res://assets/tower-baru/PNG/12.png")
const TEX_RING_BELAKANG_LV1 = preload("res://assets/tower-baru/PNG/8.png")
const TEX_RING_DEPAN_LV1 = preload("res://assets/tower-baru/PNG/9.png")

const TEX_BASE_LV2 = preload("res://assets/tower-baru/PNG/13.png")
const TEX_RING_BELAKANG_LV2 = preload("res://assets/tower-baru/PNG/8.png")
const TEX_RING_DEPAN_LV2 = preload("res://assets/tower-baru/PNG/9.png")

const TEX_BASE_LV3 = preload("res://assets/tower-baru/PNG/14.png")
const TEX_RING_BELAKANG_LV3 = preload("res://assets/tower-baru/PNG/10.png")
const TEX_RING_DEPAN_LV3 = preload("res://assets/tower-baru/PNG/11.png")

const TEX_PELURU_PLASMA = preload("res://assets/tower-baru/PNG/35.png")

func _init() -> void:
	tower_type = "ANTIVIRUS"
	tower_name = "Antivirus"
	cost = 5
	color_theme = Color.WHITE
	level = 1
	base_damage = 25
	attack_range = 175.0
	fire_rate = 0.75
	idle_pelontar_y = -30.6
	recoil_pelontar_y = -22.0
	launch_pelontar_y = -64.0
	peluru_offset_y = -14.0
	skala_peluru_siaga = Vector2(0.75, 0.60)

func terapkan_visual_level() -> void:
	match level:
		1:
			attack_range = 175.0
			if base_sprite:
				base_sprite.texture = TEX_BASE_LV1
				base_sprite.position = Vector2(0, -28.0)
			if pelontar_belakang:
				pelontar_belakang.texture = TEX_RING_BELAKANG_LV1
			if pelontar_depan:
				pelontar_depan.texture = TEX_RING_DEPAN_LV1
		2:
			attack_range = 210.0
			if base_sprite:
				base_sprite.texture = TEX_BASE_LV2
				base_sprite.position = Vector2(0, -34.2)
			if pelontar_belakang:
				pelontar_belakang.texture = TEX_RING_BELAKANG_LV2
			if pelontar_depan:
				pelontar_depan.texture = TEX_RING_DEPAN_LV2
		3:
			attack_range = 280.0
			if base_sprite:
				base_sprite.texture = TEX_BASE_LV3
				base_sprite.position = Vector2(0, -34.2)
			if pelontar_belakang:
				pelontar_belakang.texture = TEX_RING_BELAKANG_LV3
			if pelontar_depan:
				pelontar_depan.texture = TEX_RING_DEPAN_LV3
			
	# Kunci posisi idle dan skala di semua level agar stabil dan tidak loncat/geser
	idle_pelontar_y = -30.6
	recoil_pelontar_y = -22.0
	launch_pelontar_y = -64.0
	peluru_offset_y = -14.0
	skala_peluru_siaga = Vector2(0.75, 0.60)
	
	if node_pelontar_aktif:
		node_pelontar_aktif.position = Vector2(0, idle_pelontar_y)
		node_pelontar_aktif.scale = Vector2(0.52, 0.52)
	if base_sprite:
		base_sprite.scale = Vector2(0.52, 0.52)
		base_sprite.z_index = 0
		base_sprite.z_as_relative = true
		base_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	if pelontar_belakang:
		pelontar_belakang.z_index = -1
		pelontar_belakang.z_as_relative = true
		pelontar_belakang.position = Vector2(0, -18.0)
		pelontar_belakang.scale = Vector2(1.08, 1.55)
		pelontar_belakang.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	if peluru_siaga_sprite:
		peluru_siaga_sprite.z_index = 0
		peluru_siaga_sprite.z_as_relative = true
		peluru_siaga_sprite.position = Vector2(0, -14.0)
		peluru_siaga_sprite.scale = skala_peluru_siaga
		peluru_siaga_sprite.visible = true
		peluru_siaga_sprite.modulate = Color(1.3, 1.15, 1.0)
		if peluru_siaga_sprite is Sprite2D:
			peluru_siaga_sprite.texture = TEX_PELURU_PLASMA
			peluru_siaga_sprite.flip_v = true
		if "texture_filter" in peluru_siaga_sprite:
			peluru_siaga_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	if pelontar_depan:
		pelontar_depan.z_index = 1
		pelontar_depan.z_as_relative = true
		pelontar_depan.position = Vector2.ZERO
		pelontar_depan.scale = Vector2.ONE
		pelontar_depan.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS

func terapkan_upgrade_stats() -> void:
	if level == 2:
		base_damage = 45
		attack_range = 210.0
		fire_rate = 0.60
	elif level == 3:
		base_damage = 70
		attack_range = 280.0
		fire_rate = 0.45
	perbarui_jangkauan_shape()
	terapkan_visual_level()

## Matriks Efektivitas Tower Antivirus:
## - SANGAT KUAT vs MALWARE & RANSOMWARE (damage 2x lipat)
## - LEMAH vs PHISHING & DDOS (damage lebih kecil)
func get_damage_multiplier(enemy_attack_type: String) -> float:
	var clean_type = enemy_attack_type.strip_edges().to_upper()
	if clean_type == "MALWARE" or clean_type == "RANSOMWARE":
		return 2.0
	if clean_type == "PHISHING" or clean_type == "DDOS":
		return 0.5
	return 1.0
