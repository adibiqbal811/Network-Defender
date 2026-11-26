class_name TowerArtillery
extends TowerBase

## Tower Keempat: Cyber Artillery / Bomb Tower
## Menggunakan aset baru dari assets/tower-baru/ (24.png, 25.png, 26.png).
## Biaya: 5 Data Packet.
## Serangan area ledakan (AoE) berdaya hancur tinggi.

func _init() -> void:
	tower_type = "ARTILLERY"
	tower_name = "Cyber Artillery"
	cost = 5
	color_theme = Color("#FF9933") # Oranye ledakan
	attack_range = 240.0
	base_damage = 35
	fire_rate = 1.3
