class_name EnemySqlInjection
extends EnemyBase

## Musuh Level 3: SQL INJECTION (Kitsune).
## Lebih lincah dari Brute Force. Serangannya memunculkan efek Fire.
## Muncul hanya di Level 3, mulai Wave 3.
## Tower yang efektif melawannya menyusul; saat ini damage tower netral (1x).

func _init() -> void:
	attack_type = "SQL_INJECTION"
	enemy_type = "SQL_INJECTION"
	max_hp = 200
	speed = 50.0
	melee_damage = 16
	melee_attack_interval = 0.95
	attack_tower_range = 118.0
	attack_defender_range = 62.0
	reward_packet = 4

func perbarui_damage_wave() -> void:
	match wave_level:
		1, 2:
			melee_damage = 14
		3:
			melee_damage = 18
		4:
			melee_damage = 22
		5:
			melee_damage = 26
		6:
			melee_damage = 30
		7:
			melee_damage = 34
		_:
			melee_damage = 38

@onready var efek_api: AnimatedSprite2D = get_node_or_null("AnimatedSprite2D/EfekApi")

func _ready() -> void:
	if attack_type.is_empty():
		attack_type = "SQL_INJECTION"
		enemy_type = "SQL_INJECTION"
	super._ready()
	if label_name:
		label_name.text = "SQL INJECTION"
	if efek_api:
		efek_api.visible = false
		if not efek_api.animation_finished.is_connected(_on_api_selesai):
			efek_api.animation_finished.connect(_on_api_selesai)

func attack_soldier(soldier: Node2D) -> void:
	super.attack_soldier(soldier)
	_tampilkan_api()

func attack_target_tower(tower: Node2D) -> void:
	super.attack_target_tower(tower)
	_tampilkan_api()

func putar_suara_serang() -> void:
	var am = get_tree().root.get_node_or_null("AudioManager") if is_inside_tree() else null
	if am and am.has_method("putar_sfx_enemy_sql_injection"):
		am.putar_sfx_enemy_sql_injection()

func _tampilkan_api() -> void:
	if is_dead or efek_api == null or efek_api.sprite_frames == null:
		return
	var menghadap_kiri := sprite.flip_h if sprite else false
	efek_api.flip_h = menghadap_kiri
	efek_api.position = Vector2(-42.0 if menghadap_kiri else 42.0, -6.0)
	efek_api.visible = true
	if efek_api.sprite_frames.has_animation("fire"):
		efek_api.play("fire")

func _on_api_selesai() -> void:
	if efek_api:
		efek_api.visible = false

func die() -> void:
	if efek_api:
		efek_api.visible = false
	super.die()
