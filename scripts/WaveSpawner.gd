extends Node

## Pengatur kemunculan gelombang serangan (WaveSpawner)
## Mengatur daftar gelombang musuh Level 1, interval kemunculan, dan notifikasi progres gelombang.

signal gelombang_berubah(indeks_gelombang: int, total_gelombang: int)
signal semua_gelombang_selesai()
signal musuh_dibuat(musuh: Node)

@export var jalur_musuh_path: NodePath = ^"../GameField/JalurMusuh"
@export var jeda_awal: float = 2.0
@export var jeda_antar_gelombang: float = 5.0

const ENEMY_SCENE: PackedScene = preload("res://scenes/Enemy.tscn")

# Statistik dasar tiap jenis serangan
const STAT_SERANGAN: Dictionary = {
	"Phishing": {
		"kecepatan": 85.0,
		"hp": 25.0,
		"damage": 10,
		"xp": 20
	},
	"DDoS": {
		"kecepatan": 135.0,
		"hp": 18.0,
		"damage": 8,
		"xp": 20
	},
	"Malware": {
		"kecepatan": 60.0,
		"hp": 60.0,
		"damage": 20,
		"xp": 35
	},
	"MITM": {
		"kecepatan": 95.0,
		"hp": 35.0,
		"damage": 12,
		"xp": 25
	}
}

# Daftar 5 gelombang untuk Level 1
var daftar_gelombang: Array[Dictionary] = [
	{ "jenis": "Phishing", "jumlah": 4, "jeda_spawn": 1.5 },
	{ "jenis": "DDoS",     "jumlah": 6, "jeda_spawn": 1.0 },
	{ "jenis": "Malware",  "jumlah": 5, "jeda_spawn": 1.8 },
	{ "jenis": "MITM",     "jumlah": 6, "jeda_spawn": 1.3 },
	{ "jenis": "Campuran", "jumlah": 8, "jeda_spawn": 1.2 }
]

var indeks_gelombang: int = 0
var sisa_spawn_gelombang_ini: int = 0
var monster_aktif: int = 0
var sedang_berjalan: bool = false
var spawn_timer: Timer

@onready var jalur_musuh: Path2D = get_node_or_null(jalur_musuh_path)

func _ready() -> void:
	spawn_timer = Timer.new()
	spawn_timer.one_shot = true
	spawn_timer.timeout.connect(_on_spawn_timer_timeout)
	add_child(spawn_timer)
	
	# Mulai proses setelah jeda awal 2 detik
	_mulai_jeda_awal()

func _mulai_jeda_awal() -> void:
	await get_tree().create_timer(jeda_awal).timeout
	if not is_inside_tree():
		return
	sedang_berjalan = true
	indeks_gelombang = 0
	_mulai_gelombang_berikutnya()

func hentikan_spawn() -> void:
	sedang_berjalan = false
	if spawn_timer:
		spawn_timer.stop()

func _mulai_gelombang_berikutnya() -> void:
	if not sedang_berjalan:
		return
	
	if indeks_gelombang >= daftar_gelombang.size():
		# Semua gelombang sudah selesai di-spawn, tunggu sampai semua musuh aktif habis
		_cek_selesai_semua()
		return
	
	var data_gelombang = daftar_gelombang[indeks_gelombang]
	sisa_spawn_gelombang_ini = data_gelombang["jumlah"]
	
	# Notifikasi perubahan gelombang ke HUD (1-based index)
	gelombang_berubah.emit(indeks_gelombang + 1, daftar_gelombang.size())
	
	# Mulai spawn monster pertama dalam gelombang ini
	_spawn_satu_monster()

func _on_spawn_timer_timeout() -> void:
	if not sedang_berjalan:
		return
	_spawn_satu_monster()

func _spawn_satu_monster() -> void:
	if not jalur_musuh:
		jalur_musuh = get_node_or_null(jalur_musuh_path)
		if not jalur_musuh:
			push_error("WaveSpawner: JalurMusuh Path2D tidak ditemukan!")
			return

	var data_gelombang = daftar_gelombang[indeks_gelombang]
	var jenis: String = data_gelombang["jenis"]
	
	# Untuk gelombang campuran, variasikan jenis musuh secara siklis
	if jenis == "Campuran":
		var variasi = ["Phishing", "DDoS", "Malware", "MITM"]
		jenis = variasi[(data_gelombang["jumlah"] - sisa_spawn_gelombang_ini) % variasi.size()]
	
	# Instance scene Enemy
	var enemy = ENEMY_SCENE.instantiate()
	var stat = STAT_SERANGAN.get(jenis, STAT_SERANGAN["Phishing"])
	enemy.nama_serangan = jenis
	enemy.kecepatan = stat["kecepatan"]
	enemy.hp_maks = stat["hp"]
	enemy.damage_ke_server = stat["damage"]
	enemy.hadiah_xp = stat["xp"]
	
	# Tambahkan sebagai anak dari JalurMusuh (Path2D)
	jalur_musuh.add_child(enemy)
	monster_aktif += 1
	
	# Hubungkan sinyal untuk melacak jumlah monster aktif
	enemy.sampai_server.connect(func(_dmg): _on_monster_selesai(enemy))
	enemy.mati.connect(func(_xp): _on_monster_selesai(enemy))
	
	musuh_dibuat.emit(enemy)
	
	sisa_spawn_gelombang_ini -= 1
	if sisa_spawn_gelombang_ini > 0:
		spawn_timer.start(data_gelombang["jeda_spawn"])
	else:
		# Gelombang ini selesai spawn, tunggu jeda antar gelombang 5 detik
		_jadwalkan_gelombang_berikutnya()

func _jadwalkan_gelombang_berikutnya() -> void:
	indeks_gelombang += 1
	await get_tree().create_timer(jeda_antar_gelombang).timeout
	if not is_inside_tree() or not sedang_berjalan:
		return
	_mulai_gelombang_berikutnya()

func _on_monster_selesai(_monster: Node) -> void:
	monster_aktif -= 1
	if indeks_gelombang >= daftar_gelombang.size() and sisa_spawn_gelombang_ini <= 0:
		_cek_selesai_semua()

func _cek_selesai_semua() -> void:
	if monster_aktif <= 0 and indeks_gelombang >= daftar_gelombang.size():
		semua_gelombang_selesai.emit()
