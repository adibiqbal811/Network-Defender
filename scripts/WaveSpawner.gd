extends Node

@export var jumlah_musuh: int = 12
@export var jeda_spawn: float = 3.0
@export var jeda_awal: float = 2.0
@export var scene_musuh: PackedScene = preload("res://scenes/objek/Enemy.tscn")

var GameState: Node:
	get:
		if is_inside_tree():
			return get_tree().root.get_node_or_null("GameState")
		var ml = Engine.get_main_loop() as SceneTree
		if ml and ml.root:
			return ml.root.get_node_or_null("GameState")
		return null

var musuh_terspawn: int = 0
var stop_spawning: bool = false
var node_jalur: Path2D = null

@onready var timer_spawn: Timer = $SpawnTimer

func _ready() -> void:
	if GameState:
		GameState.server_down.connect(_on_server_down)
		
	# Cari node jalur musuh
	call_deferred("_cari_jalur_dan_mulai")

func _cari_jalur_dan_mulai() -> void:
	var nodes = get_tree().get_nodes_in_group("jalur_musuh")
	if nodes.size() > 0:
		node_jalur = nodes[0] as Path2D
	else:
		printerr("WaveSpawner: Node dengan grup 'jalur_musuh' tidak ditemukan!")
		return
		
	timer_spawn.wait_time = jeda_awal
	timer_spawn.one_shot = true
	timer_spawn.timeout.connect(_on_spawn_timer_timeout)
	timer_spawn.start()

func _on_spawn_timer_timeout() -> void:
	if stop_spawning or not node_jalur:
		return
		
	# Instance musuh
	if scene_musuh:
		var musuh = scene_musuh.instantiate() as Node2D
		if musuh:
			musuh.z_index = 10
			node_jalur.add_child(musuh)
			musuh_terspawn += 1
			
	# Cek apakah masih ada sisa musuh
	if musuh_terspawn < jumlah_musuh and not stop_spawning:
		timer_spawn.wait_time = jeda_spawn
		timer_spawn.one_shot = true
		timer_spawn.start()
	else:
		timer_spawn.stop()

func _on_server_down() -> void:
	stop_spawning = true
	if timer_spawn:
		timer_spawn.stop()
