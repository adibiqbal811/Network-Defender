extends Node

## Pengatur gelombang musuh (Wave System) untuk Network Defender.
## - Level 1: 5 Wave (hanya Phishing & DDoS).
## - Level 2: 7 Wave (Phishing, DDoS, Malware, Ransomware).
## - Level 3: 8 Wave. Brute Force & SQL Injection masuk mulai Wave 3.
## - Jumlah musuh: W1=10, W2=15, W3=20, W4=25, W5=30, W6=35, W7=40, W8=45.
## - Setelah seluruh musuh wave terakhir dikalahkan -> Kemenangan Total (Victory).

const MAKS_WAVE_LEVEL1: int = 5
const MAKS_WAVE_LEVEL2: int = 7
const MAKS_WAVE_LEVEL3: int = 8

## Mengembalikan jumlah wave maksimal sesuai level yang sedang dimainkan.
func get_maks_wave() -> int:
	var lvl = GameState.level_saat_ini if GameState else 1
	if lvl >= 3:
		return MAKS_WAVE_LEVEL3
	if lvl >= 2:
		return MAKS_WAVE_LEVEL2
	return MAKS_WAVE_LEVEL1

@export var jeda_spawn: float = 1.0
@export var auto_start_waves: bool = true ## Gelombang musuh otomatis berjalan berurutan
@export var durasi_jeda_wave: float = 5.0 ## Jeda waktu (detik) antar wave berikutnya
@export var jeda_persiapan_awal: float = 4.0 ## Jeda waktu (detik) persiapan sebelum Wave 1
@export var auto_start_first_wave: bool = false
@export var pengali_kecepatan_level3: float = 0.70 ## Pengali kecepatan gerak seluruh musuh di Level 3 (0.70 = 30% lebih lambat)

@export var scene_phishing: PackedScene = preload("res://scenes/objek/enemy/EnemyPhishing.tscn")
@export var scene_ddos: PackedScene = preload("res://scenes/objek/enemy/EnemyDDoS.tscn")
@export var scene_malware: PackedScene = preload("res://scenes/objek/enemy/EnemyMalware.tscn")
@export var scene_ransomware: PackedScene = preload("res://scenes/objek/enemy/EnemyRansomware.tscn")
@export var scene_brute_force: PackedScene = preload("res://scenes/objek/enemy/EnemyBruteForce.tscn")
@export var scene_sql_injection: PackedScene = preload("res://scenes/objek/enemy/EnemySqlInjection.tscn")

# Signals
signal wave_siap(nomor_wave: int)
signal jeda_wave_countdown(detik_sisa: int, nomor_wave_berikutnya: int)
signal wave_dimulai(nomor_wave: int, total_musuh: int)
signal musuh_tersisa_berubah(jumlah_sisa: int, total: int)
signal musuh_muncul(musuh: Node2D, ke: int, dari: int)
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
var daftar_jalur: Array[Path2D] = []

# Sistem Batch Spawning (Rombongan Musuh Bertahap)
# Musuh keluar berkelompok (misal: 5 musuh -> jeda istirahat -> 6 musuh -> jeda istirahat -> 3 musuh)
var musuh_di_batch_ini: int = 0
var target_ukuran_batch: int = 5
@export var jeda_antar_musuh_batch: float = 1.35 ## Jeda detik antar musuh dalam 1 rombongan
@export var jeda_istirahat_batch: float = 4.5 ## Jeda detik istirahat antar rombongan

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
	daftar_jalur.clear()
	for n in nodes:
		if n is Path2D and n.curve:
			daftar_jalur.append(n)
			
	if daftar_jalur.size() > 0:
		node_jalur = daftar_jalur[0]
	elif nodes.size() > 0:
		node_jalur = nodes[0] as Path2D
		daftar_jalur.append(node_jalur)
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
## Wave 1: 10 musuh
## Wave 2: 15 musuh
## Wave 3: 20 musuh
## Wave 4: 25 musuh
## Wave 5: 30 musuh
## Wave 6: 35 musuh
## Wave 7 (Level 2): 40 musuh
## Wave 8 (Level 3): 45 musuh
func hitung_total_musuh_wave(no_wave: int) -> int:
	match no_wave:
		1: return 10
		2: return 15
		3: return 20
		4: return 25
		5: return 30
		6: return 35
		7: return 40
		8: return 45
		_: return 45

## Tabel HP absolut musuh per wave (Level 1 memakai wave 1-5; Level 2 memakai wave 1-7; Level 3 memakai wave 1-8).
## Nilai ini langsung dipakai sebagai max_hp musuh, sehingga balancing mudah diatur.
const HP_PER_WAVE: Dictionary = {
	1: {"PHISHING": 150, "DDOS": 150, "MALWARE": 180, "RANSOMWARE": 220, "BRUTE_FORCE": 280, "SQL_INJECTION": 200},
	2: {"PHISHING": 200, "DDOS": 200, "MALWARE": 270, "RANSOMWARE": 330, "BRUTE_FORCE": 380, "SQL_INJECTION": 280},
	3: {"PHISHING": 250, "DDOS": 250, "MALWARE": 360, "RANSOMWARE": 440, "BRUTE_FORCE": 520, "SQL_INJECTION": 400},
	4: {"PHISHING": 300, "DDOS": 300, "MALWARE": 450, "RANSOMWARE": 550, "BRUTE_FORCE": 640, "SQL_INJECTION": 500},
	5: {"PHISHING": 350, "DDOS": 350, "MALWARE": 540, "RANSOMWARE": 660, "BRUTE_FORCE": 760, "SQL_INJECTION": 600},
	6: {"PHISHING": 360, "DDOS": 360, "MALWARE": 560, "RANSOMWARE": 680, "BRUTE_FORCE": 820, "SQL_INJECTION": 660},
	7: {"PHISHING": 365, "DDOS": 365, "MALWARE": 570, "RANSOMWARE": 700, "BRUTE_FORCE": 880, "SQL_INJECTION": 710},
	8: {"PHISHING": 370, "DDOS": 370, "MALWARE": 580, "RANSOMWARE": 720, "BRUTE_FORCE": 940, "SQL_INJECTION": 760},
}

## Mengembalikan HP musuh untuk wave & tipe tertentu.
## Jika kombinasi tidak ada di tabel, kembalikan base_hp bawaan musuh.
func get_hp_for_wave(no_wave: int, tipe_musuh: String, base_hp: int) -> int:
	var clean = tipe_musuh.strip_edges().to_upper()
	if HP_PER_WAVE.has(no_wave):
		var baris: Dictionary = HP_PER_WAVE[no_wave]
		if baris.has(clean):
			return int(baris[clean])
	return base_hp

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
	musuh_di_batch_ini = 0
	target_ukuran_batch = _hitung_ukuran_batch_berikutnya()
	wave_siap.emit(nomor_wave)
	musuh_tersisa_berubah.emit(total_musuh_wave_ini, total_musuh_wave_ini)

func _hitung_ukuran_batch_berikutnya() -> int:
	var sisa_belum_spawn = total_musuh_wave_ini - musuh_terspawn_wave_ini
	if sisa_belum_spawn <= 4:
		return sisa_belum_spawn
	# Membagi rombongan secara acak bervariasi antara 3 hingga 6 musuh per batch
	var ukuran = randi_range(3, 6)
	return mini(ukuran, sisa_belum_spawn)

## Memulai hitung mundur jeda antar gelombang musuh (Auto Intermission)
func mulai_jeda_menuju_wave(no_wave: int, durasi_detik: float) -> void:
	if stop_spawning or sedang_berjalan:
		return
	if no_wave > get_maks_wave():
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
	if nomor_wave > get_maks_wave():
		return
		
	sedang_berjalan = true
	sedang_spawning = true
	musuh_terspawn_wave_ini = 0
	musuh_aktif_count = 0
	musuh_di_batch_ini = 0
	total_musuh_wave_ini = hitung_total_musuh_wave(nomor_wave)
	target_ukuran_batch = _hitung_ukuran_batch_berikutnya()
	
	wave_dimulai.emit(nomor_wave, total_musuh_wave_ini)
	musuh_tersisa_berubah.emit(total_musuh_wave_ini, total_musuh_wave_ini)
	
	timer_spawn.start(0.5)

func _on_spawn_timer_timeout() -> void:
	if stop_spawning or not node_jalur:
		return
		
	spawn_satu_musuh()
	musuh_terspawn_wave_ini += 1
	musuh_di_batch_ini += 1
	
	update_musuh_tersisa()
	
	if musuh_terspawn_wave_ini < total_musuh_wave_ini and not stop_spawning:
		# Jika batch saat ini sudah tuntas, berikan jeda istirahat (pause) sebelum batch berikutnya
		if musuh_di_batch_ini >= target_ukuran_batch:
			musuh_di_batch_ini = 0
			target_ukuran_batch = _hitung_ukuran_batch_berikutnya()
			timer_spawn.start(jeda_istirahat_batch)
		else:
			# Masih dalam batch yang sama, spawn dengan interval teratur
			timer_spawn.start(jeda_antar_musuh_batch)
	else:
		sedang_spawning = false
		timer_spawn.stop()

func spawn_satu_musuh() -> void:
	var scene_pilihan: PackedScene = null
	
	var lvl = GameState.level_saat_ini if GameState else 1
	if lvl >= 3:
		scene_pilihan = _pilih_musuh_level3()
	elif lvl >= 2 and nomor_wave >= 2:
		# Musuh MALWARE muncul mulai Wave 2; RANSOMWARE muncul mulai Wave 3 (Level 2).
		# Musuh pertama tiap wave kunci dijamin ancaman baru agar tutorial langsung aktif.
		if nomor_wave >= 3 and musuh_terspawn_wave_ini == 0:
			scene_pilihan = scene_ransomware
		elif nomor_wave == 2 and musuh_terspawn_wave_ini == 0:
			scene_pilihan = scene_malware
		else:
			var r = randf()
			if nomor_wave >= 3:
				# Wave 3+: Malware, Ransomware, Phishing, dan DDoS bercampur
				if r < 0.30:
					scene_pilihan = scene_malware
				elif r < 0.55:
					scene_pilihan = scene_ransomware
				elif r < 0.78:
					scene_pilihan = scene_phishing
				else:
					scene_pilihan = scene_ddos
			else:
				if r < 0.40:
					scene_pilihan = scene_malware
				elif r < 0.70:
					scene_pilihan = scene_phishing
				else:
					scene_pilihan = scene_ddos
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

	if GameState and GameState.level_saat_ini == 3:
		musuh.scale = Vector2(0.65, 0.65)
		if "speed" in musuh and not musuh.get("kecepatan_level3_disesuaikan"):
			musuh.set("kecepatan_level3_disesuaikan", true)
			musuh.speed *= pengali_kecepatan_level3
		
	# Terapkan penguatan HP musuh seiring wave meningkat
	var tipe_musuh = ""
	if "enemy_type" in musuh:
		tipe_musuh = str(musuh.enemy_type)
	elif "attack_type" in musuh:
		tipe_musuh = str(musuh.attack_type)
	var hp_mult = get_hp_for_wave(nomor_wave, tipe_musuh, musuh.max_hp)
	if "max_hp" in musuh:
		musuh.max_hp = hp_mult
		musuh.hp = musuh.max_hp
	if "wave_level" in musuh:
		musuh.wave_level = nomor_wave
		
	musuh.z_index = 10
	var jalur_target: Path2D = node_jalur
	if daftar_jalur.size() > 1:
		jalur_target = daftar_jalur[randi() % daftar_jalur.size()]
	jalur_target.add_child(musuh)
	
	musuh_aktif_count += 1
	musuh.tree_exited.connect(_on_musuh_tree_exited)
	
	musuh_muncul.emit(musuh, musuh_terspawn_wave_ini + 1, total_musuh_wave_ini)

## Level 3: Wave 1-2 pengenalan bertahap tanpa Brute Force / SQL Injection.
## Brute Force dan SQL Injection resmi keluar mulai Wave 3, lalu ikut campur sampai Wave 8.
func _pilih_musuh_level3() -> PackedScene:
	if nomor_wave <= 1:
		if randf() < 0.5:
			return scene_phishing
		return scene_ddos
	if nomor_wave == 2:
		if musuh_terspawn_wave_ini == 0:
			return scene_malware
		var r2 = randf()
		if r2 < 0.35:
			return scene_malware
		if r2 < 0.55:
			return scene_ransomware
		if r2 < 0.80:
			return scene_phishing
		return scene_ddos
	if nomor_wave == 3:
		# Wave 3: Kemunculan perdana Brute Force & SQL Injection
		if musuh_terspawn_wave_ini == 0:
			return scene_brute_force
		if musuh_terspawn_wave_ini == 1:
			return scene_sql_injection
		var r3 = randf()
		if r3 < 0.28:
			return scene_brute_force
		elif r3 < 0.56:
			return scene_sql_injection
		elif r3 < 0.72:
			return scene_malware
		elif r3 < 0.86:
			return scene_phishing
		return scene_ddos
	# Wave 4-8: Seluruh variasi musuh aktif bercampur
	if musuh_terspawn_wave_ini == 0:
		return scene_brute_force
	if musuh_terspawn_wave_ini == 1:
		return scene_sql_injection
	var r = randf()
	if r < 0.20:
		return scene_brute_force
	if r < 0.40:
		return scene_sql_injection
	if r < 0.55:
		return scene_malware
	if r < 0.70:
		return scene_ransomware
	if r < 0.85:
		return scene_phishing
	return scene_ddos

func _on_musuh_tree_exited() -> void:
	musuh_aktif_count = max(0, musuh_aktif_count - 1)
	update_musuh_tersisa()
	
	if not sedang_spawning and musuh_terspawn_wave_ini >= total_musuh_wave_ini and musuh_aktif_count <= 0 and not stop_spawning:
		sedang_berjalan = false
		wave_selesai.emit(nomor_wave)
		
		if nomor_wave >= get_maks_wave():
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
