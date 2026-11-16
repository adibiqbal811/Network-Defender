extends Node2D

@export var kecepatan: float = 420.0
@export var kecepatan_putar: float = 15.0 # Kecepatan putar bola besi saat terbang (radian/detik)
@export var skala_peluru: float = 0.52 # Skala visual agar tinggi tampil ~16-18 px (tekstur 40x32 -> 20.8x16.6 px)
@export var tinggi_lengkung: float = 24.0 # Puncak tinggi parabola lengkungan ke atas (px)
@export var scene_efek_hit: PackedScene = preload("res://scenes/objek/EfekHitBesi.tscn")

var damage: int = 10
var target: Node2D = null
var target_terakhir_pos: Vector2 = Vector2.ZERO
var sudah_meledak: bool = false
var posisi_awal: Vector2 = Vector2.ZERO
var jarak_total_awal: float = 1.0

@onready var sprite: Sprite2D = $Sprite2D
@onready var partikel: CPUParticles2D = get_node_or_null("JejakPartikel")

func _ready() -> void:
	z_index = 15
	posisi_awal = global_position
	
	if is_instance_valid(target):
		target_terakhir_pos = _ambil_posisi_target()
	else:
		target_terakhir_pos = global_position
		
	jarak_total_awal = max(posisi_awal.distance_to(target_terakhir_pos), 1.0)
	
	if sprite:
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sprite.scale = Vector2(skala_peluru, skala_peluru)
		sprite.centered = true

func _ambil_posisi_target() -> Vector2:
	if not is_instance_valid(target):
		return target_terakhir_pos
	if target.has_method("get_posisi_sasaran"):
		return target.get_posisi_sasaran()
	if "titik_sasaran" in target and target.titik_sasaran:
		return target.titik_sasaran.global_position
	return target.global_position

func _process(delta: float) -> void:
	if sudah_meledak:
		return
		
	# Update target position jika target masih valid dan belum mati
	var target_aktif = false
	if is_instance_valid(target) and ("sudah_mati" in target) and not target.sudah_mati:
		target_terakhir_pos = _ambil_posisi_target()
		target_aktif = true
		
	# Pergerakan translasi dasar homing menuju sasaran
	var arah = (target_terakhir_pos - global_position).normalized()
	var jarak_sisa = global_position.distance_to(target_terakhir_pos)
	var langkah = kecepatan * delta
	
	# Perbarui jarak total awal jika musuh menjauh
	if jarak_sisa > jarak_total_awal:
		jarak_total_awal = jarak_sisa
		
	# Hitung tinggi parabola lengkungan ke atas di tengah lintasan (t: 0.0 -> 1.0)
	var t = clamp(1.0 - (jarak_sisa / jarak_total_awal), 0.0, 1.0)
	var offset_y = -tinggi_lengkung * (4.0 * t * (1.0 - t))
	
	if sprite:
		sprite.position.y = offset_y
		sprite.rotation += kecepatan_putar * delta
		
	if partikel:
		partikel.position = sprite.position if sprite else Vector2(0, offset_y)
		
	# Cek benturan / tiba di sasaran (jarak < 12 px)
	if jarak_sisa < 12.0 or langkah >= jarak_sisa:
		sudah_meledak = true
		set_process(false)
		global_position = target_terakhir_pos
		if sprite:
			sprite.position = Vector2.ZERO
		if target_aktif and is_instance_valid(target) and target.has_method("terima_damage"):
			target.terima_damage(damage)
		meledak()
		queue_free()
	else:
		global_position += arah * langkah

func meledak() -> void:
	if scene_efek_hit:
		var efek = scene_efek_hit.instantiate() as Node2D
		if efek:
			efek.global_position = global_position
			if get_tree() and get_tree().current_scene:
				get_tree().current_scene.add_child(efek)
			elif get_parent():
				get_parent().add_child(efek)
			else:
				add_child(efek)
