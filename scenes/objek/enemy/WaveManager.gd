class_name WaveManager
extends Node

## Pengatur gelombang musuh (Wave System) untuk Network Defender.
## - Menghasilkan tepat 10 musuh per wave secara bertahap (interval 1.0 detik).
## - Mengombinasikan musuh Phishing dan DDoS secara selang-seling atau acak.
## - Wave berikutnya otomatis dimulai setelah seluruh musuh wave sebelumnya selesai dikalahkan atau keluar jalur.

enum SpawnMode {
	ALTERNATING,
	RANDOM
}

@export var enemies_per_wave: int = 10
@export var spawn_interval: float = 1.0
@export var wave_cooldown: float = 3.0
@export var initial_delay: float = 1.5
@export var spawn_mode: SpawnMode = SpawnMode.ALTERNATING
@export var auto_start: bool = true

@export var scene_phishing: PackedScene = preload("res://scenes/objek/enemy/EnemyPhishing.tscn")
@export var scene_ddos: PackedScene = preload("res://scenes/objek/enemy/EnemyDDoS.tscn")

signal wave_started(wave_number: int, total_enemies: int)
signal enemy_spawned(enemy_node: Node2D, current_index: int, total_enemies: int)
signal wave_completed(wave_number: int)

var GameState: Node:
	get:
		if is_inside_tree():
			return get_tree().root.get_node_or_null("GameState")
		var ml = Engine.get_main_loop() as SceneTree
		if ml and ml.root:
			return ml.root.get_node_or_null("GameState")
		return null

var current_wave: int = 0
var spawned_count: int = 0
var active_enemies_count: int = 0
var is_spawning: bool = false
var is_stopped: bool = false
var node_path: Path2D = null

var spawn_timer: Timer
var cooldown_timer: Timer

func _ready() -> void:
	spawn_timer = Timer.new()
	spawn_timer.name = "SpawnTimer"
	spawn_timer.one_shot = true
	spawn_timer.timeout.connect(_on_spawn_timer_timeout)
	add_child(spawn_timer)
	
	cooldown_timer = Timer.new()
	cooldown_timer.name = "CooldownTimer"
	cooldown_timer.one_shot = true
	cooldown_timer.timeout.connect(_on_cooldown_timer_timeout)
	add_child(cooldown_timer)
	
	if GameState and GameState.has_signal("server_down"):
		GameState.server_down.connect(_on_server_down)
		
	call_deferred("_setup_and_start")

func _setup_and_start() -> void:
	var paths = get_tree().get_nodes_in_group("jalur_musuh")
	if paths.size() > 0:
		node_path = paths[0] as Path2D
	else:
		push_error("WaveManager: Node Path2D dengan grup 'jalur_musuh' tidak ditemukan!")
		return
		
	if auto_start:
		start_next_wave()

func start_next_wave() -> void:
	if is_stopped:
		return
		
	current_wave += 1
	spawned_count = 0
	active_enemies_count = 0
	is_spawning = true
	
	wave_started.emit(current_wave, enemies_per_wave)
	spawn_timer.start(initial_delay)

func _on_spawn_timer_timeout() -> void:
	if is_stopped or not node_path:
		return
		
	spawn_enemy()
	spawned_count += 1
	
	if spawned_count < enemies_per_wave and not is_stopped:
		spawn_timer.start(spawn_interval)
	else:
		is_spawning = false
		spawn_timer.stop()

func spawn_enemy() -> void:
	var enemy_scene: PackedScene = select_enemy_scene(spawned_count)
	if not enemy_scene:
		return
		
	var enemy = enemy_scene.instantiate() as Node2D
	if not enemy:
		return
		
	enemy.z_index = 10
	node_path.add_child(enemy)
	
	active_enemies_count += 1
	enemy.tree_exited.connect(_on_enemy_tree_exited)
	
	enemy_spawned.emit(enemy, spawned_count + 1, enemies_per_wave)

func select_enemy_scene(index: int) -> PackedScene:
	match spawn_mode:
		SpawnMode.ALTERNATING:
			if index % 2 == 0:
				return scene_phishing
			else:
				return scene_ddos
		SpawnMode.RANDOM:
			if randf() < 0.5:
				return scene_phishing
			else:
				return scene_ddos
		_:
			return scene_phishing

func _on_enemy_tree_exited() -> void:
	active_enemies_count = max(0, active_enemies_count - 1)
	if not is_spawning and spawned_count >= enemies_per_wave and active_enemies_count <= 0 and not is_stopped:
		wave_completed.emit(current_wave)
		cooldown_timer.start(wave_cooldown)

func _on_cooldown_timer_timeout() -> void:
	if not is_stopped:
		start_next_wave()

func _on_server_down() -> void:
	is_stopped = true
	is_spawning = false
	if spawn_timer:
		spawn_timer.stop()
	if cooldown_timer:
		cooldown_timer.stop()
