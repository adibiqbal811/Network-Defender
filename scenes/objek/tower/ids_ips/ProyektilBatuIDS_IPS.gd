class_name ProyektilBatuIDS_IPS
extends Node2D

## Proyektil Peluru Tower IDS/IPS
## Menggunakan aset resmi 45.png dengan lintasan lengkung dinamis berputar,
## serta memicu efek benturan ledakan (54.png - 61.png) saat mengenai target.

@export var flight_speed: float = 480.0 # Kecepatan lintasan
@export var scene_efek_hit: PackedScene = preload("res://scenes/objek/tower/ids_ips/EfekHitIDS_IPS.tscn")

var damage: int = 30
var target: Node2D = null

var start_pos: Vector2 = Vector2.ZERO
var target_pos: Vector2 = Vector2.ZERO
var total_distance: float = 1.0
var flight_duration: float = 0.5
var elapsed_time: float = 0.0
var arc_height: float = 45.0
var spin_speed: float = 9.0
var sudah_meledak: bool = false

@onready var sprite: Sprite2D = $Sprite2D
@onready var shadow: Sprite2D = get_node_or_null("Shadow")

func _ready() -> void:
	z_index = 16
	# Pastikan modulate proyektil batu IDS/IPS selalu Color.WHITE murni agar tekstur 45.png tidak berubah hijau
	modulate = Color.WHITE
	start_pos = global_position
	target_pos = _ambil_posisi_target()
	
	total_distance = start_pos.distance_to(target_pos)
	flight_duration = maxf(0.22, total_distance / flight_speed)
	# Lengkungan parabola sinus proporsional
	arc_height = clampf(total_distance * 0.22, 25.0, 75.0)
	spin_speed = randf_range(8.0, 13.0) * (-1.0 if randf() > 0.5 else 1.0)
	
	if sprite:
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		sprite.scale = Vector2(0.42, 0.42)
		sprite.modulate = Color.WHITE
		sprite.texture = preload("res://assets/tower-baru/PNG/45.png")

func _ambil_posisi_target() -> Vector2:
	if not is_instance_valid(target):
		return target_pos if target_pos != Vector2.ZERO else global_position
	if target.has_method("get_posisi_sasaran"):
		return target.get_posisi_sasaran()
	if "titik_sasaran" in target and target.titik_sasaran:
		return target.titik_sasaran.global_position
	return target.global_position

func _process(delta: float) -> void:
	if sudah_meledak:
		return
		
	elapsed_time += delta
	var t = clampf(elapsed_time / flight_duration, 0.0, 1.0)
	
	# Perbarui posisi target secara dinamis selama musuh masih bergerak
	if is_instance_valid(target) and not ("is_dead" in target and target.is_dead) and not ("sudah_mati" in target and target.sudah_mati):
		target_pos = _ambil_posisi_target()
		
	# Interpolasi posisi dasar linear
	var base_pos = start_pos.lerp(target_pos, t)
	# Lengkungan parabola sinus (0 di awal -> -arc_height di tengah -> 0 di akhir)
	var arc_y = -sin(t * PI) * arc_height
	
	global_position = base_pos + Vector2(0, arc_y)
	
	# Rotasi proyektil yang halus
	if sprite:
		sprite.rotation += spin_speed * delta
		
	# Bayangan di tanah mengikuti base_pos (posisi tanah)
	if shadow:
		shadow.global_position = base_pos + Vector2(0, 12.0)
		var shadow_scale = lerpf(0.35, 0.65, 1.0 - sin(t * PI) * 0.5)
		shadow.scale = Vector2(shadow_scale, shadow_scale * 0.5)
		shadow.modulate.a = lerpf(0.18, 0.45, 1.0 - sin(t * PI) * 0.5)
		
	if t >= 1.0:
		benturan()

func benturan() -> void:
	sudah_meledak = true
	set_process(false)
	
	# Berikan damage ke target
	if is_instance_valid(target):
		if target.has_method("take_damage"):
			target.take_damage(damage)
		elif target.has_method("terima_damage"):
			target.terima_damage(damage)
			
	# Munculkan efek ledakan (54.png - 61.png)
	if scene_efek_hit:
		var efek = scene_efek_hit.instantiate() as Node2D
		if efek:
			efek.global_position = target_pos
			var tree = get_tree() if is_inside_tree() else Engine.get_main_loop() as SceneTree
			if tree and tree.current_scene:
				tree.current_scene.add_child(efek)
			elif get_parent():
				get_parent().add_child(efek)
			else:
				add_child(efek)
				
	queue_free()
