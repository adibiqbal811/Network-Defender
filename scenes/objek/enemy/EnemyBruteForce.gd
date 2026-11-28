class_name EnemyBruteForce
extends EnemyBase

## Musuh Level 3: BRUTE FORCE (Karasu Tengu).
## Lambat dan berdaging tebal, damage melee-nya tinggi.
## Muncul hanya di Level 3, mulai Wave 3.
## Tower yang efektif melawannya menyusul; saat ini damage tower netral (1x).

func _init() -> void:
	attack_type = "BRUTE_FORCE"
	enemy_type = "BRUTE_FORCE"
	max_hp = 280
	speed = 30.0
	melee_damage = 24
	melee_attack_interval = 1.35
	attack_tower_range = 112.0
	attack_defender_range = 54.0
	reward_packet = 5

func perbarui_damage_wave() -> void:
	match wave_level:
		1, 2:
			melee_damage = 22
		3:
			melee_damage = 30
		4:
			melee_damage = 36
		5:
			melee_damage = 42
		6:
			melee_damage = 48
		7:
			melee_damage = 54
		_:
			melee_damage = 60

func _ready() -> void:
	if attack_type.is_empty():
		attack_type = "BRUTE_FORCE"
		enemy_type = "BRUTE_FORCE"
	super._ready()
	if label_name:
		label_name.text = "BRUTE FORCE"

func putar_suara_serang() -> void:
	var am = get_tree().root.get_node_or_null("AudioManager") if is_inside_tree() else null
	if am and am.has_method("putar_sfx_enemy_brute_force"):
		am.putar_sfx_enemy_brute_force()
