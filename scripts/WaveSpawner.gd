extends Node

@export_group("Konfigurasi Gelombang")
@export var jumlah_musuh: int = 12
@export var jeda_spawn: float = 3.0
@export var jeda_awal: float = 2.0
@export var scene_musuh: PackedScene = preload("res://scenes/objek/Enemy.tscn")

@export_group("Variasi Kemunculan")
## Peluang gelombang memunculkan kelompok kecil berdekatan (0.0 - 1.0)
@export var peluang_kelompok: float = 0.3
## Jarak geseran awal acak sepanjang lintasan (piksel)
@export var geseran_awal_maks: float = 30.0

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
var burst_tersisa: int = 0
var waktu_kompensasi: float = 0.0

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
		
	# Instance dan spawn musuh
	_spawn_satu_musuh()
	
	# Cek apakah masih ada sisa musuh yang perlu dispawn
	if musuh_terspawn < jumlah_musuh and not stop_spawning:
		var delay_berikutnya = _hitung_jeda_berikutnya()
		timer_spawn.wait_time = delay_berikutnya
		timer_spawn.one_shot = true
		timer_spawn.start()
	else:
		timer_spawn.stop()

func _spawn_satu_musuh() -> void:
	if not scene_musuh:
		return
	var musuh = scene_musuh.instantiate() as PathFollow2D
	if musuh:
		musuh.z_index = 10
		# Geseran awal acak sepanjang jalur agar tidak menumpuk persis di titik 0
		var geseran = randf_range(0.0, geseran_awal_maks)
		musuh.progress = geseran
		node_jalur.add_child(musuh)
		musuh_terspawn += 1

func _hitung_jeda_berikutnya() -> float:
	var sisa = jumlah_musuh - musuh_terspawn
	var delay: float = 0.0
	
	if burst_tersisa > 0:
		# Sedang dalam kelompok: jeda pendek antar anggota (0.3 - 0.7 detik)
		delay = randf_range(0.3, 0.7)
		waktu_kompensasi += (jeda_spawn - delay)
		burst_tersisa -= 1
	else:
		# Spawn normal tidak seragam (0.5 - 1.5 * jeda_spawn)
		var basis_delay = jeda_spawn * randf_range(0.5, 1.5)
		if waktu_kompensasi > 0.0:
			delay = basis_delay + waktu_kompensasi
			waktu_kompensasi = 0.0
		else:
			delay = basis_delay
			
		# Evaluasi apakah spawn berikutnya membentuk kelompok kecil (1-2 monster ekstra)
		if randf() < peluang_kelompok and sisa >= 2:
			burst_tersisa = randi_range(1, mini(2, sisa - 1))
			
	return maxf(0.2, delay)

func _on_server_down() -> void:
	stop_spawning = true
	if timer_spawn:
		timer_spawn.stop()
