extends Node2D

## Script untuk visual dan animasi tower Firewall (TowerFirewall.tscn).
## Mengatur susunan utuh sesuai referensi visual:
## - Badan (3.png, tiang & alas) di layer tengah (z_index = 1)
## - Pelat Depan (2.png) di layer depan tiang (z_index = 2)
## - Pelat Belakang (1.png) di layer belakang tiang (z_index = 0)
## - Peluru Siaga (40.png) duduk tepat di tengah platform (z_index = 3)
## - Animasi tembak naik-turun yang mulus (smooth) dan bebas drift.

@export var posisi_pelat_diam: Vector2 = Vector2(-4.0, -42.0):
	set(nilai):
		posisi_pelat_diam = nilai
		if is_node_ready() and pelat and not (tween_tembak and tween_tembak.is_valid()):
			pelat.position = nilai

@export var jarak_turun: float = 14.0 # Jarak pelat ditarik ke bawah saat recoil (px)
@export var jarak_naik: float = 95.0  # Jarak pelat melesat ke atas puncak tiang saat melontar (px)
@export var durasi_turun: float = 0.09 # Durasi fase tarik ke bawah (detik)
@export var durasi_naik: float = 0.10  # Durasi fase snap melesat ke atas (detik)
@export var durasi_kembali: float = 0.18 # Durasi pemulihan meluncur turun ke posisi diam di bawah (detik)

@onready var badan: Sprite2D = get_node_or_null("Badan")
@onready var pelat: Sprite2D = get_node_or_null("Pelat")
@onready var pelat_belakang: Sprite2D = get_node_or_null("Pelat/Belakang")
@onready var peluru_siaga: Sprite2D = get_node_or_null("Pelat/PeluruSiaga")
@onready var titik_tembak: Marker2D = get_node_or_null("Pelat/TitikTembak")

var tween_tembak: Tween = null
var pos_awal_peluru_y: float = -36.0

func _ready() -> void:
	if peluru_siaga:
		pos_awal_peluru_y = peluru_siaga.position.y
	kembalikan_ke_posisi_diam()

func _exit_tree() -> void:
	_hentikan_tween()

func _hentikan_tween() -> void:
	if tween_tembak and tween_tembak.is_valid():
		tween_tembak.kill()
		tween_tembak = null

func kembalikan_ke_posisi_diam() -> void:
	_hentikan_tween()
	if pelat and is_instance_valid(pelat):
		pelat.position = posisi_pelat_diam
	if peluru_siaga and is_instance_valid(peluru_siaga):
		peluru_siaga.visible = true
		peluru_siaga.scale = Vector2.ONE
		peluru_siaga.position.y = pos_awal_peluru_y

## Memainkan animasi pelat naik-turun saat menembak.
## callback_saat_naik akan dipanggil pada awal fase naik (saat peluru dilepaskan).
func animasi_tembak(callback_saat_naik: Callable = Callable()) -> void:
	if not pelat or not is_instance_valid(pelat):
		if callback_saat_naik.is_valid():
			callback_saat_naik.call()
		return

	# Hentikan animasi sebelumnya jika ada
	_hentikan_tween()
	
	# Reset posisi awal pelat persis di titik diam sebelum mulai animasi
	pelat.position = posisi_pelat_diam
	if peluru_siaga and is_instance_valid(peluru_siaga):
		peluru_siaga.visible = true
		peluru_siaga.position.y = pos_awal_peluru_y

	tween_tembak = create_tween()

	# 1. Fase Recoil / Tarik ke bawah bersama-sama
	var pos_turun_y = posisi_pelat_diam.y + jarak_turun
	tween_tembak.tween_property(pelat, "position:y", pos_turun_y, durasi_turun)\
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)

	# 2. Fase Snap Naik / Lontaran:
	# Panggil callback peluru, sembunyikan bola siaga karena telah melesat, sentak pelat ke atas
	var pos_naik_y = posisi_pelat_diam.y - jarak_naik
	tween_tembak.chain().tween_callback(func():
		if peluru_siaga and is_instance_valid(peluru_siaga):
			peluru_siaga.visible = false
		if callback_saat_naik.is_valid():
			callback_saat_naik.call()
	)
	tween_tembak.tween_property(pelat, "position:y", pos_naik_y, durasi_naik)\
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	# 3. Fase Pemulihan Halus (Kembali ke Posisi Diam):
	tween_tembak.chain().tween_property(pelat, "position:y", posisi_pelat_diam.y, durasi_kembali)\
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

	# 4. Reload Peluru Baru di Mangkuk Tengah Platform (Pop-in halus dengan scale)
	tween_tembak.chain().tween_callback(func():
		if is_instance_valid(pelat):
			pelat.position = posisi_pelat_diam
		if peluru_siaga and is_instance_valid(peluru_siaga):
			peluru_siaga.position.y = pos_awal_peluru_y
			peluru_siaga.scale = Vector2.ZERO
			peluru_siaga.visible = true
			var tw_reload = create_tween()
			tw_reload.tween_property(peluru_siaga, "scale", Vector2(0.9, 0.9), 0.12)\
				.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	)
