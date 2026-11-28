class_name EnemyRansomware
extends EnemyBase

## Musuh Kategori Serangan: RANSOMWARE (Level 2, mulai Wave 3)
## Karakteristik: Attack Type = RANSOMWARE, HP = 220 (base), Speed = 36.0
## Menggunakan aset Minotaur_2 (Attack/Dead/Hurt/Idle/Walk).
## Musuh bertubuh tebal dan lambat, namun damage serangannya besar.
## Hanya efektif dilawan dengan Tower Antivirus (Firewall & Cyber Guard lemah terhadapnya).

func _init() -> void:
	attack_type = "RANSOMWARE"
	enemy_type = "RANSOMWARE"
	max_hp = 220
	speed = 36.0
	melee_damage = 20
	melee_attack_interval = 1.3
	attack_tower_range = 110.0
	attack_defender_range = 52.0
	reward_packet = 4

func _ready() -> void:
	if attack_type.is_empty():
		attack_type = "RANSOMWARE"
		enemy_type = "RANSOMWARE"
	super._ready()
