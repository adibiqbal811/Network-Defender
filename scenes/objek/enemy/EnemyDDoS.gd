class_name EnemyDDoS
extends EnemyBase

## Musuh Kategori Serangan: DDOS (Level 1)
## Karakteristik: Attack Type = DDOS, HP = 100 (base), Speed = 25.0
## Menyerang prajurit & menebas tower dengan damage bertahap per level wave (10/20/30/40 DMG).

func _init() -> void:
	attack_type = "DDOS"
	enemy_type = "DDOS"
	max_hp = 100
	speed = 25.0
	melee_damage = 10
	melee_attack_interval = 1.25
	attack_tower_range = 105.0
	attack_defender_range = 48.0
	reward_packet = 3

func _ready() -> void:
	if attack_type.is_empty():
		attack_type = "DDOS"
		enemy_type = "DDOS"
	super._ready()
