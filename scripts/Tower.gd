extends Node2D

@export var jangkauan: float = 200.0
@export var damage: int = 10
@export var jeda_tembak: float = 0.9
@export var jenis: String = "Firewall"
@export var scene_proyektil: PackedScene = preload("res://scenes/objek/Proyektil.tscn")

@onready var timer_tembak: Timer = $TembakTimer
@onready var area_jangkauan: Area2D = $AreaJangkauan
@onready var shape_jangkauan: CollisionShape2D = $AreaJangkauan/CollisionShape2D

func _ready() -> void:
	z_index = 8
	if timer_tembak:
		timer_tembak.wait_time = jeda_tembak
		timer_tembak.timeout.connect(_on_tembak_timer_timeout)
		timer_tembak.start()
		
	if shape_jangkauan and shape_jangkauan.shape is CircleShape2D:
		(shape_jangkauan.shape as CircleShape2D).radius = jangkauan

func _on_tembak_timer_timeout() -> void:
	var target = cari_target_terjauh()
	if target:
		tembak(target)

func cari_target_terjauh() -> Node2D:
	var musuh_list = get_tree().get_nodes_in_group("musuh")
	var target_terbaik: Node2D = null
	var progress_terjauh: float = -1.0
	
	for m in musuh_list:
		var musuh = m as PathFollow2D
		if not musuh or musuh.sudah_mati:
			continue
			
		var jarak = global_position.distance_to(musuh.global_position)
		if jarak <= jangkauan:
			if musuh.progress > progress_terjauh:
				progress_terjauh = musuh.progress
				target_terbaik = musuh
				
	return target_terbaik

func tembak(target: Node2D) -> void:
	if not scene_proyektil:
		return
	var proy = scene_proyektil.instantiate() as Node2D
	if not proy:
		return
		
	# Puncak tower: sekitar 75 px di atas titik alas
	var titik_puncak = global_position + Vector2(0, -75)
	proy.global_position = titik_puncak
	proy.target = target
	proy.damage = damage
	
	# Tambahkan proyektil ke scene utama agar bebas bergerak
	if get_tree() and get_tree().current_scene:
		get_tree().current_scene.add_child(proy)
	elif get_parent():
		get_parent().add_child(proy)
	else:
		add_child(proy)
