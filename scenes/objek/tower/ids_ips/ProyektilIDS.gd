class_name ProyektilIDS
extends Node2D

## Proyektil Lidah Plasma Api IDS/IPS
## Menggunakan aset resmi 35.png dengan orientasi kepala api di depan dan ekor di belakang (tidak terbalik),
## dilengkapi aura plasma menyala cerah dan letupan partikel 36.png - 39.png.

@export var kecepatan: float = 520.0
@export var scene_efek_hit: PackedScene = preload("res://scenes/objek/tower/ids_ips/EfekHitIDS.tscn")

var damage: int = 25
var target: Node2D = null
var target_terakhir_pos: Vector2 = Vector2.ZERO
var sudah_meledak: bool = false

@onready var sprite: Sprite2D = $Sprite2D
@onready var aura_glow: Sprite2D = get_node_or_null("AuraGlow")

func _ready() -> void:
	z_index = 16
	if is_instance_valid(target):
		target_terakhir_pos = _ambil_posisi_target()
		var arah = (target_terakhir_pos - global_position).normalized()
		if arah != Vector2.ZERO:
			# Kepala bola api (dasar gambar) menghadap ke depan target, ekor lidah api mengekor di belakang
			rotation = arah.angle() - PI / 2.0
	if sprite:
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	if aura_glow:
		aura_glow.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS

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
		
	var target_aktif = false
	if is_instance_valid(target) and ("is_dead" in target) and not target.is_dead:
		target_terakhir_pos = _ambil_posisi_target()
		target_aktif = true
	elif is_instance_valid(target) and ("sudah_mati" in target) and not target.sudah_mati:
		target_terakhir_pos = _ambil_posisi_target()
		target_aktif = true
		
	var arah = (target_terakhir_pos - global_position).normalized()
	if arah != Vector2.ZERO:
		rotation = arah.angle() - PI / 2.0
		
	var jarak = global_position.distance_to(target_terakhir_pos)
	var langkah = kecepatan * delta
	
	if jarak < 14.0 or langkah >= jarak:
		sudah_meledak = true
		set_process(false)
		global_position = target_terakhir_pos
		if target_aktif and is_instance_valid(target):
			if target.has_method("take_damage"):
				target.take_damage(damage)
			elif target.has_method("terima_damage"):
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
