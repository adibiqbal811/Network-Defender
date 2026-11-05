extends Node2D

## Script untuk Tower Pertahanan (Firewall, IDS/IPS, Antivirus, Enkripsi)
## Mengatur pendeteksian musuh terdekat/terjauh dalam jangkauan, animasi tembakan,
## dan kalkulasi pengali efektivitas edukatif.

@export var jenis: String = "Firewall":
	set(nilai):
		jenis = nilai
		if is_inside_tree():
			terapkan_tampilan()

@export var jangkauan: float = 160.0
@export var jeda_tembak: float = 0.8
@export var damage_dasar: float = 10.0

var waktu_sejak_tembak: float = 0.0
var target_saat_ini: Node2D = null
var tampilkan_jangkauan: bool = false:
	set(nilai):
		tampilkan_jangkauan = nilai
		queue_redraw()

@onready var kotak_tower: ColorRect = $KotakTower
@onready var label_singkatan: Label = $LabelSingkatan
@onready var garis_tembak: Line2D = $GarisTembak

# Warna tema untuk masing-masing tower
const WARNA_TOWER: Dictionary = {
	"Firewall": Color(0.97, 0.44, 0.44),  # Coral
	"IDS/IPS":  Color(0.66, 0.33, 0.97),  # Ungu
	"Antivirus": Color(0.22, 0.74, 0.97), # Biru
	"Enkripsi": Color(0.98, 0.75, 0.14)   # Amber
}

const SINGKATAN_TOWER: Dictionary = {
	"Firewall": "FW",
	"IDS/IPS": "IDS",
	"Antivirus": "AV",
	"Enkripsi": "ENC"
}

# Matriks efektivitas serangan vs pertahanan (Inti Edukasi)
const EFEKTIVITAS: Dictionary = {
	"Firewall": {
		"Phishing": 2.0,
		"DDoS": 2.0,
		"default": 0.5
	},
	"IDS/IPS": {
		"default": 1.0
	},
	"Antivirus": {
		"Malware": 2.0,
		"default": 0.5
	},
	"Enkripsi": {
		"MITM": 2.0,
		"default": 0.5
	}
}

func _ready() -> void:
	terapkan_tampilan()

func terapkan_tampilan() -> void:
	var warna: Color = WARNA_TOWER.get(jenis, Color.WHITE)
	if kotak_tower:
		kotak_tower.color = warna
	if label_singkatan:
		label_singkatan.text = SINGKATAN_TOWER.get(jenis, "TW")
	if garis_tembak:
		garis_tembak.default_color = Color(warna.r, warna.g, warna.b, 0.9)
	queue_redraw()

func _draw() -> void:
	# Lingkaran jangkauan: tipis transparan secara pasif, lebih jelas saat dipilih
	var alpha: float = 0.45 if tampilkan_jangkauan else 0.12
	var warna_garis: Color = Color(1.0, 1.0, 1.0, alpha)
	draw_arc(Vector2.ZERO, jangkauan, 0, TAU, 48, warna_garis, 1.5)
	if tampilkan_jangkauan:
		draw_circle(Vector2.ZERO, jangkauan, Color(warna_garis.r, warna_garis.g, warna_garis.b, 0.06))

func _process(delta: float) -> void:
	waktu_sejak_tembak += delta
	
	# Cari target musuh dalam jangkauan yang progress-nya paling jauh
	target_saat_ini = _cari_target_terjauh()
	
	if target_saat_ini and waktu_sejak_tembak >= jeda_tembak:
		_tembak_target(target_saat_ini)
		waktu_sejak_tembak = 0.0

func _cari_target_terjauh() -> Node2D:
	var target_terpilih: Node2D = null
	var progress_tertinggi: float = -1.0
	
	var musuh_list = get_tree().get_nodes_in_group("musuh")
	for musuh in musuh_list:
		if not is_instance_valid(musuh) or musuh.is_queued_for_deletion():
			continue
		
		var jarak: float = global_position.distance_to(musuh.global_position)
		if jarak <= jangkauan:
			# Pilih monster yang memiliki progress perjalanan paling jauh
			var prog: float = musuh.progress if "progress" in musuh else 0.0
			if prog > progress_tertinggi:
				progress_tertinggi = prog
				target_terpilih = musuh
	
	return target_terpilih

func dapatkan_pengali_damage(nama_serangan: String) -> float:
	if not EFEKTIVITAS.has(jenis):
		return 1.0
	var aturan = EFEKTIVITAS[jenis]
	return aturan.get(nama_serangan, aturan.get("default", 1.0))

func _tembak_target(target: Node2D) -> void:
	if not is_instance_valid(target):
		return
	
	# Hitung damage dan efektivitas
	var nama_serangan: String = target.nama_serangan if "nama_serangan" in target else ""
	var pengali: float = dapatkan_pengali_damage(nama_serangan)
	var total_damage: float = damage_dasar * pengali
	
	# Gambar visual garis tembakan singkat
	if garis_tembak:
		garis_tembak.clear_points()
		garis_tembak.add_point(Vector2.ZERO)
		garis_tembak.add_point(to_local(target.global_position))
		garis_tembak.visible = true
		
		# Hilangkan garis tembakan setelah 0.1 detik
		var timer = get_tree().create_timer(0.1)
		timer.timeout.connect(func():
			if is_instance_valid(garis_tembak):
				garis_tembak.visible = false
		)
	
	# Panggil terima_damage pada musuh
	if target.has_method("terima_damage"):
		target.terima_damage(total_damage, pengali)
