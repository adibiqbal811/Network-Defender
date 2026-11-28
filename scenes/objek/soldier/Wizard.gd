class_name Wizard
extends CharacterBody2D

## Karakter: Fire Wizard (Penyihir Api Khusus Tower Antivirus)
## Mekanisme pertempuran sama persis seperti Prajurit Penjaga Jaringan (Cyber Guard):
## - Menjaga titik pos jalur (patrol & guard area)
## - Menghadang & WAJIB menyerang musuh yang melintas (sihir fireball jarak menengah)
## - Ketika diam: memainkan animasi IDLE
## - Ketika musuh terdeteksi: mengejar & menyerang musuh secara proaktif
## - Ketika mati: jasad menghilang (fade out) dan TIDAK hidup kembali!

enum State {
	IDLE,             # 0
	WALK_TO_ENEMY,    # 1
	ATTACKING,        # 2
	RETURN_TO_POST,   # 3
	DEAD              # 4
}

# --- EXPORT STATS ---
@export var wizard_name: String = "Fire Wizard"
@export var max_hp: int = 100
@export var attack_damage: int = 25
@export var attack_cooldown: float = 1.0 # Jeda antar tembakan sihir (detik)
@export var move_speed: float = 90.0
@export var guard_radius: float = 140.0 # Radius area patroli / deteksi musuh dekat pos jalur
@export var attack_range: float = 120.0 # Jarak tembak sihir fireball proaktif
@export var fireball_scene: PackedScene = preload("res://scenes/objek/soldier/ProyektilFireball.tscn")

# --- SIGNALS ---
signal wizard_died(unit: Wizard)
signal hp_changed(current: int, total: int)

# --- STATE VARIABLES ---
var current_hp: int = 100
var current_state: State = State.IDLE
var home_position: Vector2 = Vector2.ZERO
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

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var bar_hp: Node2D = get_node_or_null("BarHP")
@onready var bar_isi: ColorRect = get_node_or_null("BarHP/Isi")
@onready var label_nama: Label = get_node_or_null("LabelNama")
@onready var titik_sasaran: Marker2D = get_node_or_null("TitikSasaran")

var timer_attack: Timer

func _ready() -> void:
	add_to_group("prajurit")
	current_hp = max_hp
	if home_position == Vector2.ZERO or global_position.distance_to(home_position) <= 12.0:
		home_position = global_position
		sudah_di_jalur = true
		current_state = State.IDLE
	else:
		sudah_di_jalur = false
		current_state = State.RETURN_TO_POST
		
	timer_attack = Timer.new()
	timer_attack.name = "TimerAttack"
	timer_attack.one_shot = true
	timer_attack.timeout.connect(func(): can_attack = true)
	add_child(timer_attack)
	
	if label_nama:
		label_nama.text = wizard_name
		
	if sprite:
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		if not sprite.animation_finished.is_connected(_on_animation_finished):
			sprite.animation_finished.connect(_on_animation_finished)
		
	update_hp_bar()
	play_animation("idle")

func _on_animation_finished() -> void:
	if not sprite or current_state == State.DEAD:
		return
	if sprite.animation == "attack" and current_state == State.ATTACKING:
		play_animation("idle")
	elif sprite.animation == "hurt":
		if current_state == State.ATTACKING or current_state == State.IDLE:
			play_animation("idle")
		elif current_state == State.WALK_TO_ENEMY or current_state == State.RETURN_TO_POST:
			play_animation("walk")

func _physics_process(delta: float) -> void:
	if current_state == State.DEAD:
		return
		
	# 1. Bersihkan target jika musuh sudah mati atau keluar pohon scene
	if target_enemy:
		if not is_instance_valid(target_enemy) or is_enemy_dead(target_enemy):
			disengage_enemy()
			
	# 2. State Machine Logic (Sama persis seperti prajurit: wajib mengejar & menyerang musuh)
	match current_state:
		State.IDLE:
			# Jika belum berada di pos jalur, harus berjalan menuju pos jalur terlebih dahulu
			if not sudah_di_jalur:
				current_state = State.RETURN_TO_POST
				return
				
			# Cari musuh dalam area penjagaan di jalur
			var enemy = scan_enemy_in_guard_area()
			if enemy:
				engage_enemy(enemy)
			else:
				# Jika jauh dari home position pos jaga, kembali ke pos jaga
				if global_position.distance_to(home_position) > 10.0:
					current_state = State.RETURN_TO_POST
				else:
					play_animation("idle")
					
		State.WALK_TO_ENEMY:
			if not sudah_di_jalur or not is_instance_valid(target_enemy):
				current_state = State.RETURN_TO_POST
				return
				
			var dist = global_position.distance_to(target_enemy.global_position)
			if dist <= attack_range:
				# Mencapai jarak serang sihir -> Mulai serang
				current_state = State.ATTACKING
				# Hanya block jika musuh sudah menyentuh jarak melee dekat
				if dist <= 34.0:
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
				
			var dist = global_position.distance_to(target_enemy.global_position)
			# Hanya hadang jika kontak fisik melee
			if dist <= 34.0:
				block_enemy(target_enemy, true)
			else:
				block_enemy(target_enemy, false)
			
			if dist > attack_range + 25.0:
				# Musuh menjauh, kejar kembali
				current_state = State.WALK_TO_ENEMY
				return
				
			# Menghadap ke arah musuh
			update_facing(target_enemy.global_position.x - global_position.x)
			
			# Lakukan serangan sihir fireball jika cooldown siap
			if can_attack:
				perform_magic_attack()
			elif sprite and sprite.animation != "attack":
				play_animation("idle")
				
		State.RETURN_TO_POST:
			var dist_to_home = global_position.distance_to(home_position)
			if dist_to_home <= 8.0:
				global_position = home_position
				current_state = State.IDLE
				sudah_di_jalur = true
				play_animation("idle")
			else:
				if not sudah_di_jalur:
					move_towards(home_position, delta)
					play_animation("walk")
				else:
					# Prajurit sudah pernah di jalur, cek musuh yang melintas dekat pos jaga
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
		if dx > 0.1:
			sprite.flip_h = false
		elif dx < -0.1:
			sprite.flip_h = true

func play_animation(anim_name: String) -> void:
	if sprite and sprite.sprite_frames and sprite.sprite_frames.has_animation(anim_name):
		if sprite.animation != anim_name or not sprite.is_playing():
			sprite.play(anim_name)

func scan_enemy_in_guard_area() -> Node2D:
	if not sudah_di_jalur:
		return null
		
	var tree = get_tree() if is_inside_tree() else Engine.get_main_loop() as SceneTree
	if not tree:
		return null
		
	var enemies = tree.get_nodes_in_group("musuh")
	var closest_enemy: Node2D = null
	var min_dist: float = guard_radius
	
	for e in enemies:
		var node = e as Node2D
		if not node or not is_instance_valid(node) or is_enemy_dead(node):
			continue
			
		# Jangan mendeteksi musuh di jalur seberang yang terhalang pohon / beda jalur vertikal (khusus Level 1)
		if GameState and GameState.level_saat_ini == 1 and abs(node.global_position.y - home_position.y) > 75.0:
			continue
			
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
	if "is_blocked" in enemy:
		enemy.is_blocked = is_blocked
	if "blocking_soldier" in enemy:
		enemy.blocking_soldier = self if is_blocked else null

func perform_magic_attack() -> void:
	if not target_enemy or not is_instance_valid(target_enemy) or not sudah_di_jalur:
		return
		
	can_attack = false
	timer_attack.start(attack_cooldown)
	play_animation("attack")
	
	update_facing(target_enemy.global_position.x - global_position.x)
	
	# Luncurkan proyektil fireball murni saat frame 5 (tangan mendorong ke depan ~0.35 detik)
	if is_inside_tree() and get_tree():
		get_tree().create_timer(0.35).timeout.connect(func():
			if is_instance_valid(self) and is_instance_valid(target_enemy) and current_state != State.DEAD:
				if fireball_scene:
					var fb = fireball_scene.instantiate() as Node2D
					var facing = -1.0 if (sprite and sprite.flip_h) else 1.0
					fb.global_position = global_position + Vector2(facing * 20.0, -22.0)
					if get_tree() and get_tree().current_scene:
						get_tree().current_scene.add_child(fb)
					elif get_parent():
						get_parent().add_child(fb)
					else:
						add_child(fb)
						
					if fb.has_method("setup"):
						fb.setup(target_enemy, hitung_damage_ke_musuh(target_enemy))
						
					var am = get_tree().root.get_node_or_null("AudioManager") if is_inside_tree() else null
					if am and am.has_method("putar_sfx_fire_wizard"):
						am.putar_sfx_fire_wizard()
		)

## Menghitung damage Fire Wizard ke musuh berdasarkan tipe serangan.
## Fire Wizard (sihir pembersih kode dari Tower Antivirus) KUAT melawan serangan
## kode berbahaya (MALWARE/RANSOMWARE) namun LEMAH melawan serangan sosial
## (PHISHING/DDoS).
func hitung_damage_ke_musuh(enemy: Node2D) -> int:
	var tipe := ""
	if enemy and "attack_type" in enemy:
		tipe = str(enemy.attack_type)
	elif enemy and "enemy_type" in enemy:
		tipe = str(enemy.enemy_type)
	tipe = tipe.strip_edges().to_upper()

	var mult := 1.0
	if tipe == "MALWARE" or tipe == "RANSOMWARE":
		mult = 2.0
	elif tipe == "PHISHING" or tipe == "DDOS":
		mult = 0.5
	return maxi(1, int(round(attack_damage * mult)))

func take_damage(amount: int) -> void:
	if current_state == State.DEAD:
		return
	current_hp = maxi(0, current_hp - amount)
	update_hp_bar()
	hp_changed.emit(current_hp, max_hp)
	
	if current_hp <= 0:
		die()
	else:
		# Efek kedip merah saat terkena serangan musuh
		if sprite:
			var tw = create_tween()
			tw.tween_property(sprite, "modulate", Color(2.5, 0.4, 0.4, 1.0), 0.08)
			tw.tween_property(sprite, "modulate", Color.WHITE, 0.08)
		if sprite and sprite.animation != "attack":
			play_animation("hurt")

func terima_damage(amount: int) -> void:
	take_damage(amount)

func die() -> void:
	if current_state == State.DEAD:
		return
	current_state = State.DEAD
	if target_enemy:
		disengage_enemy()
	
	if collision_shape:
		collision_shape.set_deferred("disabled", true)
	if bar_hp:
		bar_hp.visible = false
	if label_nama:
		label_nama.visible = false
		
	play_animation("dead")
	wizard_died.emit(self)
	
	# Hilangkan jasad sepenuhnya dan JANGAN HIDUP KEMBALI
	_hilangkan_jasad()

func _hilangkan_jasad() -> void:
	# Beri jeda 0.75 detik agar animasi dead selesai, lalu fade out jasad dan queue_free
	var tw = create_tween()
	tw.tween_interval(0.75)
	tw.tween_property(self, "modulate:a", 0.0, 0.6)
	tw.tween_callback(func():
		if is_instance_valid(self):
			queue_free()
	)

func disengage_enemy() -> void:
	if is_instance_valid(target_enemy):
		block_enemy(target_enemy, false)
	target_enemy = null
	if current_state != State.DEAD and current_state != State.RETURN_TO_POST:
		current_state = State.RETURN_TO_POST

func is_enemy_dead(enemy: Node2D) -> bool:
	if not is_instance_valid(enemy):
		return true
	if "mati" in enemy and enemy.mati:
		return true
	if "is_dead" in enemy and enemy.is_dead:
		return true
	if "sudah_mati" in enemy and enemy.sudah_mati:
		return true
	if enemy.has_meta("is_dead") and enemy.get_meta("is_dead") == true:
		return true
	if enemy.has_meta("sudah_mati") and enemy.get_meta("sudah_mati") == true:
		return true
	if "status" in enemy and str(enemy.status) == "3":
		return true
	if "current_health" in enemy and enemy.current_health <= 0:
		return true
	if "hp" in enemy and enemy.hp <= 0:
		return true
	return false

func update_hp_bar() -> void:
	if not bar_isi:
		return
	var ratio = clampf(float(current_hp) / float(max_hp), 0.0, 1.0)
	bar_isi.size.x = 28.0 * ratio
	if ratio > 0.5:
		bar_isi.color = Color(1.0, 0.6, 0.1, 0.9) # Oranye api
	elif ratio > 0.25:
		bar_isi.color = Color(1.0, 0.35, 0.1, 0.9)
	else:
		bar_isi.color = Color(0.9, 0.15, 0.15, 0.9)
