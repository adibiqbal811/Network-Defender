class_name TowerBase
extends Node2D

## Base class untuk seluruh tipe Tower pertahanan jaringan (Network Defender).
## Menggunakan aset resmi tower-baru:
## - Memisahkan Tower Base dan Alat Pelontar (Slingshot/Crossbar Mechanism).
## - Mendukung 3 Level Upgrade visual & stats presisi.
## - Animasi melayang halus (Smooth Hover Idle) dan lontaran tembakan dinamis (Recoil & Snap Release).
## - Tampilan Crisp HD 2D (Linear Filtering with Mipmaps).

# --- EXPORT VARIABLES ---
@export var tower_type: String = "FIREWALL" # "FIREWALL" atau "IDS"
@export var tower_name: String = "Firewall"
@export var cost: int = 5 # Biaya pembangunan awal
@export var level: int = 1
const MAX_LEVEL: int = 3

@export var max_hp: int = 500 # Level 1 = 500 (Daya tahan mantap menahan gelombang musuh), Level 2 = 850, Level 3 = 1350
@export var color_theme: Color = Color.WHITE
@export var attack_range: float = 220.0
@export var base_damage: int = 20
@export var fire_rate: float = 0.85 # Jeda antar tembakan (detik)
@export var projectile_scene: PackedScene = preload("res://scenes/objek/Proyektil.tscn")
@export var scene_teks_melayang: PackedScene = preload("res://scenes/ui/TeksMelayang.tscn")

# --- SIGNALS ---
signal target_attacked(target: Node2D, damage_dealt: int)
signal level_upgraded(new_level: int)
signal tower_destroyed(tower: TowerBase)

# --- RUNTIME VARIABLES ---
var current_hp: int = 500
var is_destroyed: bool = false
var slot_induk: Node2D = null

# --- EFEK VISUAL BOOSTER DAMAGE (+30%) ---
const WARNA_EFEK_BOOSTER: Color = Color(1.0, 0.82, 0.32, 1.0) # Pendar emas saat booster aktif
var efek_booster: Sprite2D = null
var tween_booster: Tween = null
var booster_sedang_aktif: bool = false

# Node Referensi Visual
@onready var base_sprite: Sprite2D = get_node_or_null("BaseSprite")
@onready var tiang_sprite: Sprite2D = get_node_or_null("TiangSprite")
@onready var pelontar_node: Node2D = get_node_or_null("PelontarNode")
@onready var pelontar_sprite: Sprite2D = get_node_or_null("PelontarSprite")
@onready var pelontar_belakang: Sprite2D = get_node_or_null("PelontarNode/BelakangSprite")
@onready var pelontar_depan: Sprite2D = get_node_or_null("PelontarNode/DepanSprite")
@onready var peluru_siaga_sprite: CanvasItem = get_node_or_null("PelontarNode/PeluruSiaga") if get_node_or_null("PelontarNode/PeluruSiaga") else get_node_or_null("PeluruSiaga")
@onready var timer_shoot: Timer = get_node_or_null("TembakTimer")
@onready var range_shape: CollisionShape2D = get_node_or_null("AreaJangkauan/CollisionShape2D")

var node_pelontar_aktif: Node2D:
	get:
		if pelontar_node:
			return pelontar_node
		return pelontar_sprite

# Fallback backwards-compatibility
@onready var anim_sprite: AnimatedSprite2D = get_node_or_null("AnimatedSprite2D")
@onready var sprite: Sprite2D = get_node_or_null("Sprite2D")

var current_target: Node2D = null

# Koordinat & Tekstur Pelontar Sesuai Level
var current_idle_tex: Texture2D = null
var current_atk_tex: Texture2D = null
var idle_pelontar_y: float = -24.0
var recoil_pelontar_y: float = -14.0
var launch_pelontar_y: float = -42.0
var peluru_offset_y: float = -10.0

# Kontrol Animasi Pelontar
var is_animating_attack: bool = false
var tween_attack: Tween = null
var float_phase: float = 0.0
var skala_peluru_siaga: Vector2 = Vector2.ONE
# Skala dasar visual tower (dipakai untuk restore setelah animasi upgrade).
var skala_dasar_visual: Vector2 = Vector2.ONE

# UI Bar HP Tower
var bar_hp_node: Node2D = null
var bar_hp_isi: ColorRect = null

var GameState: Node:
	get:
		if is_inside_tree():
			return get_tree().root.get_node_or_null("GameState")
		var ml = Engine.get_main_loop() as SceneTree
		if ml and ml.root:
			return ml.root.get_node_or_null("GameState")
		return null

func _ready() -> void:
	z_index = 8
	add_to_group("tower")
	current_hp = max_hp
	float_phase = randf_range(0.0, TAU)
	
	if not timer_shoot:
		timer_shoot = Timer.new()
		timer_shoot.name = "TembakTimer"
		add_child(timer_shoot)
		
	timer_shoot.wait_time = fire_rate
	if not timer_shoot.timeout.is_connected(_on_timer_shoot_timeout):
		timer_shoot.timeout.connect(_on_timer_shoot_timeout)
	timer_shoot.start()
	
	_buat_bar_hp()
	terapkan_visual_level()
	if peluru_siaga_sprite:
		skala_peluru_siaga = peluru_siaga_sprite.scale
	perbarui_jangkauan_shape()
	_siapkan_efek_booster()

func _buat_bar_hp() -> void:
	bar_hp_node = Node2D.new()
	bar_hp_node.name = "BarHPTower"
	bar_hp_node.position = Vector2(0, -82)
	bar_hp_node.z_index = 3
	
	var latar = ColorRect.new()
	latar.name = "Latar"
	latar.position = Vector2(-22, -2)
	latar.size = Vector2(44, 5)
	latar.color = Color(0.12, 0.12, 0.12, 0.85)
	bar_hp_node.add_child(latar)
	
	bar_hp_isi = ColorRect.new()
	bar_hp_isi.name = "Isi"
	bar_hp_isi.position = Vector2(-22, -2)
	bar_hp_isi.size = Vector2(44, 5)
	bar_hp_isi.color = Color(0.2, 0.9, 0.4, 0.9)
	bar_hp_node.add_child(bar_hp_isi)
	
	bar_hp_node.visible = false # Tersembunyi saat HP masih penuh
	add_child(bar_hp_node)

func _perbarui_bar_hp() -> void:
	if not bar_hp_node or not bar_hp_isi:
		return
	if current_hp < max_hp:
		bar_hp_node.visible = true
	var rasio = clamp(float(current_hp) / float(max_hp), 0.0, 1.0)
	bar_hp_isi.size.x = 44.0 * rasio
	if rasio > 0.5:
		bar_hp_isi.color = Color(0.2, 0.9, 0.4, 0.9) # Hijau
	elif rasio > 0.25:
		bar_hp_isi.color = Color(0.95, 0.8, 0.2, 0.9) # Kuning
	else:
		bar_hp_isi.color = Color(0.95, 0.2, 0.2, 0.95) # Merah

## Virtual method: Di-override oleh TowerFirewall dan TowerIDS
func terapkan_visual_level() -> void:
	pass

func perbarui_jangkauan_shape() -> void:
	if range_shape and range_shape.shape is CircleShape2D:
		(range_shape.shape as CircleShape2D).radius = attack_range

## Menyiapkan lapisan pendar yang menyala saat booster damage global (+30%) aktif.
func _siapkan_efek_booster() -> void:
	_buat_efek_booster()
	if GameState and GameState.has_signal("booster_damage_berubah"):
		if not GameState.booster_damage_berubah.is_connected(_on_booster_damage_berubah):
			GameState.booster_damage_berubah.connect(_on_booster_damage_berubah)
	_on_booster_damage_berubah(
		GameState.booster_damage_aktif() if GameState and GameState.has_method("booster_damage_aktif") else false,
		0
	)

func _buat_efek_booster() -> void:
	if not base_sprite or not base_sprite.texture:
		return
	efek_booster = Sprite2D.new()
	efek_booster.name = "EfekBooster"
	efek_booster.z_index = 1
	efek_booster.texture_filter = base_sprite.texture_filter
	efek_booster.modulate = WARNA_EFEK_BOOSTER
	efek_booster.visible = false
	# Blend aditif agar tower tampak memancarkan cahaya emas, bukan sekadar berubah warna
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	efek_booster.material = mat
	_samakan_dengan_base()
	add_child(efek_booster)

## Menyamakan bentuk pendar dengan body tower aktif (ikut berubah saat upgrade level).
func _samakan_dengan_base() -> void:
	if not efek_booster or not base_sprite:
		return
	efek_booster.texture = base_sprite.texture
	efek_booster.position = base_sprite.position
	efek_booster.scale = base_sprite.scale

func _on_booster_damage_berubah(aktif: bool, _detik_sisa: int) -> void:
	if aktif == booster_sedang_aktif:
		return
	booster_sedang_aktif = aktif
	_terapkan_efek_booster(aktif)

func _terapkan_efek_booster(aktif: bool) -> void:
	if tween_booster and tween_booster.is_valid():
		tween_booster.kill()
	if not efek_booster or not is_instance_valid(efek_booster):
		return

	if aktif:
		_samakan_dengan_base()
		efek_booster.visible = true
		efek_booster.modulate = WARNA_EFEK_BOOSTER
		efek_booster.modulate.a = 0.0
		tween_booster = create_tween().set_loops()
		tween_booster.tween_property(efek_booster, "modulate:a", 0.85, 0.5).set_trans(Tween.TRANS_SINE)
		tween_booster.tween_property(efek_booster, "modulate:a", 0.35, 0.5).set_trans(Tween.TRANS_SINE)
	else:
		var tw := create_tween()
		tw.tween_property(efek_booster, "modulate:a", 0.0, 0.35)
		tw.tween_callback(func() -> void:
			if is_instance_valid(efek_booster):
				efek_booster.visible = false
		)

func _process(_delta: float) -> void:
	if is_destroyed:
		return
		
	if current_target:
		if not is_instance_valid(current_target) or not is_target_in_range(current_target):
			current_target = null
			
	# Animasi melayang halus (Smooth HD Hover Idle) pada alat pelontar saat tidak menembak
	if node_pelontar_aktif and not is_animating_attack:
		var float_offset = sin(Time.get_ticks_msec() * 0.0035 + float_phase) * 1.5
		node_pelontar_aktif.position.y = idle_pelontar_y + float_offset
		# Jika peluru siaga berada di luar node pelontar (fallback)
		if peluru_siaga_sprite and peluru_siaga_sprite.get_parent() != node_pelontar_aktif and peluru_siaga_sprite.visible:
			peluru_siaga_sprite.position = node_pelontar_aktif.position + Vector2(0, peluru_offset_y)

func is_target_in_range(target: Node2D) -> bool:
	if not is_instance_valid(target):
		return false
	if ("is_dead" in target and target.is_dead) or ("sudah_mati" in target and target.sudah_mati):
		return false
	return global_position.distance_to(target.global_position) <= attack_range

func _on_timer_shoot_timeout() -> void:
	if is_destroyed:
		return
	var target = find_furthest_target()
	if target:
		current_target = target
		attack(target)

func find_furthest_target() -> Node2D:
	var enemies = get_tree().get_nodes_in_group("musuh")
	var best_target: Node2D = null
	var max_progress: float = -1.0
	
	for node in enemies:
		var enemy = node as PathFollow2D
		if not enemy or not is_target_in_range(enemy):
			continue
			
		if enemy.progress > max_progress:
			max_progress = enemy.progress
			best_target = enemy
			
	return best_target

func get_damage_multiplier(enemy_attack_type: String) -> float:
	var clean_type = enemy_attack_type.strip_edges().to_upper()
	if tower_type.to_upper().begins_with("FIREWALL") or tower_type.to_upper() == "FW":
		# Firewall: kuat vs Phishing & DDoS, lemah vs Malware & Ransomware
		if clean_type == "PHISHING" or clean_type == "DDOS":
			return 2.0
		elif clean_type == "MALWARE" or clean_type == "RANSOMWARE":
			return 0.5
		return 1.0
	elif tower_type.to_upper() == "IDS_IPS" or tower_type.to_upper() == "IDS/IPS":
		# Tower IDS / IPS: kuat vs Brute Force & SQL Injection, netral vs lainnya
		if clean_type == "BRUTE_FORCE" or clean_type == "SQL_INJECTION":
			return 2.0
		elif clean_type == "MALWARE" or clean_type == "RANSOMWARE":
			return 1.0
		return 0.75
	elif tower_type.to_upper().begins_with("IDS") or tower_type.to_upper().begins_with("IPS") or tower_type.to_upper().begins_with("ANTIVIRUS"):
		# Antivirus: kuat vs Malware & Ransomware, lemah vs Phishing & DDoS
		if clean_type == "MALWARE" or clean_type == "RANSOMWARE":
			return 2.0
		elif clean_type == "PHISHING" or clean_type == "DDOS":
			return 0.5
		return 1.0
	return 1.0

func calculate_damage(target: Node2D) -> int:
	var type_str = "PHISHING"
	if "attack_type" in target:
		type_str = str(target.attack_type)
	elif "enemy_type" in target:
		type_str = str(target.enemy_type)
	elif "nama_serangan" in target:
		type_str = str(target.nama_serangan)
		
	var multiplier = get_damage_multiplier(type_str)
	var final_damage = int(round(float(base_damage) * multiplier))
	if GameState and GameState.has_method("booster_damage_aktif") and GameState.booster_damage_aktif():
		final_damage = int(round(float(final_damage) * GameState.MULTIPLIER_BOOSTER_TOWER))
	return maxi(1, final_damage)

## Serangan Menembak: Menggerakkan alat pelontar secara dinamis & meluncurkan proyektil
func attack(target: Node2D) -> void:
	if not is_instance_valid(target) or is_destroyed:
		return
		
	play_attack_animation(target)

func play_attack_animation(target: Node2D) -> void:
	if node_pelontar_aktif:
		is_animating_attack = true
		if tween_attack and tween_attack.is_valid():
			tween_attack.kill()
			
		tween_attack = create_tween()
		
		# 1. Fase Recoil / Tarik Ancang-Ancang Halus
		if current_atk_tex and pelontar_sprite:
			pelontar_sprite.texture = current_atk_tex
		tween_attack.tween_property(node_pelontar_aktif, "position:y", recoil_pelontar_y, 0.11).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tween_attack.parallel().tween_property(node_pelontar_aktif, "scale", Vector2(0.55, 0.48), 0.11)
		if peluru_siaga_sprite and peluru_siaga_sprite.get_parent() != node_pelontar_aktif and peluru_siaga_sprite.visible:
			tween_attack.parallel().tween_property(peluru_siaga_sprite, "position:y", recoil_pelontar_y + peluru_offset_y, 0.11)
		
		# 2. Fase Lontaran Melesat Cepat dari Bawah ke Atas
		tween_attack.chain().tween_property(node_pelontar_aktif, "position:y", launch_pelontar_y, 0.08).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tween_attack.parallel().tween_property(node_pelontar_aktif, "scale", Vector2(0.49, 0.55), 0.08)
		if peluru_siaga_sprite and peluru_siaga_sprite.get_parent() != node_pelontar_aktif and peluru_siaga_sprite.visible:
			tween_attack.parallel().tween_property(peluru_siaga_sprite, "position:y", launch_pelontar_y + peluru_offset_y, 0.08)
		
		# Luncurkan serangan & lepaskan peluru tepat saat pelontar berada di puncak lontaran!
		tween_attack.chain().tween_callback(func():
			if peluru_siaga_sprite:
				peluru_siaga_sprite.visible = false
			if is_instance_valid(target) and not is_destroyed:
				fire_attack(target)
		)
		
		# 3. Fase Meluncur Turun Kembali ke Bawah (Posisi Idle) dengan Damped Bouncing Halus
		tween_attack.tween_property(node_pelontar_aktif, "position:y", idle_pelontar_y, 0.26).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tween_attack.parallel().tween_property(node_pelontar_aktif, "scale", Vector2(0.52, 0.52), 0.26).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		
		# 4. Reload Peluru Baru di Mangkuk Pelontar
		tween_attack.chain().tween_callback(func():
			if pelontar_sprite and current_idle_tex:
				pelontar_sprite.texture = current_idle_tex
			if peluru_siaga_sprite:
				if peluru_siaga_sprite.get_parent() != node_pelontar_aktif:
					peluru_siaga_sprite.position = Vector2(0, idle_pelontar_y + peluru_offset_y)
				peluru_siaga_sprite.scale = Vector2.ZERO
				peluru_siaga_sprite.visible = true
				var reload_tw = create_tween()
				reload_tw.tween_property(peluru_siaga_sprite, "scale", skala_peluru_siaga, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			is_animating_attack = false
		)
	elif anim_sprite and anim_sprite.sprite_frames:
		# Fallback AnimatedSprite2D jika masih ada
		var anim_lvl = "attack_%d" % level
		if anim_sprite.sprite_frames.has_animation(anim_lvl):
			anim_sprite.play(anim_lvl)
		elif anim_sprite.sprite_frames.has_animation("attack"):
			anim_sprite.play("attack")
		fire_attack(target)
	else:
		fire_attack(target)

func fire_attack(target: Node2D) -> void:
	var final_dmg = calculate_damage(target)
	
	if projectile_scene:
		var projectile = projectile_scene.instantiate() as Node2D
		if projectile:
			# Titik tembak proyektil tepat dari atas pelontar
			var shoot_pos = global_position + Vector2(0, launch_pelontar_y - 12.0)
			projectile.global_position = shoot_pos
			projectile.target = target
			projectile.damage = final_dmg
			if tower_type.to_upper().begins_with("IDS_IPS") or tower_type.to_upper().begins_with("IDS/IPS") or tower_type.to_upper() == "IDS_IPS":
				projectile.modulate = Color.WHITE
			else:
				projectile.modulate = color_theme
			
			var tree = get_tree() if is_inside_tree() else Engine.get_main_loop() as SceneTree
			if tree and tree.current_scene:
				tree.current_scene.add_child(projectile)
			elif get_parent():
				get_parent().add_child(projectile)
			else:
				add_child(projectile)
	else:
		if target.has_method("take_damage"):
			target.take_damage(final_dmg)
			
	var am = get_tree().root.get_node_or_null("AudioManager") if is_inside_tree() else null
	if am:
		if (tower_type == "FIREWALL" or tower_type == "IDS_IPS") and am.has_method("putar_sfx_tower_firewall"):
			am.putar_sfx_tower_firewall()
		elif (tower_type == "ANTIVIRUS" or tower_type == "IDS") and am.has_method("putar_sfx_tower_antivirus"):
			am.putar_sfx_tower_antivirus()
			
	target_attacked.emit(target, final_dmg)

## Menerima damage dari musuh (vilian)
func take_damage(amount: int) -> void:
	if is_destroyed:
		return
		
	current_hp = maxi(0, current_hp - amount)
	_perbarui_bar_hp()
	
	# Efek pop teks damage merah melayang
	if scene_teks_melayang:
		var teks = scene_teks_melayang.instantiate() as Node2D
		teks.global_position = global_position + Vector2(randf_range(-15.0, 15.0), -85.0)
		var target_parent = get_tree().current_scene if (get_tree() and get_tree().current_scene) else get_parent()
		if target_parent:
			target_parent.add_child(teks)
		if teks.has_method("set_teks"):
			teks.set_teks("-%d" % amount, Color(1.0, 0.28, 0.28))
			
	# Efek flash merah singkat tanda terkena serangan
	for sp in [base_sprite, pelontar_sprite, anim_sprite, sprite]:
		if sp and is_instance_valid(sp):
			var tw = create_tween()
			tw.tween_property(sp, "modulate", Color(2.2, 0.45, 0.45), 0.08)
			tw.tween_property(sp, "modulate", Color.WHITE, 0.12)
		
	if current_hp <= 0:
		hancur()

## Menghancurkan tower saat HP habis dan mengosongkan slot
func hancur() -> void:
	if is_destroyed:
		return
	is_destroyed = true
	remove_from_group("tower")
	tower_destroyed.emit(self)
	
	tampilkan_teks_melayang("💥 TOWER ROBOH!", Color(1.0, 0.2, 0.2))
	
	# Bebaskan slot tower agar pemain dapat membangun tower baru lagi
	if slot_induk and is_instance_valid(slot_induk):
		slot_induk.terisi = false
		slot_induk.punya_tower = false
		if "tower_terpasang" in slot_induk:
			slot_induk.tower_terpasang = null
			
	# Animasi hancur: mengecil & memudar
	var tw = create_tween()
	tw.set_parallel(true)
	tw.tween_property(self, "modulate:a", 0.0, 0.3)
	tw.tween_property(self, "scale", Vector2(0.2, 0.2), 0.3).set_trans(Tween.TRANS_BACK)
	tw.chain().tween_callback(queue_free)

# --- SISTEM BATAS PRAJURIT / WIZARD (MAKSIMAL 7 UNIT PER TOWER) ---
const MAKS_PRAJURIT_PER_TOWER: int = 7
var daftar_prajurit_aktif: Array[Node2D] = []

func get_jumlah_prajurit_hidup() -> int:
	var list_valid: Array[Node2D] = []
	for p in daftar_prajurit_aktif:
		if is_instance_valid(p):
			var mati = false
			if "sudah_mati" in p:
				mati = bool(p.sudah_mati)
			elif "current_state" in p:
				mati = (p.current_state == 4) # State.DEAD
			elif "current_hp" in p:
				mati = (p.current_hp <= 0)
			if not mati:
				list_valid.append(p)
	daftar_prajurit_aktif = list_valid
	return daftar_prajurit_aktif.size()

func can_spawn_prajurit() -> bool:
	if tower_type.to_upper().begins_with("IDS_IPS") or tower_type.to_upper().begins_with("IDS/IPS") or tower_type.to_upper() == "IDS_IPS":
		return false
	return get_jumlah_prajurit_hidup() < MAKS_PRAJURIT_PER_TOWER

func daftarkan_prajurit(p: Node2D) -> void:
	if not p: return
	if not daftar_prajurit_aktif.has(p):
		daftar_prajurit_aktif.append(p)

# --- SISTEM 3 LEVEL UPGRADE ---
func can_upgrade() -> bool:
	return level < MAX_LEVEL and not is_destroyed

func get_upgrade_cost() -> int:
	if level == 1:
		return 20 # Upgrade ke Level 2: 20 Data Packet
	elif level == 2:
		return 40 # Upgrade ke Level 3: 40 Data Packet
	return 0

func upgrade() -> bool:
	if not can_upgrade():
		return false
		
	var biaya = get_upgrade_cost()
	if GameState and not GameState.pakai_packet(biaya):
		tampilkan_teks_melayang("Data packet kurang (butuh %d)" % biaya)
		return false
		
	level += 1
	if level == 2:
		max_hp = 850
	elif level == 3:
		max_hp = 1350
	current_hp = max_hp
	_perbarui_bar_hp()
	
	terapkan_upgrade_stats()
	perbarui_jangkauan_shape()
	
	if timer_shoot:
		timer_shoot.wait_time = fire_rate
		
	# Efek pop scale feedback upgrade
	var tw = create_tween()
	tw.tween_property(self, "scale", skala_dasar_visual * 1.15, 0.08).set_trans(Tween.TRANS_BACK)
	tw.tween_property(self, "scale", skala_dasar_visual, 0.12)
	
	if level >= MAX_LEVEL:
		tampilkan_teks_melayang("★ FINAL LEVEL %d! (HP %d)" % [level, max_hp], Color(1.0, 0.85, 0.2))
	else:
		tampilkan_teks_melayang("▲ UPGRADE LEVEL %d! (HP %d)" % [level, max_hp], Color(0.3, 1.0, 0.6))
	level_upgraded.emit(level)
	return true

func terapkan_upgrade_stats() -> void:
	pass

func tampilkan_teks_melayang(pesan: String, warna: Color = Color.WHITE) -> void:
	if scene_teks_melayang:
		var teks = scene_teks_melayang.instantiate() as Node2D
		teks.global_position = global_position + Vector2(0, -85)
		var target_parent = get_tree().current_scene if (get_tree() and get_tree().current_scene) else get_parent()
		if target_parent:
			target_parent.add_child(teks)
		if teks.has_method("set_teks"):
			teks.set_teks(pesan, warna)
