extends Node2D

enum Status {
	SPAWN,
	JALAN_KE_POS,
	DIAM,
	MENYERANG,
	TERKENA,
	MATI
}

@export_group("Visual & Status")
@export var tinggi_tampil: float = 44.0:
	set(val):
		tinggi_tampil = val
		_perbarui_skala()

@export var hadap_kiri_siap: bool = true:
	set(val):
		hadap_kiri_siap = val
		_terapkan_arah_hadap_siap()

@export var otomatis_deteksi_arah_jalur: bool = true

@export var hp_maks: int = 50
@export var kecepatan_jalan: float = 90.0

@export_group("Kemampuan Serang Api")
@export var damage_api: int = 12
@export var jangkauan_api: float = 130.0
@export var jeda_api: float = 1.2
@export var frame_lepas_fireball: int = 5

@export_group("Kemampuan Serang Pisau")
@export var damage_pisau: int = 8
@export var jarak_pisau: float = 38.0
@export var jeda_pisau: float = 0.7
@export var frame_lepas_pisau: int = 2

@export_group("Scene Terkait")
@export var scene_fireball: PackedScene = preload("res://scenes/objek/Fireball.tscn")
@export var scene_efek_hit: PackedScene = preload("res://scenes/objek/EfekHit.tscn")

var hp: int = 50
var status: Status = Status.SPAWN
var sudah_mati: bool = false
var slot_asal: Node2D = null
var titik_jaga: Vector2 = Vector2.ZERO

var cd_api: float = 0.0
var cd_pisau: float = 0.0
var waktu_cek_target: float = 0.0
var waktu_cd_hurt: float = 0.0
var target_terkunci: Node2D = null
var serangan_aktif: String = ""
var aksi_serang_tereksekusi: bool = false

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var bar_hp: Node2D = $BarHP
@onready var bar_isi: ColorRect = $BarHP/Latar/Isi
@onready var titik_sasaran: Marker2D = $TitikSasaran

const TINGGI_ASLI_PIKSEL: float = 66.0

func _ready() -> void:
	add_to_group("prajurit")
	y_sort_enabled = true
	z_index = 9
	hp = hp_maks
	status = Status.SPAWN
	_perbarui_skala()
	
	if sprite:
		sprite.play("idle")
		_terapkan_arah_hadap_siap()
		if not sprite.frame_changed.is_connected(_on_sprite_frame_changed):
			sprite.frame_changed.connect(_on_sprite_frame_changed)
		if not sprite.animation_finished.is_connected(_on_sprite_animation_finished):
			sprite.animation_finished.connect(_on_sprite_animation_finished)
		
	# Pop spawn animasi
	scale = Vector2(0.2, 0.2)
	var tw = create_tween()
	tw.tween_property(self, "scale", Vector2.ONE, 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	
	# Jika dijalankan mandiri (F6) dan belum diatur titik jaga
	if titik_jaga == Vector2.ZERO:
		atur_titik_jaga(global_position + Vector2(-60, 0))

func _perbarui_skala() -> void:
	if not sprite:
		return
	var s = tinggi_tampil / TINGGI_ASLI_PIKSEL
	sprite.scale = Vector2(s, s)

func atur_titik_jaga(target: Vector2, slot: Node2D = null) -> void:
	titik_jaga = target
	slot_asal = slot
	if slot_asal and "punya_prajurit" in slot_asal:
		slot_asal.punya_prajurit = true
		
	if otomatis_deteksi_arah_jalur:
		_tentukan_arah_hadap_dari_jalur(target)
		
	status = Status.JALAN_KE_POS
	if sprite:
		sprite.play("jalan")
		_sesuaikan_arah_hadap(titik_jaga.x - global_position.x)

func _process(delta: float) -> void:
	if status == Status.MATI or sudah_mati:
		return
		
	if cd_api > 0.0:
		cd_api -= delta
	if cd_pisau > 0.0:
		cd_pisau -= delta
	if waktu_cd_hurt > 0.0:
		waktu_cd_hurt -= delta
		
	if status == Status.JALAN_KE_POS:
		var arah = (titik_jaga - global_position)
		var jarak = arah.length()
		
		if jarak <= 3.0:
			global_position = titik_jaga
			status = Status.DIAM
			if sprite:
				sprite.play("idle")
				_terapkan_arah_hadap_siap()
		else:
			var step = kecepatan_jalan * delta
			if step >= jarak:
				global_position = titik_jaga
				status = Status.DIAM
				if sprite:
					sprite.play("idle")
					_terapkan_arah_hadap_siap()
			else:
				var gerak = arah.normalized() * step
				global_position += gerak
				_sesuaikan_arah_hadap(gerak.x)
				
	elif status == Status.DIAM:
		waktu_cek_target -= delta
		if waktu_cek_target <= 0.0:
			waktu_cek_target = 0.2
			var target = _cari_target_terdekat()
			if target:
				_sesuaikan_arah_hadap(target.global_position.x - global_position.x)
				var dist = global_position.distance_to(target.global_position)
				if dist <= jarak_pisau and cd_pisau <= 0.0:
					_mulai_serangan_pisau(target)
				elif dist <= jangkauan_api and cd_api <= 0.0:
					_mulai_serangan_fireball(target)
			else:
				_terapkan_arah_hadap_siap()
					
	elif status == Status.MENYERANG:
		if is_instance_valid(target_terkunci) and ("sudah_mati" not in target_terkunci or not target_terkunci.sudah_mati):
			_sesuaikan_arah_hadap(target_terkunci.global_position.x - global_position.x)

func _cari_target_terdekat() -> Node2D:
	var musuh_list = get_tree().get_nodes_in_group("musuh")
	var target_terbaik: Node2D = null
	var jarak_terdekat: float = jangkauan_api + 1.0
	
	for m in musuh_list:
		var musuh = m as Node2D
		if not musuh or ("sudah_mati" in musuh and musuh.sudah_mati):
			continue
			
		var jarak = global_position.distance_to(musuh.global_position)
		if jarak <= jangkauan_api and jarak < jarak_terdekat:
			jarak_terdekat = jarak
			target_terbaik = musuh
			
	return target_terbaik

func _mulai_serangan_pisau(target: Node2D) -> void:
	target_terkunci = target
	serangan_aktif = "pisau"
	aksi_serang_tereksekusi = false
	status = Status.MENYERANG
	if sprite:
		sprite.play("pisau")

func _mulai_serangan_fireball(target: Node2D) -> void:
	target_terkunci = target
	serangan_aktif = "fireball"
	aksi_serang_tereksekusi = false
	status = Status.MENYERANG
	if sprite:
		sprite.play("fireball")

func _on_sprite_frame_changed() -> void:
	if not sprite or status != Status.MENYERANG:
		return
		
	if serangan_aktif == "fireball" and sprite.frame == frame_lepas_fireball and not aksi_serang_tereksekusi:
		aksi_serang_tereksekusi = true
		_lepas_fireball()
	elif serangan_aktif == "pisau" and sprite.frame == frame_lepas_pisau and not aksi_serang_tereksekusi:
		aksi_serang_tereksekusi = true
		_eksekusi_pisau()

func _lepas_fireball() -> void:
	if not scene_fireball:
		return
	var fb = scene_fireball.instantiate() as Node2D
	if not fb:
		return
		
	var offset_x = -16.0 if sprite.flip_h else 16.0
	fb.global_position = global_position + Vector2(offset_x, -24.0)
	fb.target = target_terkunci
	fb.damage = damage_api
	
	if get_tree() and get_tree().current_scene:
		get_tree().current_scene.add_child(fb)
	elif get_parent():
		get_parent().add_child(fb)

func _eksekusi_pisau() -> void:
	if is_instance_valid(target_terkunci) and ("sudah_mati" in target_terkunci) and not target_terkunci.sudah_mati:
		if target_terkunci.has_method("terima_damage"):
			target_terkunci.terima_damage(damage_pisau)
			
		if scene_efek_hit:
			var efek = scene_efek_hit.instantiate() as Node2D
			if efek:
				var pos_kena = target_terkunci.global_position + Vector2(0, -18)
				if target_terkunci.has_method("get_posisi_sasaran"):
					pos_kena = target_terkunci.get_posisi_sasaran()
				efek.global_position = pos_kena
				efek.scale = Vector2(0.65, 0.65)
				if get_tree() and get_tree().current_scene:
					get_tree().current_scene.add_child(efek)
				elif get_parent():
					get_parent().add_child(efek)

func _on_sprite_animation_finished() -> void:
	if not sprite:
		return
	if sprite.animation == "hurt":
		if status == Status.TERKENA and not sudah_mati:
			status = Status.DIAM
			sprite.play("idle")
			_terapkan_arah_hadap_siap()
	elif sprite.animation == "dead":
		var tw = create_tween()
		tw.tween_interval(0.5)
		tw.tween_property(self, "modulate:a", 0.0, 0.3)
		tw.tween_callback(queue_free)
	elif status == Status.MENYERANG:
		if serangan_aktif == "fireball":
			cd_api = jeda_api
		elif serangan_aktif == "pisau":
			cd_pisau = jeda_pisau
			
		serangan_aktif = ""
		target_terkunci = null
		status = Status.DIAM
		sprite.play("idle")
		_terapkan_arah_hadap_siap()

func _tentukan_arah_hadap_dari_jalur(pos: Vector2) -> void:
	var nodes = get_tree().get_nodes_in_group("jalur_musuh")
	var jalur: Path2D = null
	if nodes.size() > 0:
		jalur = nodes[0] as Path2D
	elif get_tree().current_scene:
		jalur = get_tree().current_scene.find_child("JalurMusuh", true, false) as Path2D
		
	if jalur and jalur.curve:
		var pos_lokal = jalur.to_local(pos)
		var offset_jalur = jalur.curve.get_closest_offset(pos_lokal)
		var p_curr = jalur.curve.sample_baked(offset_jalur)
		var p_next = jalur.curve.sample_baked(min(offset_jalur + 5.0, jalur.curve.get_baked_length()))
		var arah_musuh = (p_next - p_curr).normalized()
		# Musuh datang DARI arah yang berlawanan (-arah_musuh):
		# Jika arah perjalanan musuh x > 0 (ke kanan), musuh datang dari kiri -> hadap kiri
		if arah_musuh.x > 0.05:
			hadap_kiri_siap = true
		elif arah_musuh.x < -0.05:
			hadap_kiri_siap = false

func _terapkan_arah_hadap_siap() -> void:
	if sprite:
		sprite.flip_h = hadap_kiri_siap

func _sesuaikan_arah_hadap(arah_x: float) -> void:
	if not sprite:
		return
	if arah_x < -0.1:
		sprite.flip_h = true  # Menghadap ke kiri
	elif arah_x > 0.1:
		sprite.flip_h = false # Menghadap ke kanan

func perbarui_bar_hp() -> void:
	if bar_isi:
		var rasio = clampf(float(hp) / float(hp_maks), 0.0, 1.0)
		bar_isi.size.x = 32.0 * rasio

func terima_damage(jumlah: int) -> void:
	if status == Status.MATI or sudah_mati:
		return
		
	hp = maxi(0, hp - jumlah)
	perbarui_bar_hp()
	
	# Efek kedip putih singkat
	var tw = create_tween()
	tw.tween_property(sprite, "modulate", Color(2.5, 2.5, 2.5, 1.0), 0.05)
	tw.tween_property(sprite, "modulate", Color(1.0, 1.0, 1.0, 1.0), 0.05)
	
	if hp <= 0:
		mati()
	else:
		# Jika sedang menyerang cukup kedip putih tanpa memotong animasi serangan
		if status != Status.MENYERANG and waktu_cd_hurt <= 0.0:
			waktu_cd_hurt = 0.8
			status = Status.TERKENA
			if sprite and sprite.sprite_frames and sprite.sprite_frames.has_animation("hurt"):
				sprite.play("hurt")

func mati() -> void:
	status = Status.MATI
	sudah_mati = true
	remove_from_group("prajurit")
	
	if slot_asal and "punya_prajurit" in slot_asal:
		slot_asal.punya_prajurit = false
		
	if bar_hp:
		bar_hp.hide()
		
	if sprite and sprite.sprite_frames and sprite.sprite_frames.has_animation("dead"):
		sprite.play("dead")
	else:
		var tw = create_tween()
		tw.tween_property(self, "modulate:a", 0.0, 0.3)
		tw.tween_callback(queue_free)
