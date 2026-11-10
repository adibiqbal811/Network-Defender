extends Node

@export var jeda_spawn: float = 5.0
@export var maks_item: int = 4
@export var scene_item: PackedScene = preload("res://scenes/objek/ItemPacket.tscn")

var GameState: Node:
	get:
		if is_inside_tree():
			return get_tree().root.get_node_or_null("GameState")
		var ml = Engine.get_main_loop() as SceneTree
		if ml and ml.root:
			return ml.root.get_node_or_null("GameState")
		return null

var stop_spawning: bool = false
var kurva_jalur: Curve2D = null

@onready var timer_spawn: Timer = $SpawnTimer

func _ready() -> void:
	if GameState:
		GameState.server_down.connect(_on_server_down)
		
	call_deferred("_inisialisasi")

func _inisialisasi() -> void:
	# Dapatkan kurva jalan dari JalurMusuh
	var nodes = get_tree().get_nodes_in_group("jalur_musuh")
	if nodes.size() > 0:
		var p2d = nodes[0] as Path2D
		if p2d:
			kurva_jalur = p2d.curve
			
	timer_spawn.wait_time = jeda_spawn
	timer_spawn.timeout.connect(_on_spawn_timer_timeout)
	timer_spawn.start()

func _on_spawn_timer_timeout() -> void:
	if stop_spawning:
		return
		
	var item_aktif = get_tree().get_nodes_in_group("item_packet")
	if item_aktif.size() >= maks_item:
		return
		
	var pos_valid = cari_posisi_acak(item_aktif)
	if pos_valid != Vector2.ZERO:
		spawn_item(pos_valid)

func cari_posisi_acak(item_aktif: Array) -> Vector2:
	var slots = get_tree().get_nodes_in_group("slot_tower")
	
	for i in range(30):
		var rx = randf_range(110.0, 1170.0)
		var ry = randf_range(120.0, 580.0)
		var candidate = Vector2(rx, ry)
		
		# 1. Jarak ke garis tengah jalan (Curve2D JalurMusuh) > 90 px
		if kurva_jalur:
			var titik_terdekat = kurva_jalur.get_closest_point(candidate)
			if candidate.distance_to(titik_terdekat) <= 90.0:
				continue
		else:
			# Fallback batas kasar lajur jalan jika kurva belum termuat
			if abs(candidate.y - 150.0) <= 90.0 or abs(candidate.y - 340.0) <= 90.0 or abs(candidate.y - 530.0) <= 90.0:
				continue
				
		# 2. Jarak ke tiap slot tower > 60 px
		var terlalu_dekat_slot = false
		for slot in slots:
			var s_node = slot as Node2D
			if s_node and candidate.distance_to(s_node.global_position) <= 60.0:
				terlalu_dekat_slot = true
				break
		if terlalu_dekat_slot:
			continue
			
		# 3. Jarak ke item lain > 60 px
		var terlalu_dekat_item = false
		for it in item_aktif:
			var it_node = it as Node2D
			if it_node and candidate.distance_to(it_node.global_position) <= 60.0:
				terlalu_dekat_item = true
				break
		if terlalu_dekat_item:
			continue
			
		return candidate
		
	return Vector2.ZERO

func spawn_item(pos: Vector2) -> void:
	if not scene_item:
		return
	var item = scene_item.instantiate() as Node2D
	if not item:
		return
		
	item.global_position = pos
	
	# Masukkan ke LapisObjek/Item jika ada, atau ke tree
	var wadah: Node = null
	if get_tree() and get_tree().current_scene:
		wadah = get_tree().current_scene.find_child("Item", true, false)
	if not wadah and get_parent():
		wadah = get_parent().find_child("Item", true, false)
	if wadah:
		wadah.add_child(item)
	elif get_parent():
		get_parent().add_child(item)
	else:
		add_child(item)

func _on_server_down() -> void:
	stop_spawning = true
	if timer_spawn:
		timer_spawn.stop()
