extends Node

## Pengatur gelombang musuh (Wave System) untuk Network Defender.
## - Maksimal 5 Wave.
## - Wave 1: 15 musuh
## - Wave 2: 25 musuh
## - Wave 3: 35 musuh
## - Wave 4: 45 musuh
## - Wave 5 (Final Wave): 55 musuh tebal + FINAL BOSS (Mama Pishing Anti)!
## - Setelah Wave 5 & Final Boss dikalahkan -> Kemenangan Total (Victory).

const MAKS_WAVE: int = 5

@export var jeda_spawn: float = 1.0
@export var auto_start_waves: bool = true ## Gelombang musuh otomatis berjalan berurutan
@export var durasi_jeda_wave: float = 5.0 ## Jeda waktu (detik) antar wave berikutnya
@export var jeda_persiapan_awal: float = 4.0 ## Jeda waktu (detik) persiapan sebelum Wave 1
@export var auto_start_first_wave: bool = false

@export var scene_phishing: PackedScene = preload("res://scenes/objek/enemy/EnemyPhishing.tscn")
@export var scene_ddos: PackedScene = preload("res://scenes/objek/enemy/EnemyDDoS.tscn")
@export var scene_boss: PackedScene = preload("res://scenes/objek/enemy/boss/EnemyBoss.tscn")

# Signals
signal wave_siap(nomor_wave: int)
signal jeda_wave_countdown(detik_sisa: int, nomor_wave_berikutnya: int)
signal wave_dimulai(nomor_wave: int, total_musuh: int)
signal musuh_tersisa_berubah(jumlah_sisa: int, total: int)
signal musuh_muncul(musuh: Node2D, ke: int, dari: int)
signal boss_muncul(boss: Node2D)
signal wave_selesai(nomor_wave: int)
signal semua_wave_selesai()

var GameState: Node:
	get:
		if is_inside_tree():
			return get_tree().root.get_node_or_null("GameState")
		var ml = Engine.get_main_loop() as SceneTree
		if ml and ml.root:
			return ml.root.get_node_or_null("GameState")
		return null

var nomor_wave: int = 1
var total_musuh_wave_ini: int = 10
var musuh_terspawn_wave_ini: int = 0
var musuh_aktif_count: int = 0
var sedang_berjalan: bool = false
var sedang_spawning: bool = false
var stop_spawning: bool = false
var node_jalur: Path2D = null

# Sistem Jeda Otomatis Antar Gelombang (Auto Intermission)
var timer_jeda: Timer = null
var detik_jeda_sisa: int = 0
var target_wave_berikutnya: int = 1
var sedang_jeda: bool = false

@onready var timer_spawn: Timer = $SpawnTimer

func _ready() -> void:
	if GameState:
		GameState.server_down.connect(_on_server_down)
		
	timer_jeda = Timer.new()
	timer_jeda.name = "TimerJedaWave"
	timer_jeda.wait_time = 1.0
	timer_jeda.one_shot = false
	timer_jeda.timeout.connect(_on_timer_jeda_tick)
	add_child(timer_jeda)
		
	call_deferred("_cari_jalur_dan_siapkan")

func _cari_jalur_dan_siapkan() -> void:
	var nodes = get_tree().get_nodes_in_group("jalur_musuh")
	if nodes.size() > 0:
		node_jalur = nodes[0] as Path2D
	else:
		printerr("WaveSpawner: Node dengan grup 'jalur_musuh' tidak ditemukan!")
		return
		
	timer_spawn.wait_time = jeda_spawn
	timer_spawn.one_shot = true
	if not timer_spawn.timeout.is_connected(_on_spawn_timer_timeout):
		timer_spawn.timeout.connect(_on_spawn_timer_timeout)
		
	nomor_wave = 1
	siapkan_wave(nomor_wave)
	
	if auto_start_waves:
		mulai_jeda_menuju_wave(1, jeda_persiapan_awal)
	elif auto_start_first_wave:
		mulai_wave()

## Perhitungan jumlah musuh per wave sesuai balancing:
## Wave 1: 15 musuh
## Wave 2: 25 musuh
## Wave 3: 35 musuh
## Wave 4: 45 musuh
## Wave 5: 55 musuh (musuh ke-55 adalah FINAL BOSS)
func hitung_total_musuh_wave(no_wave: int) -> int:
	match no_wave:
		1: return 15
		2: return 25
		3: return 35
		4: return 45
		5: return 55
		_: return 15 + (no_wave - 1) * 10

## Skala peningkatan HP musuh: di wave 4 dan 5 bernilai 3x lipat (kelipatan 3) dari base HP
func get_hp_multiplier_for_wave(no_wave: int) -> float:
	match no_wave:
		1: return 1.0
		2: return 1.5
		3: return 2.0
		4: return 3.0 # Kelipatan 3 dari nyawanya
		5: return 3.0 # Kelipatan 3 dari nyawanya
		_: return 3.0

## Interval antar spawn musuh disesuaikan agar alur permainan mengalir seru dan seimbang
func get_interval_for_wave(no_wave: int) -> float:
	match no_wave:
		1: return 1.0
		2: return 0.90
		3: return 0.80
		4: return 0.70
		5: return 0.65
		_: return 0.80

func siapkan_wave(no: int) -> void:
	nomor_wave = no
	total_musuh_wave_ini = hitung_total_musuh_wave(nomor_wave)
	musuh_terspawn_wave_ini = 0
	musuh_aktif_count = 0
	wave_siap.emit(nomor_wave)
	musuh_tersisa_berubah.emit(total_musuh_wave_ini, total_musuh_wave_ini)

## Memulai hitung mundur jeda antar gelombang musuh (Auto Intermission)
func mulai_jeda_menuju_wave(no_wave: int, durasi_detik: float) -> void:
	if stop_spawning or sedang_berjalan:
		return
	if no_wave > MAKS_WAVE:
		return
		
	target_wave_berikutnya = no_wave
	nomor_wave = no_wave
	sedang_jeda = true
	detik_jeda_sisa = int(ceil(durasi_detik))
	
	wave_siap.emit(nomor_wave)
	jeda_wave_countdown.emit(detik_jeda_sisa, target_wave_berikutnya)
	if timer_jeda:
		timer_jeda.start(1.0)

func _on_timer_jeda_tick() -> void:
	if stop_spawning:
		if timer_jeda:
			timer_jeda.stop()
		sedang_jeda = false
		return
		
	detik_jeda_sisa -= 1
	if detik_jeda_sisa > 0:
		jeda_wave_countdown.emit(detik_jeda_sisa, target_wave_berikutnya)
	else:
		if timer_jeda:
			timer_jeda.stop()
		sedang_jeda = false
		nomor_wave = target_wave_berikutnya
		mulai_wave()

## Melewati masa hitung mundur jika pemain ingin langsung memulai wave
func lewati_jeda_dan_mulai_wave() -> void:
	if sedang_jeda:
		if timer_jeda:
			timer_jeda.stop()
		sedang_jeda = false
		nomor_wave = target_wave_berikutnya
	mulai_wave()

func mulai_wave() -> void:
	if sedang_jeda:
		if timer_jeda:
			timer_jeda.stop()
		sedang_jeda = false
		
	if sedang_berjalan or stop_spawning:
		return
	if nomor_wave > MAKS_WAVE:
		return
		
	sedang_berjalan = true
	sedang_spawning = true
	musuh_terspawn_wave_ini = 0
	musuh_aktif_count = 0
	total_musuh_wave_ini = hitung_total_musuh_wave(nomor_wave)
	
	wave_dimulai.emit(nomor_wave, total_musuh_wave_ini)
	musuh_tersisa_berubah.emit(total_musuh_wave_ini, total_musuh_wave_ini)
	
	timer_spawn.start(0.4)

func _on_spawn_timer_timeout() -> void:
	if stop_spawning or not node_jalur:
		return
		
	spawn_satu_musuh()
	musuh_terspawn_wave_ini += 1
	
	update_musuh_tersisa()
	
	if musuh_terspawn_wave_ini < total_musuh_wave_ini and not stop_spawning:
		var interval = get_interval_for_wave(nomor_wave)
		timer_spawn.start(interval)
	else:
		sedang_spawning = false
		timer_spawn.stop()

func spawn_satu_musuh() -> void:
	var scene_pilihan: PackedScene = null
	var is_boss_spawn = false
	
	# Pada Wave 5: Musuh terakhir (ke-55) adalah FINAL BOSS!
	if nomor_wave == 5 and musuh_terspawn_wave_ini == (total_musuh_wave_ini - 1):
		scene_pilihan = scene_boss
		is_boss_spawn = true
	else:
		if randf() < 0.5:
			scene_pilihan = scene_phishing
		else:
			scene_pilihan = scene_ddos
		
	if not scene_pilihan:
		return
		
	var musuh = scene_pilihan.instantiate() as Node2D
	if not musuh:
		return
		
	# Terapkan penguatan HP musuh seiring wave meningkat
	if not is_boss_spawn:
		var hp_mult = get_hp_multiplier_for_wave(nomor_wave)
		if "max_hp" in musuh:
			musuh.max_hp = int(round(musuh.max_hp * hp_mult))
			musuh.hp = musuh.max_hp
		if "wave_level" in musuh:
			musuh.wave_level = nomor_wave
		if "melee_damage" in musuh:
			musuh.melee_damage = 20 * nomor_wave
			
	musuh.z_index = 10 if not is_boss_spawn else 12
	node_jalur.add_child(musuh)
	
	musuh_aktif_count += 1
	musuh.tree_exited.connect(_on_musuh_tree_exited)
	
	if is_boss_spawn:
		boss_muncul.emit(musuh)
		
	musuh_muncul.emit(musuh, musuh_terspawn_wave_ini + 1, total_musuh_wave_ini)

func _on_musuh_tree_exited() -> void:
	musuh_aktif_count = max(0, musuh_aktif_count - 1)
	update_musuh_tersisa()
	
	if not sedang_spawning and musuh_terspawn_wave_ini >= total_musuh_wave_ini and musuh_aktif_count <= 0 and not stop_spawning:
		sedang_berjalan = false
		wave_selesai.emit(nomor_wave)
		
		if nomor_wave >= MAKS_WAVE:
			# Kemenangan mutlak!
			semua_wave_selesai.emit()
		else:
			# Siapkan wave berikutnya & mulai jeda otomatis
			var wave_selanjutnya = nomor_wave + 1
			siapkan_wave(wave_selanjutnya)
			if auto_start_waves:
				mulai_jeda_menuju_wave(wave_selanjutnya, durasi_jeda_wave)

func update_musuh_tersisa() -> void:
	var sisa = (total_musuh_wave_ini - musuh_terspawn_wave_ini) + musuh_aktif_count
	musuh_tersisa_berubah.emit(sisa, total_musuh_wave_ini)

func _on_server_down() -> void:
	stop_spawning = true
	sedang_spawning = false
	sedang_berjalan = false
	sedang_jeda = false
	if timer_jeda:
		timer_jeda.stop()
	if timer_spawn:
		timer_spawn.stop()
