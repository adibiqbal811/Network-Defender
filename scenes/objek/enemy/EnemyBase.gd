class_name EnemyBase
extends PathFollow2D

## Base class untuk seluruh tipe musuh (Cyber Attack).
## Menangani pergerakan (PathFollow2D), HP, interaksi pertarungan dengan Prajurit & Tower,
## damage kelipatan 20 per wave level, dan Animasi Kematian TANPA GLITCH/BLINK.

# --- EXPORT VARIABLES ---
@export var attack_type: String = "PHISHING" # "PHISHING" atau "DDOS"
@export var enemy_type: String = "PHISHING"
@export var max_hp: int = 200
@export var speed: float = 45.0 # piksel per detik (dioptimalkan lebih lambat & pas)
@export var damage_to_server: int = 1
@export var melee_damage: int = 10 # Scaling sesuai wave (Wave 1: 10, Wave 2: 20, Wave 3: 40, Wave 4: 60, Wave 5: 80)
@export var melee_attack_interval: float = 1.1 # Jeda serang balik ke prajurit & tower
@export var attack_tower_range: float = 105.0 # Radius mendeteksi & menyerang tower dari samping jalur
@export var attack_defender_range: float = 48.0 # Radius serang jarak dekat (melee) ke prajurit/wizard
@export var reward_packet: int = 2
@export var display_height: float = 46.0 # Tinggi proporsional sama persis dengan prajurit
@export var scene_teks_melayang: PackedScene = preload("res://scenes/ui/TeksMelayang.tscn")

const SCENE_PANAH_MUSUH = preload("res://scenes/objek/PanahMusuh.tscn")

# --- SIGNALS ---
signal enemy_died(enemy: EnemyBase)
signal hp_updated(current_hp: int, max_hp: int)

# --- RUNTIME VARIABLES ---
var hp: int
var is_dead: bool = false
var last_global_pos: Vector2 = Vector2.ZERO

# Level Wave untuk scaling damage
var wave_level: int = 1:
	set(val):
		wave_level = maxi(1, val)
		perbarui_damage_wave()

func perbarui_damage_wave() -> void:
	var clean_type = (enemy_type if not enemy_type.is_empty() else attack_type).to_upper()
	if clean_type == "DDOS":
		match wave_level:
			1, 2: melee_damage = 10
			3: melee_damage = 20
			4: melee_damage = 30
			5: melee_damage = 40
			_: melee_damage = 40 + (wave_level - 5) * 10
	elif clean_type == "BRUTE_FORCE":
		match wave_level:
			1, 2: melee_damage = 22
			3: melee_damage = 30
			4: melee_damage = 36
			5: melee_damage = 42
			6: melee_damage = 48
			7: melee_damage = 54
			_: melee_damage = 60
	elif clean_type == "SQL_INJECTION":
		match wave_level:
			1, 2: melee_damage = 14
			3: melee_damage = 18
			4: melee_damage = 22
			5: melee_damage = 26
			6: melee_damage = 30
			7: melee_damage = 34
			_: melee_damage = 38
	elif clean_type == "RANSOMWARE":
		match wave_level:
			1, 2: melee_damage = 16
			3: melee_damage = 22
			4: melee_damage = 28
			5: melee_damage = 34
			6: melee_damage = 40
			7: melee_damage = 46
			_: melee_damage = 52
	else:
		# Phishing (default)
		match wave_level:
			1: melee_damage = 10
			2: melee_damage = 15
			3: melee_damage = 20
			4: melee_damage = 25
			5: melee_damage = 30
			_: melee_damage = 30 + (wave_level - 5) * 5

# Variasi Gerak Jalur (Musuh menyebar merata, tidak berbaris kaku)
var lane_offset: float = 0.0
var facing_right: bool = true

# Sistem Duel Prajurit & Wizard
var is_blocked: bool = false
var blocking_soldier: Node2D = null
var is_attacking_soldier: bool = false
var target_soldier: Node2D = null

# Sistem Serangan ke Tower
var is_attacking_tower: bool = false
var target_tower: Node2D = null

var can_melee_attack: bool = true
var timer_melee: Timer = null
var kecepatan_level3_disesuaikan: bool = false

var sudah_mati: bool:
	get:
		return is_dead
	set(val):
		is_dead = val

var nama_serangan: String:
	get:
		return attack_type
	set(val):
		attack_type = val
		enemy_type = val

var GameState: Node:
	get:
		if is_inside_tree():
			return get_tree().root.get_node_or_null("GameState")
		var ml = Engine.get_main_loop() as SceneTree
		if ml and ml.root:
			return ml.root.get_node_or_null("GameState")
		return null

@onready var sprite: AnimatedSprite2D = get_node_or_null("AnimatedSprite2D")
@onready var collision_shape: CollisionShape2D = get_node_or_null("CollisionShape2D")
@onready var hp_bar_fill: ColorRect = get_node_or_null("BarHP/Isi")
@onready var label_name: Label = get_node_or_null("LabelNama")

func _ready() -> void:
	add_to_group("musuh")
	hp = max_hp
	loop = false
	rotates = false
	perbarui_damage_wave()
	
	# Pengurangan kecepatan gerak seluruh jenis musuh khusus di Level 3 (30% lebih lambat)
	if GameState and GameState.level_saat_ini == 3 and not kecepatan_level3_disesuaikan:
		kecepatan_level3_disesuaikan = true
		speed *= 0.70

	# Variasi acak posisi jalur agar musuh menyebar dinamis tanpa berkedip
	lane_offset = randf_range(-12.0, 12.0)
	v_offset = lane_offset
	speed *= randf_range(0.95, 1.05)
	
	timer_melee = Timer.new()
	timer_melee.name = "TimerMelee"
	timer_melee.one_shot = true
	timer_melee.timeout.connect(func(): can_melee_attack = true)
	add_child(timer_melee)
	
	if label_name:
		label_name.text = attack_type
		
	if sprite:
		var s = display_height / 64.0
		sprite.scale = Vector2(s, s)
		# Linear with mipmaps untuk tampilan HD 2D halus tanpa shimmer piksel
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		if not sprite.animation_finished.is_connected(_on_sprite_animation_finished):
			sprite.animation_finished.connect(_on_sprite_animation_finished)
		if sprite.sprite_frames:
			if sprite.sprite_frames.has_animation("walk"):
				sprite.play("walk")
			elif sprite.sprite_frames.has_animation("jalan"):
				sprite.play("jalan")
				
	last_global_pos = global_position
	update_orientation_from_path()
	update_hp_bar()

## Selesai animasi serang: beralih ke IDLE bersiap, BUKAN WALK.
## Ini mencegah glitch frame dan 100% menghilangkan bug kedip (ngeblink)!
func _on_sprite_animation_finished() -> void:
	if is_dead:
		return
	if (is_blocked or is_attacking_soldier or is_attacking_tower) and sprite and sprite.sprite_frames:
		if sprite.sprite_frames.has_animation("idle"):
			sprite.play("idle")

func _process(delta: float) -> void:
	if is_dead:
		return
		
	# 1. Prioritas Pertama: Bertarung Melawan Prajurit & Wizard di Jalur
	if _tangani_serangan_prajurit():
		return
			
	# 2. Prioritas Kedua: Menyerang Tower Pertahanan Terdekat
	# Jika musuh berada di dekat tower, musuh akan berhenti dan menghajar tower!
	if _tangani_serangan_tower():
		return
		
	# 3. Prioritas Ketiga: Pergerakan Normal Menuju Server
	if sprite and sprite.sprite_frames:
		if sprite.animation != "walk" and sprite.animation != "jalan":
			if sprite.sprite_frames.has_animation("walk"):
				sprite.play("walk")
			elif sprite.sprite_frames.has_animation("jalan"):
				sprite.play("jalan")
				
	progress += speed * delta
	v_offset = lane_offset
	
	# Orientasi hadap kurva yang stabil dan bebas flicker
	update_orientation_from_path()
	last_global_pos = global_position
	
	if progress_ratio >= 1.0:
		reach_server()

## Logika mendeteksi dan menyerang Prajurit / Wizard terdekat
func _tangani_serangan_prajurit() -> bool:
	# A. Jika ada prajurit yang sedang memblokir secara langsung (Melee duel)
	if is_blocked and is_instance_valid(blocking_soldier):
		if not is_defender_dead(blocking_soldier):
			is_attacking_soldier = true
			target_soldier = blocking_soldier
			_hadap_ke_posisi(blocking_soldier.global_position)
			if can_melee_attack:
				attack_soldier(blocking_soldier)
			return true
		else:
			is_blocked = false
			blocking_soldier = null
			is_attacking_soldier = false
			target_soldier = null

	# B. Pindai unit Prajurit / Wizard terdekat di sekitar musuh
	if not is_inside_tree() or not get_tree():
		return false

	var jangkauan_serang_unit = attack_defender_range
	var target_unit: Node2D = null
	var min_jarak: float = jangkauan_serang_unit
	
	var daftar_prajurit = get_tree().get_nodes_in_group("prajurit")
	for u in daftar_prajurit:
		if not is_instance_valid(u) or is_defender_dead(u):
			continue
		if "sudah_di_jalur" in u and not u.sudah_di_jalur:
			continue
		# Batasi deteksi hanya pada jalur yang sama (selisih vertikal Y <= 75 px)
		if abs(u.global_position.y - global_position.y) > 75.0:
			continue
		var dist = global_position.distance_to(u.global_position)
		if dist <= jangkauan_serang_unit and dist < min_jarak:
			min_jarak = dist
			target_unit = u
			
	if target_unit:
		is_attacking_soldier = true
		target_soldier = target_unit
		_hadap_ke_posisi(target_unit.global_position)
		if can_melee_attack:
			attack_soldier(target_unit)
		return true

	is_attacking_soldier = false
	target_soldier = null
	return false

func _hadap_ke_posisi(pos_target: Vector2) -> void:
	if sprite:
		var dx = pos_target.x - global_position.x
		if abs(dx) > 6.0:
			sprite.flip_h = (dx < 0.0)

func is_defender_dead(unit: Node2D) -> bool:
	if not is_instance_valid(unit):
		return true
	if "current_state" in unit:
		# Baik Soldier maupun Wizard memiliki State.DEAD = 4
		if unit.current_state == 4:
			return true
	if "current_hp" in unit and unit.current_hp <= 0:
		return true
	if "hp" in unit and unit.hp <= 0:
		return true
	if "sudah_mati" in unit and unit.sudah_mati:
		return true
	if "is_dead" in unit and unit.is_dead:
		return true
	return false

## Logika mendeteksi dan menyerang Tower terdekat
func _tangani_serangan_tower() -> bool:
	# Cek apakah target tower yang sudah ada masih berdiri
	if target_tower and is_instance_valid(target_tower):
		var tower_hancur = bool(target_tower.get("is_destroyed"))
		var dist = global_position.distance_to(target_tower.global_position)
		if not tower_hancur and dist <= attack_tower_range:
			is_attacking_tower = true
			if sprite:
				var dx_tower = target_tower.global_position.x - global_position.x
				if abs(dx_tower) > 6.0:
					sprite.flip_h = (dx_tower < 0.0)
					
			if can_melee_attack:
				attack_target_tower(target_tower)
			return true
		else:
			target_tower = null
			is_attacking_tower = false
	else:
		target_tower = null
		is_attacking_tower = false
		
	# Pindai tower dalam jangkauan
	if not is_inside_tree() or not get_tree():
		return false
	var daftar_tower = get_tree().get_nodes_in_group("tower")
	for t in daftar_tower:
		if is_instance_valid(t) and not bool(t.get("is_destroyed")):
			if global_position.distance_to(t.global_position) <= attack_tower_range:
				target_tower = t
				is_attacking_tower = true
				if sprite:
					var dx_tower = target_tower.global_position.x - global_position.x
					if abs(dx_tower) > 6.0:
						sprite.flip_h = (dx_tower < 0.0)
				if can_melee_attack:
					attack_target_tower(target_tower)
				return true
				
	return false

## Menghitung orientasi hadap stabil dari tangen kurva statis jalur
## Menggunakan deadzone stabil (3.0 px) agar tidak berkedip di belokan vertikal
func update_orientation_from_path() -> void:
	if not get_parent() or not (get_parent() is Path2D):
		return
	var path_node: Path2D = get_parent() as Path2D
	if not path_node.curve:
		return
		
	var p_cur = path_node.curve.sample_baked(progress)
	var p_next = path_node.curve.sample_baked(progress + 10.0)
	var dx = p_next.x - p_cur.x
	
	# Deadzone 3.0 px: Jika bergerak vertikal, pertahankan hadap terakhir tanpa berkedip
	if abs(dx) > 3.0:
		var should_face_right = (dx > 0.0)
		if should_face_right != facing_right:
			facing_right = should_face_right
			if sprite:
				sprite.flip_h = not facing_right

## Menyerang prajurit/wizard secara jarak dekat (melee) dengan damage kelipatan 20 per wave
func attack_soldier(soldier: Node2D) -> void:
	if not is_instance_valid(soldier) or is_dead:
		return
		
	can_melee_attack = false
	timer_melee.start(melee_attack_interval)
	
	if sprite and sprite.sprite_frames:
		for a_name in ["attack", "attack_1", "serang"]:
			if sprite.sprite_frames.has_animation(a_name):
				sprite.play(a_name)
				break
				
	# Seluruh musuh menyerang jarak dekat (melee fisik)
	putar_suara_serang()
	if soldier.has_method("take_damage"):
		soldier.take_damage(melee_damage)
	elif soldier.has_method("terima_damage"):
		soldier.terima_damage(melee_damage)

## Menyerang tower pertahanan dengan damage kelipatan 20 per wave
func attack_target_tower(tower: Node2D) -> void:
	if not is_instance_valid(tower) or is_dead:
		return
		
	can_melee_attack = false
	timer_melee.start(melee_attack_interval)
	
	if sprite and sprite.sprite_frames:
		for a_name in ["attack", "attack_1", "serang"]:
			if sprite.sprite_frames.has_animation(a_name):
				sprite.play(a_name)
				break
				
	putar_suara_serang()
	if tower.has_method("take_damage"):
		tower.take_damage(melee_damage)

func putar_suara_serang() -> void:
	var am = get_tree().root.get_node_or_null("AudioManager") if is_inside_tree() else null
	if not am:
		return
	var clean_type = (enemy_type if not enemy_type.is_empty() else attack_type).to_upper()
	if clean_type == "DDOS":
		if am.has_method("putar_sfx_enemy_ddos"):
			am.putar_sfx_enemy_ddos()
	elif clean_type == "BRUTE_FORCE":
		if am.has_method("putar_sfx_enemy_brute_force"):
			am.putar_sfx_enemy_brute_force()
	elif clean_type == "SQL_INJECTION":
		if am.has_method("putar_sfx_enemy_sql_injection"):
			am.putar_sfx_enemy_sql_injection()
	else:
		if am.has_method("putar_sfx_enemy_phishing"):
			am.putar_sfx_enemy_phishing()

func reach_server() -> void:
	if is_dead:
		return
	is_dead = true
	remove_from_group("musuh")
	if GameState and GameState.has_method("kurangi_nyawa"):
		GameState.kurangi_nyawa(damage_to_server)
	queue_free()

func take_damage(amount: int) -> void:
	if is_dead:
		return
		
	hp -= amount
	hp_updated.emit(hp, max_hp)
	update_hp_bar()
	
	if hp <= 0:
		die()

func terima_damage(jumlah: int) -> void:
	take_damage(jumlah)

func die() -> void:
	if is_dead:
		return
	is_dead = true
	is_blocked = false
	is_attacking_tower = false
	blocking_soldier = null
	target_tower = null
	enemy_died.emit(self)
	remove_from_group("musuh")
	
	if GameState and GameState.has_method("tambah_packet") and reward_packet > 0:
		GameState.tambah_packet(reward_packet)
	
	speed = 0.0
	
	if has_node("CollisionShape2D"):
		$CollisionShape2D.set_deferred("disabled", true)
	elif collision_shape:
		collision_shape.set_deferred("disabled", true)
	elif has_node("Area2D/CollisionShape2D"):
		$Area2D/CollisionShape2D.set_deferred("disabled", true)
		
	if has_node("AnimatedSprite2D"):
		var anim: AnimatedSprite2D = $AnimatedSprite2D
		var anim_dimainkan = false
		for a_name in ["death", "dead", "mati"]:
			if anim.sprite_frames and anim.sprite_frames.has_animation(a_name):
				anim.play(a_name)
				anim_dimainkan = true
				await anim.animation_finished
				break
		if not anim_dimainkan:
			var tw = create_tween()
			tw.tween_property(anim, "modulate:a", 0.0, 0.20)
			await tw.finished
			
	queue_free()

func update_hp_bar() -> void:
	if not hp_bar_fill:
		return
	var rasio = clamp(float(hp) / float(max_hp), 0.0, 1.0)
	hp_bar_fill.size.x = 36.0 * rasio
	if rasio > 0.5:
		hp_bar_fill.color = Color(0.2, 0.9, 0.3, 0.9)
	elif rasio > 0.25:
		hp_bar_fill.color = Color(0.9, 0.8, 0.2, 0.9)
	else:
		hp_bar_fill.color = Color(0.9, 0.2, 0.2, 0.9)

func perbarui_bar_hp() -> void:
	update_hp_bar()

func tampilkan_teks_melayang(pesan: String, warna: Color = Color.WHITE, offset_y: float = -75.0) -> void:
	if scene_teks_melayang:
		var teks = scene_teks_melayang.instantiate() as Node2D
		teks.global_position = global_position + Vector2(0, offset_y)
		var target_parent = get_tree().current_scene if (get_tree() and get_tree().current_scene) else get_parent()
		if target_parent:
			target_parent.add_child(teks)
		else:
			add_child(teks)
		if teks.has_method("set_teks"):
			teks.set_teks(pesan, warna)
