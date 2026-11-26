class_name EnemyBoss
extends EnemyBase

## Final Boss Musuh: MAMA PISHING ANTI
## Ancaman siber pamungkas di Gelombang ke-5.
## Memiliki 3 LAPIS NYAWA (3 Layers HP, Total 9000 HP, @3000 HP per lapis),
## Serangan kapak siber berdamage masif (160 - 230 DMG),
## dan Transisi Enrage antar lapis nyawa.

signal boss_layer_broken(layer_tersisa: int)
signal boss_enraged(boss: EnemyBoss)

const TOTAL_LAYERS: int = 3
var current_layer: int = 3
var hp_per_layer: int = 3000

func _init() -> void:
	attack_type = "MAMA_PISHING_ANTI"
	enemy_type = "MAMA_PISHING_ANTI"
	max_hp = hp_per_layer
	hp = hp_per_layer
	speed = 26.0
	melee_damage = 160 # Serangan sangat mematikan
	melee_attack_interval = 0.95
	attack_tower_range = 120.0
	attack_defender_range = 75.0
	damage_to_server = 5
	reward_packet = 60
	display_height = 82.0

func _ready() -> void:
	add_to_group("boss")
	super._ready()
	_perbarui_label_boss()

func _perbarui_label_boss() -> void:
	if label_name:
		var status_lapis = ""
		match current_layer:
			3: status_lapis = "★ MAMA PISHING ANTI [ LAPIS 3/3 ] ★"
			2: status_lapis = "★★ MAMA PISHING ANTI ENRAGE [ LAPIS 2/3 ] ★★"
			1: status_lapis = "★★★ MAMA PISHING ANTI OVERCLOCK [ LAPIS 1/3 (KRITIS) ] ★★★"
		label_name.text = status_lapis
		
		if current_layer == 3:
			label_name.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
		elif current_layer == 2:
			label_name.add_theme_color_override("font_color", Color(1.0, 0.55, 0.2))
		else:
			label_name.add_theme_color_override("font_color", Color(1.0, 0.15, 0.25))

func take_damage(amount: int) -> void:
	if is_dead:
		return
		
	hp -= amount
	hp_updated.emit(hp, max_hp)
	update_hp_bar()
	
	if hp <= 0:
		if current_layer > 1:
			_transisi_lapis_berikutnya()
		else:
			die()

func _transisi_lapis_berikutnya() -> void:
	current_layer -= 1
	hp = hp_per_layer
	boss_layer_broken.emit(current_layer)
	_perbarui_label_boss()
	update_hp_bar()
	
	if current_layer == 2:
		# Fase 2: Peningkatan Kecepatan & Damage
		speed = 34.0
		melee_damage = 190
		tampilkan_teks_melayang("⚡ MAMA PISHING ANTI ENRAGE: LAPIS 2/3! (+DMG)", Color(1.0, 0.6, 0.2), -90.0)
				
		if sprite:
			var tw = create_tween()
			tw.tween_property(sprite, "modulate", Color(1.5, 1.2, 0.8), 0.15)
			tw.tween_property(sprite, "modulate", Color(1.2, 0.95, 0.9), 0.2)
			
	elif current_layer == 1:
		# Fase 3: Overclock Terakhir (Amuk Maksimal)
		speed = 42.0
		melee_damage = 230
		melee_attack_interval = 0.85
		boss_enraged.emit(self)
		
		tampilkan_teks_melayang("🔥 MAMA PISHING ANTI OVERCLOCK: LAPIS 1/3 (MURKA)! (+SPD +MAX DMG)", Color(1.0, 0.15, 0.2), -95.0)
				
		if sprite:
			var tw = create_tween()
			tw.set_loops(2)
			tw.tween_property(sprite, "modulate", Color(2.4, 0.6, 0.6), 0.15)
			tw.tween_property(sprite, "modulate", Color(1.4, 0.7, 0.7), 0.2)

func update_hp_bar() -> void:
	if not hp_bar_fill:
		return
	var rasio = clamp(float(hp) / float(max_hp), 0.0, 1.0)
	hp_bar_fill.size.x = 54.0 * rasio
	
	if current_layer == 3:
		hp_bar_fill.color = Color(0.95, 0.85, 0.2, 0.95) # Kuning Emas
	elif current_layer == 2:
		hp_bar_fill.color = Color(1.0, 0.5, 0.1, 0.95) # Oranye Membara
	else:
		hp_bar_fill.color = Color(1.0, 0.15, 0.25, 1.0) # Merah Crimson Kritis

func die() -> void:
	if is_dead:
		return
	tampilkan_teks_melayang("🏆 MAMA PISHING ANTI HANCUR TOTAL!", Color(0.3, 1.0, 0.5), -90.0)
	super.die()
