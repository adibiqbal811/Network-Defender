extends PathFollow2D

## Script untuk monster/paket serangan jaringan (Enemy)
## Mengatur pergerakan sepanjang Path2D, penerimaan damage, HP bar, dan signal saat mencapai server atau mati.

signal sampai_server(damage: int)
signal mati(hadiah_xp: int)

@export var nama_serangan: String = "Phishing"
@export var kecepatan: float = 90.0 # piksel per detik
@export var hp_maks: float = 30.0
@export var damage_ke_server: int = 10
@export var hadiah_xp: int = 25

var hp_saat_ini: float = 30.0
var posisi_x_terakhir: float = 0.0

@onready var sprite: Sprite2D = $Visual/Sprite2D
@onready var label_nama: Label = $Visual/LabelNama
@onready var bar_hp_bg: ColorRect = $Visual/BarHpBg
@onready var bar_hp_fill: ColorRect = $Visual/BarHpBg/BarHpFill

const LEBAR_BAR_MAKS: float = 40.0

const TEKSTUR_MONSTER: Dictionary = {
	"Phishing": preload("res://assets/PNG/1/1_enemies_1_run_000.png"),
	"DDoS": preload("res://assets/PNG/2/2_enemies_1_run_000.png"),
	"Malware": preload("res://assets/PNG/3/3_enemies_1_run_000.png"),
	"MITM": preload("res://assets/PNG/4/4_enemies_1_run_000.png")
}

func _ready() -> void:
	# Pastikan monster masuk ke grup "musuh" agar bisa dideteksi oleh tower
	add_to_group("musuh")
	
	# Setting properti PathFollow2D
	loop = false
	rotates = false
	
	hp_saat_ini = hp_maks
	posisi_x_terakhir = global_position.x
	
	# Atur teks dan tekstur berdasarkan jenis serangan
	terapkan_konfigurasi()

func terapkan_konfigurasi() -> void:
	if label_nama:
		label_nama.text = nama_serangan
	
	if sprite:
		if TEKSTUR_MONSTER.has(nama_serangan):
			sprite.texture = TEKSTUR_MONSTER[nama_serangan]
		else:
			sprite.texture = TEKSTUR_MONSTER["Phishing"]
	
	perbarui_bar_hp()

func _process(delta: float) -> void:
	# Gerakkan monster di sepanjang jalur
	progress += kecepatan * delta
	
	# Balik arah sprite jika bergerak ke kiri
	var x_sekarang: float = global_position.x
	if sprite:
		if x_sekarang < posisi_x_terakhir - 0.2:
			sprite.flip_h = true
		elif x_sekarang > posisi_x_terakhir + 0.2:
			sprite.flip_h = false
	posisi_x_terakhir = x_sekarang
	
	# Cek apakah sudah sampai di akhir jalur (Server)
	if progress_ratio >= 1.0:
		sampai_server.emit(damage_ke_server)
		queue_free()

func terima_damage(jumlah: float, pengali: float = 1.0) -> void:
	hp_saat_ini -= jumlah
	perbarui_bar_hp()
	
	# Tampilkan teks melayang efek pengali jika bukan 1.0x
	if pengali != 1.0:
		_buat_efek_pengali(pengali)
	
	if hp_saat_ini <= 0:
		mati.emit(hadiah_xp)
		queue_free()

func perbarui_bar_hp() -> void:
	if bar_hp_fill:
		var rasio: float = clamp(hp_saat_ini / max(hp_maks, 1.0), 0.0, 1.0)
		bar_hp_fill.size.x = LEBAR_BAR_MAKS * rasio

func _buat_efek_pengali(pengali: float) -> void:
	var label_efek: Label = Label.new()
	label_efek.text = "x" + str(pengali)
	label_efek.position = Vector2(-15, -45)
	if pengali > 1.0:
		label_efek.modulate = Color(0.2, 1.0, 0.4) # Hijau jika efektif
	else:
		label_efek.modulate = Color(1.0, 0.4, 0.4) # Merah jika kurang efektif
	label_efek.add_theme_font_size_override("font_size", 12)
	add_child(label_efek)
	
	var tween: Tween = create_tween()
	tween.tween_property(label_efek, "position:y", label_efek.position.y - 20, 0.4)
	tween.parallel().tween_property(label_efek, "modulate:a", 0.0, 0.4)
	tween.tween_callback(label_efek.queue_free)
