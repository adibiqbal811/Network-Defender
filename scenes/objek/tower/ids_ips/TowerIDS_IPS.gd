class_name TowerIDS_IPS
extends TowerBase

## Tower Ketiga: IDS / IPS Tower (Intrusion Detection & Prevention System)
## Menggunakan aset resmi dari assets/tower-baru/PNG/ (nomor 15 sampai 23 serta 29 sampai 34):
## - Level 1:
##     * Base Tower: 15.png (Alas perunggu/kayu + 2 tiang elektroda sensor)
##     * Cincin Belakang: 20.png (Cincin setengah lingkaran halus belakang, z_index: -1)
##     * Cincin Depan: 21.png (Cincin setengah lingkaran halus depan, z_index: 1)
##     * Peluru Siaga: 29.png (Batu pelontar besar HD persis foto referensi user, z_index: 0)
## - Level 2:
##     * Base Tower: 16.png (Badge pelindung bertanduk)
##     * Cincin Belakang: 22.png (Cincin bertaji/studs)
##     * Cincin Depan: 23.png (Cincin duri tajam depan)
##     * Peluru Siaga: 29.png
## - Level 3 (FINAL):
##     * Base Tower: 17.png (Alas berduri penuh + tiang bertaring atas)
##     * Cincin Belakang: 18.png (Cincin bertaring atas)
##     * Cincin Depan: 19.png (Cincin bertaring bawah tebal)
##     * Peluru Siaga: 29.png
## - Proyektil & Efek Benturan:
##     * Proyektil Terbang: 30.png (Melengkung parabola dinamis)
##     * Efek Pecahan Batu: 31.png - 34.png (Animasi batu terbelah & debu serpihan meledak)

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

const TEX_PELURU_BATU = preload("res://assets/tower-baru/PNG/29.png")

func _init() -> void:
	tower_type = "IDS_IPS"
	tower_name = "IDS/IPS"
	cost = 5
	color_theme = Color("#00E5FF")
	level = 1
	base_damage = 30
	attack_range = 180.0
	fire_rate = 0.80
	
	idle_pelontar_y = -25.0
	recoil_pelontar_y = -15.0
	launch_pelontar_y = -60.0
	peluru_offset_y = -35.5
	skala_peluru_siaga = Vector2.ONE

func terapkan_visual_level() -> void:
	match level:
		1:
			attack_range = 180.0
			idle_pelontar_y = -25.0
			recoil_pelontar_y = -15.0
			launch_pelontar_y = -60.0
			peluru_offset_y = -35.5
			if base_sprite:
				base_sprite.texture = TEX_BASE_LV1
				base_sprite.position = Vector2(0, -32.0)
			if pelontar_belakang:
				pelontar_belakang.texture = TEX_RING_BELAKANG_LV1
				pelontar_belakang.position = Vector2(0, -32.5)
			if pelontar_depan:
				pelontar_depan.texture = TEX_RING_DEPAN_LV1
				pelontar_depan.position = Vector2(0, 0)
			if peluru_siaga_sprite:
				peluru_siaga_sprite.position = Vector2(0, -35.5)
		2:
			attack_range = 220.0
			idle_pelontar_y = -26.5
			recoil_pelontar_y = -16.5
			launch_pelontar_y = -61.5
			peluru_offset_y = -32.0
			if base_sprite:
				base_sprite.texture = TEX_BASE_LV2
				base_sprite.position = Vector2(0, -32.0)
			if pelontar_belakang:
				pelontar_belakang.texture = TEX_RING_BELAKANG_LV2
				pelontar_belakang.position = Vector2(0, -30.5)
			if pelontar_depan:
				pelontar_depan.texture = TEX_RING_DEPAN_LV2
				pelontar_depan.position = Vector2(0, 0)
			if peluru_siaga_sprite:
				peluru_siaga_sprite.position = Vector2(0, -32.0)
		3:
			attack_range = 290.0
			idle_pelontar_y = -22.4
			recoil_pelontar_y = -12.4
			launch_pelontar_y = -57.4
			peluru_offset_y = -33.5
			if base_sprite:
				base_sprite.texture = TEX_BASE_LV3
				base_sprite.position = Vector2(0, -32.0)
			if pelontar_belakang:
				pelontar_belakang.texture = TEX_RING_BELAKANG_LV3
				pelontar_belakang.position = Vector2(0, -33.0)
			if pelontar_depan:
				pelontar_depan.texture = TEX_RING_DEPAN_LV3
				pelontar_depan.position = Vector2(0, 0)
			if peluru_siaga_sprite:
				peluru_siaga_sprite.position = Vector2(0, -33.5)
			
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
		pelontar_belakang.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		
	if pelontar_depan:
		pelontar_depan.z_index = 2
		pelontar_depan.z_as_relative = true
		pelontar_depan.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		
	if peluru_siaga_sprite:
		peluru_siaga_sprite.texture = TEX_PELURU_BATU
		peluru_siaga_sprite.scale = skala_peluru_siaga
		peluru_siaga_sprite.z_index = 1
		peluru_siaga_sprite.z_as_relative = true
		peluru_siaga_sprite.position = Vector2(0, peluru_offset_y)
		peluru_siaga_sprite.visible = true
		peluru_siaga_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS

func terapkan_upgrade_stats() -> void:
	if level == 2:
		base_damage = 55
		attack_range = 220.0
		fire_rate = 0.65
	elif level == 3:
		base_damage = 90
		attack_range = 290.0
		fire_rate = 0.50
	perbarui_jangkauan_shape()
	terapkan_visual_level()

func get_damage_multiplier(_enemy_attack_type: String) -> float:
	return 1.25
