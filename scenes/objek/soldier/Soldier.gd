class_name Soldier
extends CharacterBody2D

## Unit Prajurit Penjaga Jaringan (Cyber Defender Guard)
## Mengambil inspirasi mekanisme barrack soldier pada Kingdom Rush:
## Menjaga titik jalur, menghadang musuh (block), bertarung jarak dekat (melee), dan respawn.

enum State {
	IDLE,
	WALK_TO_ENEMY,
	ATTACKING,
	RETURN_TO_POST,
	DEAD
}

# --- EXPORT STATS ---
@export var soldier_name: String = "Cyber Guard"
@export var max_hp: int = 150
@export var attack_damage: int = 30
@export var attack_cooldown: float = 1.0 # Jeda antar serangan melee (detik)
@export var move_speed: float = 95.0
@export var guard_radius: float = 140.0 # Radius area patroli / deteksi dekat pos jalur
@export var attack_range: float = 110.0 # Jarak kontak serang
@export var respawn_duration: float = 10.0 # Waktu respawn setelah gugur (detik)

# --- SIGNALS ---
signal soldier_died(soldier: Soldier)
signal soldier_respawned(soldier: Soldier)
signal hp_changed(current: int, total: int)

# --- STATE VARIABLES ---
var current_hp: int
var current_state: State = State.IDLE
var home_position: Vector2 = Vector2.ZERO # Titik formasi penjagaan unik di jalur
var GameState: Node:
	get:
		if is_inside_tree() and get_tree() and get_tree().root:
			return get_tree().root.get_node_or_null("GameState")
		return null

var target_enemy: Node2D = null
var can_attack: bool = true
var sudah_di_jalur: bool = false # Hanya bisa menyerang ketika sudah berada di jalur!

var sudah_mati: bool:
	get:
		return current_state == State.DEAD

# Node References
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var bar_hp: Node2D = get_node_or_null("BarHP")
@onready var bar_isi: ColorRect = get_node_or_null("BarHP/Isi")
@onready var label_nama: Label = get_node_or_null("LabelNama")

var timer_attack: Timer
var timer_respawn: Timer

func _ready() -> void:
	add_to_group("prajurit")
	current_hp = max_hp
	if home_position == Vector2.ZERO or global_position.distance_to(home_position) <= 12.0:
		home_position = global_position
		sudah_di_jalur = true
	else:
		sudah_di_jalur = false
		
	# Setup Timer Serangan
	timer_attack = Timer.new()
	timer_attack.name = "TimerAttack"
	timer_attack.one_shot = true
	timer_attack.timeout.connect(func(): can_attack = true)
	add_child(timer_attack)
	
	# Setup Timer Respawn
	timer_respawn = Timer.new()
	timer_respawn.name = "TimerRespawn"
	timer_respawn.one_shot = true
	timer_respawn.timeout.connect(_on_respawn_timeout)
	add_child(timer_respawn)
	
	if label_nama:
		label_nama.text = soldier_name
		
	if sprite:
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		sprite.animation_finished.connect(_on_animation_finished)
		
	update_hp_bar()
	play_animation("idle")

func _on_animation_finished() -> void:
	if sprite and sprite.animation == "attack" and current_state == State.ATTACKING:
		play_animation("idle")

func _physics_process(delta: float) -> void:
	if current_state == State.DEAD:
		return
		
	# 1. Bersihkan target jika musuh sudah mati atau keluar pohon scene
	if target_enemy:
		if not is_instance_valid(target_enemy) or is_enemy_dead(target_enemy):
			disengage_enemy()
			
	# 2. State Machine Logic
	match current_state:
		State.IDLE:
			# Jika belum berada di jalur, harus berjalan menuju jalur terlebih dahulu!
			if not sudah_di_jalur:
				current_state = State.RETURN_TO_POST
				return
				
			# Cari musuh dalam area penjagaan di jalur
			var enemy = scan_enemy_in_guard_area()
			if enemy:
				engage_enemy(enemy)
			else:
				# Jika jauh dari home position formasi, kembali ke pos jaga
				if global_position.distance_to(home_position) > 10.0:
					current_state = State.RETURN_TO_POST
					
		State.WALK_TO_ENEMY:
			if not sudah_di_jalur or not is_instance_valid(target_enemy):
				current_state = State.RETURN_TO_POST
				return
				
			var dist = global_position.distance_to(target_enemy.global_position)
			# Mendekat hingga jarak kontak fisik melee untuk berduel langsung
			if dist <= 34.0:
				current_state = State.ATTACKING
				block_enemy(target_enemy, true)
			else:
				# Jangan mengejar melebihi batas jangkauan pos jalur
				if global_position.distance_to(home_position) > guard_radius:
					disengage_enemy()
					return
				move_towards(target_enemy.global_position, delta)
				play_animation("walk")
				
		State.ATTACKING:
			if not sudah_di_jalur or not is_instance_valid(target_enemy):
				disengage_enemy()
				return
				
			# Pastikan musuh tetap tertahan di tempat saat berduel jarak dekat
			block_enemy(target_enemy, true)
			
			var dist = global_position.distance_to(target_enemy.global_position)
			if dist > 46.0:
				# Musuh terdorong atau bergeser menjauh, kejar kembali ke jarak melee
				current_state = State.WALK_TO_ENEMY
				return
				
			# Menghadap ke musuh
			update_facing(target_enemy.global_position.x - global_position.x)
			
			# Lakukan serangan melee jika cooldown siap
			if can_attack:
				perform_melee_attack()
				
		State.RETURN_TO_POST:
			var dist_to_home = global_position.distance_to(home_position)
			if dist_to_home <= 8.0:
				global_position = home_position
				current_state = State.IDLE
				sudah_di_jalur = true
				play_animation("idle")
			else:
				# Jika belum berada di jalur, prajurit HANYA bergerak lurus ke pos jalur
				# TIDAK BISA menyerang dan TIDAK BISA menghadang musuh sebelum sampai di jalur!
				if not sudah_di_jalur:
					move_towards(home_position, delta)
					play_animation("walk")
				else:
					# Prajurit sudah berada di jalur, cek musuh yang melintas dekat pos jaga
					var enemy = scan_enemy_in_guard_area()
					if enemy:
						engage_enemy(enemy)
					else:
						move_towards(home_position, delta)
						play_animation("walk")

func move_towards(target_pos: Vector2, delta: float) -> void:
	var dir = (target_pos - global_position).normalized()
	update_facing(dir.x)
	global_position += dir * move_speed * delta

func update_facing(dx: float) -> void:
	if sprite:
		# Ninja Monk secara alami menghadap ke KANAN pada aset spritesheet.
		# Maka jika bergerak ke kanan (dx > 0.1) -> flip_h = false.
		# Jika bergerak ke kiri (dx < -0.1) -> flip_h = true.
		if dx > 0.1:
			sprite.flip_h = false
		elif dx < -0.1:
			sprite.flip_h = true

func play_animation(anim_name: String) -> void:
	if sprite and sprite.sprite_frames and sprite.sprite_frames.has_animation(anim_name):
		if sprite.animation != anim_name or not sprite.is_playing():
			sprite.play(anim_name)

func scan_enemy_in_guard_area() -> Node2D:
	# Jika prajurit belum berada di pos jalurnya, TIDAK BISA mendeteksi atau menyerang musuh!
	if not sudah_di_jalur:
		return null
		
	var enemies = get_tree().get_nodes_in_group("musuh")
	var closest_enemy: Node2D = null
	var min_dist: float = guard_radius
	
	for e in enemies:
		var node = e as Node2D
		if not node or not is_instance_valid(node) or is_enemy_dead(node):
			continue
			
		# Jangan mendeteksi musuh di jalur seberang yang terhalang pohon / beda jalur vertikal (khusus Level 1)
		if GameState and GameState.level_saat_ini == 1 and abs(node.global_position.y - home_position.y) > 75.0:
			continue
			
		# Hanya mendeteksi musuh di sekitar titik pos jaga di jalur (bukan jalur seberang)
		var dist_pos = home_position.distance_to(node.global_position)
		if dist_pos <= min_dist:
			min_dist = dist_pos
			closest_enemy = node
			
	return closest_enemy

func engage_enemy(enemy: Node2D) -> void:
	if not sudah_di_jalur:
		return
	target_enemy = enemy
	current_state = State.WALK_TO_ENEMY

func block_enemy(enemy: Node2D, is_blocked: bool) -> void:
	if not is_instance_valid(enemy):
		return
	if is_blocked and not sudah_di_jalur:
		return
	# Set properti penghadangan pada musuh (Kingdom Rush Melee Block)
	if "is_blocked" in enemy:
		enemy.is_blocked = is_blocked
	if "blocking_soldier" in enemy:
		enemy.blocking_soldier = self if is_blocked else null

func perform_melee_attack() -> void:
	if not is_instance_valid(target_enemy) or not sudah_di_jalur:
		return
		
	can_attack = false
	timer_attack.start(attack_cooldown)
	play_animation("attack")
	
	var am = get_tree().root.get_node_or_null("AudioManager") if is_inside_tree() else null
	if am and am.has_method("putar_sfx_cyber_guard"):
		am.putar_sfx_cyber_guard()
	
	# Berikan damage ke musuh (dengan multiplier tipe musuh)
	var dmg = hitung_damage_ke_musuh(target_enemy)
	if target_enemy.has_method("take_damage"):
		target_enemy.take_damage(dmg)
	elif target_enemy.has_method("terima_damage"):
		target_enemy.terima_damage(dmg)

## Menghitung damage Cyber Guard ke musuh berdasarkan tipe serangan.
## Cyber Guard (prajurit pertahanan jaringan) KUAT melawan serangan sosial/rekayasa
## (PHISHING/DDoS) namun LEMAH melawan serangan kode berbahaya (MALWARE/RANSOMWARE).
func hitung_damage_ke_musuh(enemy: Node2D) -> int:
	var tipe := ""
	if enemy and "attack_type" in enemy:
		tipe = str(enemy.attack_type)
	elif enemy and "enemy_type" in enemy:
		tipe = str(enemy.enemy_type)
	tipe = tipe.strip_edges().to_upper()

	var mult := 1.0
	if tipe == "PHISHING" or tipe == "DDOS":
		mult = 2.0
	elif tipe == "MALWARE" or tipe == "RANSOMWARE":
		mult = 0.5
	return maxi(1, int(round(attack_damage * mult)))

func disengage_enemy() -> void:
	if is_instance_valid(target_enemy):
		block_enemy(target_enemy, false)
	target_enemy = null
	if current_state != State.DEAD:
		current_state = State.RETURN_TO_POST

func is_enemy_dead(enemy: Node2D) -> bool:
	if not is_instance_valid(enemy):
		return true
	if "is_dead" in enemy and enemy.is_dead:
		return true
	if "sudah_mati" in enemy and enemy.sudah_mati:
		return true
	return false

## Menerima damage dari musuh saat pertarungan melee
func take_damage(amount: int) -> void:
	if current_state == State.DEAD:
		return
		
	current_hp = max(0, current_hp - amount)
	hp_changed.emit(current_hp, max_hp)
	update_hp_bar()
	
	# Efek kedip merah saat terkena serangan musuh
	if sprite:
		var tw = create_tween()
		tw.tween_property(sprite, "modulate", Color(2.5, 0.4, 0.4, 1.0), 0.06)
		tw.tween_property(sprite, "modulate", Color(1.0, 1.0, 1.0, 1.0), 0.06)
		
	if current_hp <= 0:
		die()

func terima_damage(amount: int) -> void:
	take_damage(amount)

func die() -> void:
	if current_state == State.DEAD:
		return
		
	current_state = State.DEAD
	sudah_di_jalur = false
	disengage_enemy()
	soldier_died.emit(self)
	
	if collision_shape:
		collision_shape.set_deferred("disabled", true)
	if bar_hp:
		bar_hp.visible = false
		
	play_animation("death")
	
	# Hilangkan prajurit setelah gugur, pemain dapat merekrut prajurit baru sepuasnya (1 packet)
	var tw = create_tween()
	tw.tween_interval(1.2)
	tw.tween_property(self, "modulate:a", 0.0, 0.4)
	tw.tween_callback(queue_free)

func _on_respawn_timeout() -> void:
	respawn()

func respawn() -> void:
	current_hp = max_hp
	global_position = home_position
	current_state = State.IDLE
	can_attack = true
	sudah_di_jalur = true
	
	if collision_shape:
		collision_shape.set_deferred("disabled", false)
	if bar_hp:
		bar_hp.visible = true
	if sprite:
		sprite.modulate = Color.WHITE
		
	update_hp_bar()
	play_animation("idle")
	soldier_respawned.emit(self)

func update_hp_bar() -> void:
	if not bar_isi:
		return
	var rasio = clamp(float(current_hp) / float(max_hp), 0.0, 1.0)
	bar_isi.size.x = 28.0 * rasio
	if rasio > 0.5:
		bar_isi.color = Color(0.2, 0.9, 0.3, 0.9) # Hijau
	elif rasio > 0.25:
		bar_isi.color = Color(0.9, 0.8, 0.2, 0.9) # Kuning
	else:
		bar_isi.color = Color(0.9, 0.2, 0.2, 0.9) # Merah
