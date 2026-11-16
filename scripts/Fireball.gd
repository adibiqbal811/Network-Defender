extends Node2D

@export var kecepatan: float = 380.0
@export var scene_efek_hit: PackedScene = preload("res://scenes/objek/EfekHit.tscn")

var damage: int = 12
var target: Node2D = null
var target_terakhir_pos: Vector2 = Vector2.ZERO
var sudah_meledak: bool = false

@onready var sprite: Sprite2D = $Sprite2D
@onready var ekor: Line2D = $Ekor

var jejak_posisi: Array[Vector2] = []
const MAKS_JEJAK: int = 6

func _ready() -> void:
	z_index = 15
	if is_instance_valid(target):
		target_terakhir_pos = _ambil_posisi_target()
		rotation = (target_terakhir_pos - global_position).angle()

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
	if is_instance_valid(target) and ("sudah_mati" in target) and not target.sudah_mati:
		target_terakhir_pos = _ambil_posisi_target()
		target_aktif = true
		
	var diff = target_terakhir_pos - global_position
	var jarak = diff.length()
	var arah = diff.normalized() if jarak > 0.001 else Vector2.RIGHT
	
	rotation = arah.angle()
	
	var langkah = kecepatan * delta
	if jarak < 14.0 or langkah >= jarak:
		sudah_meledak = true
		set_process(false)
		global_position = target_terakhir_pos
		if target_aktif and is_instance_valid(target) and target.has_method("terima_damage"):
			target.terima_damage(damage)
		meledak()
		queue_free()
	else:
		global_position += arah * langkah
		_perbarui_ekor()

func _perbarui_ekor() -> void:
	if not ekor:
		return
	jejak_posisi.push_front(global_position)
	if jejak_posisi.size() > MAKS_JEJAK:
		jejak_posisi.pop_back()
		
	ekor.clear_points()
	for p in jejak_posisi:
		ekor.add_point(to_local(p))

func meledak() -> void:
	if scene_efek_hit:
		var efek = scene_efek_hit.instantiate() as Node2D
		if efek:
			efek.global_position = global_position
			efek.modulate = Color(1.0, 0.55, 0.15, 1.0) # Oranye api
			if get_tree() and get_tree().current_scene:
				get_tree().current_scene.add_child(efek)
			elif get_parent():
				get_parent().add_child(efek)
