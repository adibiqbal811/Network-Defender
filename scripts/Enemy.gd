extends PathFollow2D

enum Status {
	JALAN,
	MENYERANG,
	TERKENA,
	MATI
}

@export_group("Karakteristik Monster")
@export var nama_serangan: String = "Phishing"
@export var hp_maks: int = 40
## Kecepatan dasar jalan (default 30.0 px/detik)
@export var kecepatan: float = 30.0
## Variasi kecepatan acak per monster (+/- 15%)
@export var variasi_kecepatan: float = 0.15
@export var damage_ke_server: int = 1

@export_group("Visual & Dimensi")
## Tinggi tampil monster di layar dalam piksel
@export var tinggi_tampil: float = 40.0
## Kecepatan dasar animasi jalan pada 80 px/s (10.0 FPS)
@export var fps_animasi_dasar: float = 10.0

@export_group("Variasi Posisi Samping")
## Sebaran jarak samping dari garis tengah jalan (+/- piksel)
@export var sebaran_samping: float = 28.0
## Amplitudo liukan/goyangan samping halus saat berjalan (piksel)
@export var amplitudo_goyang: float = 3.0
## Frekuensi liukan samping (radian per detik)
@export var kecepatan_goyang: float = 1.0

@export_group("Targeting & Pertempuran")
@export var titik_sasaran: Marker2D
@export var jangkauan_serang: float = 110.0
@export var jeda_serang: float = 1.4
@export var damage_panah: int = 8
@export var frame_lepas_panah: int = 8
@export var offset_busur: Vector2 = Vector2(14.0, -20.0)
@export var scene_panah: PackedScene = preload("res://scenes/objek/PanahMusuh.tscn")

var GameState: Node:
	get:
		if is_inside_tree():
			return get_tree().root.get_node_or_null("GameState")
		var ml = Engine.get_main_loop() as SceneTree
		if ml and ml.root:
			return ml.root.get_node_or_null("GameState")
		return null

var hp: int
var status: Status = Status.JALAN
var sudah_mati: bool = false
var kecepatan_aktual: float = 30.0
var offset_samping_dasar: float = 0.0
var fase_goyang: float = 0.0
var waktu_berjalan: float = 0.0
var posisi_sebelumnya: Vector2 = Vector2.ZERO

var waktu_cd_hurt: float = 0.0
var cd_serang: float = 0.0
var waktu_cek_prajurit: float = 0.0
var speed_scale_jalan: float = 1.0
var target_prajurit: Node2D = null
var panah_sudah_lepas: bool = false

@onready var badan: Node2D = $Badan
@onready var sprite: AnimatedSprite2D = $Badan/AnimatedSprite2D
@onready var bar_hp: Node2D = $Badan/BarHP
@onready var bar_isi: ColorRect = $Badan/BarHP/Isi
@onready var bar_latar: ColorRect = $Badan/BarHP/Latar
@onready var label_nama: Label = $Badan/LabelNama
@onready var titik_busur: Marker2D = $Badan/TitikBusur

func _ready() -> void:
	add_to_group("musuh")
	hp = hp_maks
	status = Status.JALAN
	loop = false
	rotates = false
	y_sort_enabled = true
	
	if not titik_sasaran and badan:
		titik_sasaran = badan.get_node_or_null("TitikSasaran") as Marker2D
	elif not titik_sasaran:
		titik_sasaran = get_node_or_null("TitikSasaran") as Marker2D
		
	if not titik_busur and badan:
		titik_busur = badan.get_node_or_null("TitikBusur") as Marker2D
		
	# 1. Variasi Kecepatan Individual
	var faktor_kec = randf_range(1.0 - variasi_kecepatan, 1.0 + variasi_kecepatan)
	kecepatan_aktual = kecepatan * faktor_kec
	
	# 2. Posisi Menyamping Acak
	var r1 = randf_range(-sebaran_samping, sebaran_samping)
	var r2 = randf_range(-sebaran_samping, sebaran_samping)
	offset_samping_dasar = (r1 + r2) * 0.5
	fase_goyang = randf() * TAU
	
	# 3. Pengaturan Visual Sprite & Animasi
	var s = tinggi_tampil / 64.0
	if sprite:
		sprite.scale = Vector2(s, s)
		sprite.offset = Vector2(0, -64)
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		
		var fps_target = (kecepatan_aktual / 36.0) * 8.0
		speed_scale_jalan = clampf(fps_target / fps_animasi_dasar, 0.3, 1.5)
		sprite.speed_scale = speed_scale_jalan
		
		sprite.play("jalan")
		var total_frame = 8
		if sprite.sprite_frames and sprite.sprite_frames.has_animation("jalan"):
			total_frame = sprite.sprite_frames.get_frame_count("jalan")
		sprite.set_frame_and_progress(randi() % total_frame, randf())
		
		if not sprite.frame_changed.is_connected(_on_sprite_frame_changed):
			sprite.frame_changed.connect(_on_sprite_frame_changed)
		if not sprite.animation_finished.is_connected(_on_sprite_animation_finished):
			sprite.animation_finished.connect(_on_sprite_animation_finished)
		
	# 4. Posisi elemen pendamping
	if bar_hp:
		bar_hp.position.y = -(tinggi_tampil + 4.0)
	if label_nama:
		label_nama.text = nama_serangan
		label_nama.position.y = -(tinggi_tampil + 18.0)
	if titik_sasaran:
		titik_sasaran.position = Vector2(0, -tinggi_tampil * 0.5)
	if titik_busur:
		titik_busur.position = offset_busur
		
	posisi_sebelumnya = global_position
	perbarui_bar_hp()
	_perbarui_posisi_dan_offset(0.0)

func get_posisi_sasaran() -> Vector2:
	if titik_sasaran:
		return titik_sasaran.global_position
	return global_position + Vector2(0, -tinggi_tampil * 0.5)

func _posisi_busur_global() -> Vector2:
	if titik_busur:
		return titik_busur.global_position
	var ox = -abs(offset_busur.x) if (sprite and sprite.flip_h) else abs(offset_busur.x)
	return global_position + Vector2(ox, offset_busur.y)

func _process(delta: float) -> void:
	if waktu_cd_hurt > 0.0:
		waktu_cd_hurt -= delta
	if cd_serang > 0.0:
		cd_serang -= delta
		
	if status == Status.MATI or sudah_mati:
		return
		
	# Tiap 0.2 detik cari prajurit terdekat dalam jangkauan
	waktu_cek_prajurit -= delta
	if waktu_cek_prajurit <= 0.0:
		waktu_cek_prajurit = 0.2
		var p = _cari_prajurit_terdekat()
		if p:
			target_prajurit = p
			if status == Status.JALAN:
				status = Status.MENYERANG
				if sprite and sprite.animation != "hurt":
					sprite.speed_scale = 1.0
					sprite.play("serang")
					sprite.set_frame_and_progress(0, 0.0)
					sprite.pause()
		else:
			target_prajurit = null
			if status == Status.MENYERANG:
				status = Status.JALAN
				if sprite and sprite.animation != "hurt":
					sprite.speed_scale = speed_scale_jalan
					sprite.play("jalan")
					
	if status == Status.MENYERANG:
		if is_instance_valid(target_prajurit) and ("sudah_mati" not in target_prajurit or not target_prajurit.sudah_mati):
			var dx = target_prajurit.global_position.x - global_position.x
			_sesuaikan_arah_hadap(dx)
			
			if cd_serang <= 0.0 and sprite and sprite.animation != "hurt":
				if sprite.animation != "serang" or not sprite.is_playing():
					_mulai_serangan_panah()
		else:
			target_prajurit = null
			status = Status.JALAN
			if sprite and sprite.animation != "hurt":
				sprite.speed_scale = speed_scale_jalan
				sprite.play("jalan")
				
	elif status == Status.JALAN:
		progress += kecepatan_aktual * delta
		
		# Jika mencapai ujung kurva (Server)
		if progress_ratio >= 1.0:
			sudah_mati = true
			if GameState:
				GameState.kurangi_nyawa(damage_ke_server)
			queue_free()
			return
			
		_perbarui_posisi_dan_offset(delta)
		
		var dx = global_position.x - posisi_sebelumnya.x
		_sesuaikan_arah_hadap(dx)
		posisi_sebelumnya = global_position

func _cari_prajurit_terdekat() -> Node2D:
	var prajurit_list = get_tree().get_nodes_in_group("prajurit")
	var target_terbaik: Node2D = null
	var jarak_terdekat: float = jangkauan_serang + 1.0
	
	for p in prajurit_list:
		var prajurit = p as Node2D
		if not prajurit or ("sudah_mati" in prajurit and prajurit.sudah_mati):
			continue
		var jarak = global_position.distance_to(prajurit.global_position)
		if jarak <= jangkauan_serang and jarak < jarak_terdekat:
			jarak_terdekat = jarak
			target_terbaik = prajurit
			
	return target_terbaik

func _mulai_serangan_panah() -> void:
	panah_sudah_lepas = false
	if sprite:
		sprite.speed_scale = 1.0
		sprite.play("serang")

func _on_sprite_frame_changed() -> void:
	if status == Status.MATI or sudah_mati:
		return
	if sprite and sprite.animation == "serang" and sprite.frame == frame_lepas_panah and not panah_sudah_lepas:
		panah_sudah_lepas = true
		_lepas_panah()

func _lepas_panah() -> void:
	if not scene_panah or not is_instance_valid(target_prajurit):
		return
	var panah = scene_panah.instantiate() as Node2D
	if not panah:
		return
		
	var titik_keluar = _posisi_busur_global()
	var pos_sasaran = target_prajurit.global_position + Vector2(0, -22)
	if "titik_sasaran" in target_prajurit and target_prajurit.titik_sasaran:
		pos_sasaran = target_prajurit.titik_sasaran.global_position
		
	panah.inisialisasi(titik_keluar, pos_sasaran, target_prajurit, jangkauan_serang + 40.0)
	panah.damage = damage_panah
	
	if get_tree() and get_tree().current_scene:
		get_tree().current_scene.add_child(panah)
	elif get_parent():
		get_parent().add_child(panah)

func _sesuaikan_arah_hadap(dx: float) -> void:
	if not sprite:
		return
	if dx < -0.05:
		sprite.flip_h = true
		if titik_busur:
			titik_busur.position.x = -abs(offset_busur.x)
	elif dx > 0.05:
		sprite.flip_h = false
		if titik_busur:
			titik_busur.position.x = abs(offset_busur.x)

func _perbarui_posisi_dan_offset(delta: float) -> void:
	waktu_berjalan += delta
	var goyang = sin(waktu_berjalan * kecepatan_goyang + fase_goyang) * amplitudo_goyang
	var total_offset = clampf(
		offset_samping_dasar + goyang,
		-(sebaran_samping + amplitudo_goyang),
		(sebaran_samping + amplitudo_goyang)
	)
	
	var parent_path = get_parent() as Path2D
	if parent_path and parent_path.curve:
		var trans = parent_path.curve.sample_baked_with_rotation(progress)
		var center_pos = trans.origin
		var normal = trans.y
		
		var trans_ahead = parent_path.curve.sample_baked_with_rotation(progress + 15.0)
		var align = clampf(trans.x.dot(trans_ahead.x), 0.75, 1.0)
		var corner_factor = remap(align, 0.75, 1.0, 0.75, 1.0)
		
		position = center_pos + normal * (total_offset * corner_factor)
	else:
		if badan:
			badan.position = Vector2(0, total_offset)

func terima_damage(jumlah: int) -> void:
	if status == Status.MATI or sudah_mati:
		return
		
	hp -= jumlah
	perbarui_bar_hp()
	
	var tw = create_tween()
	tw.tween_property(sprite, "modulate", Color(2.5, 2.5, 2.5, 1.0), 0.05)
	tw.tween_property(sprite, "modulate", Color(1.0, 1.0, 1.0, 1.0), 0.05)
	
	if hp <= 0:
		mati()
	else:
		if waktu_cd_hurt <= 0.0 and sprite and sprite.sprite_frames and sprite.sprite_frames.has_animation("hurt"):
			waktu_cd_hurt = 0.8
			sprite.speed_scale = 1.0
			sprite.play("hurt")

func mati() -> void:
	status = Status.MATI
	sudah_mati = true
	panah_sudah_lepas = true
	remove_from_group("musuh")
	
	if bar_hp:
		bar_hp.hide()
	if label_nama:
		label_nama.hide()
		
	if sprite and sprite.sprite_frames and sprite.sprite_frames.has_animation("dead"):
		sprite.speed_scale = 1.0
		sprite.play("dead")
	else:
		var tw = create_tween()
		tw.tween_property(self, "modulate:a", 0.0, 0.3)
		tw.tween_callback(queue_free)

func _on_sprite_animation_finished() -> void:
	if not sprite:
		return
	if sprite.animation == "hurt":
		if not sudah_mati:
			if status == Status.MENYERANG:
				sprite.speed_scale = 1.0
				sprite.play("serang")
				sprite.set_frame_and_progress(0, 0.0)
				sprite.pause()
			else:
				sprite.speed_scale = speed_scale_jalan
				sprite.play("jalan")
	elif sprite.animation == "serang":
		cd_serang = jeda_serang
		if not sudah_mati:
			if status == Status.MENYERANG:
				sprite.set_frame_and_progress(0, 0.0)
				sprite.pause()
			else:
				sprite.speed_scale = speed_scale_jalan
				sprite.play("jalan")
	elif sprite.animation == "dead":
		var tw = create_tween()
		tw.tween_interval(0.5)
		tw.tween_property(self, "modulate:a", 0.0, 0.3)
		tw.tween_callback(queue_free)

func perbarui_bar_hp() -> void:
	if not bar_isi or not bar_latar:
		return
	var lebar_bar = bar_latar.size.x
	var rasio = clamp(float(hp) / float(hp_maks), 0.0, 1.0)
	bar_isi.size.x = lebar_bar * rasio
	if rasio > 0.5:
		bar_isi.color = Color(0.2, 0.9, 0.3, 0.9)
	elif rasio > 0.25:
		bar_isi.color = Color(0.9, 0.8, 0.2, 0.9)
	else:
		bar_isi.color = Color(0.9, 0.2, 0.2, 0.9)
