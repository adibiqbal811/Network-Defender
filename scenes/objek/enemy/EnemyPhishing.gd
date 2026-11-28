class_name EnemyPhishing
extends EnemyBase

## Musuh Kategori Serangan: PHISHING (Level 1)
## Karakteristik: Attack Type = PHISHING, HP = 100 (base), Speed = 38.0
## Menyerang prajurit & menebas tower secara jarak dekat (melee) dengan damage bertahap per level wave (10/15/20/25/30 DMG).

func _init() -> void:
	attack_type = "PHISHING"
	enemy_type = "PHISHING"
	max_hp = 100
	speed = 38.0
	melee_damage = 10
	melee_attack_interval = 1.1
	attack_tower_range = 105.0
	attack_defender_range = 48.0
	reward_packet = 3

func _ready() -> void:
	if attack_type.is_empty():
		attack_type = "PHISHING"
		enemy_type = "PHISHING"
	super._ready()
