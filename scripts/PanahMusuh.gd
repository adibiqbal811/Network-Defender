extends Node2D

@export var kecepatan: float = 320.0
@export var damage: int = 8
@export var jarak_maks: float = 150.0 # jangkauan_serang 110 + 40 px
@export var skala_panah: float = 0.6:
	set(val):
		skala_panah = val
		if sprite:
			sprite.scale = Vector2(val, val)

@export var scene_efek_hit: PackedScene = preload("res://scenes/objek/EfekHit.tscn")

var arah_terbang: Vector2 = Vector2.RIGHT
var target_prajurit: Node2D = null
var jarak_ditempuh: float = 0.0
var sudah_kena: bool = false

@onready var sprite: Sprite2D = $Sprite2D

func _ready() -> void:
	z_index = 15
	if sprite:
		sprite.scale = Vector2(skala_panah, skala_panah)
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func inisialisasi(titik_asal: Vector2, target_pos: Vector2, prajurit_target: Node2D = null, max_dist: float = 150.0) -> void:
	global_position = titik_asal
	target_prajurit = prajurit_target
	jarak_maks = max_dist
	
	var diff = target_pos - titik_asal
	if diff.length_squared() > 0.001:
		arah_terbang = diff.normalized()
	else:
		arah_terbang = Vector2.RIGHT
		
	rotation = arah_terbang.angle()

func _process(delta: float) -> void:
	if sudah_kena:
		return
		
	var langkah = kecepatan * delta
	global_position += arah_terbang * langkah
	jarak_ditempuh += langkah
	
	# Cek hit ke target prajurit
	if is_instance_valid(target_prajurit) and ("sudah_mati" not in target_prajurit or not target_prajurit.sudah_mati):
		var pos_sasaran = target_prajurit.global_position
		if "titik_sasaran" in target_prajurit and target_prajurit.titik_sasaran:
			pos_sasaran = target_prajurit.titik_sasaran.global_position
		else:
			pos_sasaran = target_prajurit.global_position + Vector2(0, -22)
			
		if global_position.distance_to(pos_sasaran) <= 14.0:
			_kena_sasaran(target_prajurit, pos_sasaran)
			return
	
	# Jika melebihi jarak maksimum atau prajurit sudah mati dan terlewati
	if jarak_ditempuh >= jarak_maks:
		_hilang_tanpa_damage()

func _kena_sasaran(target: Node2D, pos_hit: Vector2) -> void:
	sudah_kena = true
	set_process(false)
	
	if target.has_method("terima_damage"):
		target.terima_damage(damage)
		
	if scene_efek_hit:
		var efek = scene_efek_hit.instantiate() as Node2D
		if efek:
			efek.global_position = pos_hit
			efek.scale = Vector2(0.5, 0.5)
			if get_tree() and get_tree().current_scene:
				get_tree().current_scene.add_child(efek)
			elif get_parent():
				get_parent().add_child(efek)
				
	queue_free()

func _hilang_tanpa_damage() -> void:
	sudah_kena = true
	set_process(false)
	var tw = create_tween()
	tw.tween_property(self, "modulate:a", 0.0, 0.15)
	tw.tween_callback(queue_free)
