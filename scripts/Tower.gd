extends Node2D

## Script pengendali Tower Pertahanan (Firewall).
## Mengatur jangkauan tembak, pemilihan target musuh terjauh, jeda tembak,
## pemanggilan animasi pelat TowerFirewall, dan instansiasi PeluruBesi saat pelat melontar naik.

@export var jangkauan: float = 200.0:
	set(nilai):
		jangkauan = nilai
		if shape_jangkauan and shape_jangkauan.shape is CircleShape2D:
			(shape_jangkauan.shape as CircleShape2D).radius = jangkauan
		queue_redraw()

@export var damage: int = 10
@export var jeda_tembak: float = 0.9:
	set(nilai):
		jeda_tembak = nilai
		if timer_tembak:
			timer_tembak.wait_time = jeda_tembak

@export var jenis: String = "Firewall"

@export var skala_tower: float = 0.40:
	set(nilai):
		skala_tower = nilai
		if visual_tower:
			visual_tower.scale = Vector2(nilai, nilai)

@export var offset_sprite: Vector2 = Vector2(0.0, 12.0):
	set(nilai):
		offset_sprite = nilai
		if visual_tower:
			visual_tower.position = nilai

@export var scene_proyektil: PackedScene = preload("res://scenes/objek/PeluruBesi.tscn")

# Properti pelengkap kompatibilitas
var attack_range: float:
	get: return jangkauan
	set(v): jangkauan = v

var base_damage: int:
	get: return damage
	set(v): damage = v

var fire_rate: float:
	get: return jeda_tembak
	set(v): jeda_tembak = v

var tower_type: String:
	get: return jenis
	set(v): jenis = v

var cost: int = 5
var color_theme: Color = Color("#FF7F50")
var tampilkan_jangkauan: bool = false:
	set(nilai):
		tampilkan_jangkauan = nilai
		queue_redraw()

@onready var timer_tembak: Timer = get_node_or_null("TembakTimer")
@onready var area_jangkauan: Area2D = get_node_or_null("AreaJangkauan")
@onready var shape_jangkauan: CollisionShape2D = get_node_or_null("AreaJangkauan/CollisionShape2D")
@onready var visual_tower: Node2D = get_node_or_null("TowerFirewall")
@onready var titik_tembak: Marker2D = find_child("TitikTembak", true, false)

func _ready() -> void:
	z_index = 8
	y_sort_enabled = true
	add_to_group("tower")
	
	if visual_tower:
		visual_tower.scale = Vector2(skala_tower, skala_tower)
		visual_tower.position = offset_sprite
		
	if shape_jangkauan and shape_jangkauan.shape is CircleShape2D:
		(shape_jangkauan.shape as CircleShape2D).radius = jangkauan
		
	if timer_tembak:
		timer_tembak.wait_time = jeda_tembak
		if not timer_tembak.timeout.is_connected(_on_tembak_timer_timeout):
			timer_tembak.timeout.connect(_on_tembak_timer_timeout)
		if timer_tembak.is_stopped():
			timer_tembak.start()

func _draw() -> void:
	if tampilkan_jangkauan:
		var warna = Color(color_theme.r, color_theme.g, color_theme.b, 0.45)
		draw_arc(Vector2.ZERO, jangkauan, 0, TAU, 48, warna, 1.5)
		draw_circle(Vector2.ZERO, jangkauan, Color(warna.r, warna.g, warna.b, 0.06))

func _on_tembak_timer_timeout() -> void:
	var target = _cari_target()
	if target:
		tembak(target)

## Mencari musuh di dalam jangkauan yang memiliki progress terjauh
func _cari_target() -> Node2D:
	var enemies = get_tree().get_nodes_in_group("musuh")
	var best_target: Node2D = null
	var max_progress: float = -1.0
	
	for enemy in enemies:
		if not is_instance_valid(enemy):
			continue
		if ("is_dead" in enemy and enemy.is_dead) or ("sudah_mati" in enemy and enemy.sudah_mati):
			continue
			
		var dist = global_position.distance_to(enemy.global_position)
		if dist <= jangkauan:
			var prog = enemy.progress if "progress" in enemy else 0.0
			if prog > max_progress:
				max_progress = prog
				best_target = enemy
				
	return best_target

## Kompatibilitas alias method
func attack(target: Node2D) -> void:
	tembak(target)

## Menjalankan proses penembakan dengan animasi pelat naik-turun
func tembak(target: Node2D) -> void:
	if not is_instance_valid(target):
		return

	# Panggil animasi tembak pada TowerFirewall (pelat turun lalu naik)
	# Efek sentak scale seluruh tower telah dihapus sesuai instruksi
	if visual_tower and visual_tower.has_method("animasi_tembak"):
		visual_tower.animasi_tembak(func():
			# Callback pada awal fase naik (peluru dilepaskan di sini):
			# Jika target hilang atau mati selama durasi fase turun, batalkan peluru tanpa error
			if not is_instance_valid(target):
				return
			if ("is_dead" in target and target.is_dead) or ("sudah_mati" in target and target.sudah_mati):
				return
			_lepas_proyektil(target)
		)
	else:
		_lepas_proyektil(target)

func _lepas_proyektil(target: Node2D) -> void:
	if not is_instance_valid(target) or not scene_proyektil:
		return
		
	var proy = scene_proyektil.instantiate() as Node2D
	if not proy:
		return
		
	# Tentukan titik keluar proyektil (dari TitikTembak jika ada)
	var titik_keluar = global_position + Vector2(0, -32)
	if titik_tembak and is_instance_valid(titik_tembak):
		titik_keluar = titik_tembak.global_position
	elif visual_tower and visual_tower.has_node("TitikTembak"):
		titik_keluar = visual_tower.get_node("TitikTembak").global_position
		
	proy.global_position = titik_keluar
	proy.target = target
	proy.damage = damage
	
	if get_tree() and get_tree().current_scene:
		get_tree().current_scene.add_child(proy)
	elif get_parent():
		get_parent().add_child(proy)
	else:
		add_child(proy)
