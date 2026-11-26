class_name ProyektilFireball
extends Node2D

@export var speed: float = 460.0
@export var damage: int = 24
@export var scene_hit_effect: PackedScene = preload("res://scenes/objek/tower/ids_ips/EfekHitIDS.tscn")

var target: Node2D = null
var target_terakhir_pos: Vector2 = Vector2.ZERO
var arah: Vector2 = Vector2.RIGHT
var sudah_meledak: bool = false
var waktu_hidup: float = 0.0

@onready var aura_glow: Sprite2D = get_node_or_null("AuraGlow")
@onready var flame_sprite: Sprite2D = get_node_or_null("FlameSprite")

func _ready() -> void:
	z_index = 16
	if aura_glow:
		aura_glow.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	if flame_sprite:
		flame_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		
	if is_instance_valid(target):
		target_terakhir_pos = _ambil_posisi_target()
		var diff = target_terakhir_pos - global_position
		if diff.length_squared() > 0.001:
			arah = diff.normalized()
			rotation = arah.angle()
			
	# Self cleanup jika tidak mengenai sasaran dalam 3.0 detik
	if is_inside_tree() and get_tree():
		get_tree().create_timer(3.0).timeout.connect(func():
			if is_instance_valid(self) and not sudah_meledak:
				queue_free()
		)

func setup(p_target: Node2D, p_damage: int) -> void:
	target = p_target
	damage = p_damage
	if is_instance_valid(target):
		target_terakhir_pos = _ambil_posisi_target()
		var diff = target_terakhir_pos - global_position
		if diff.length_squared() > 0.001:
			arah = diff.normalized()
			rotation = arah.angle()

func _ambil_posisi_target() -> Vector2:
	if not is_instance_valid(target):
		return target_terakhir_pos
	if target.has_method("get_posisi_sasaran"):
		return target.get_posisi_sasaran()
	if "titik_sasaran" in target and target.titik_sasaran:
		return target.titik_sasaran.global_position
	# Offset sasaran ke badan musuh
	return target.global_position + Vector2(0, -20.0)

func _physics_process(delta: float) -> void:
	if sudah_meledak:
		return
		
	waktu_hidup += delta
	
	# Efek flicker/denyut api dinamis agar tampak HD dan menyala hidup
	var pulse = 1.0 + 0.12 * sin(waktu_hidup * 28.0)
	if flame_sprite:
		flame_sprite.scale = Vector2(0.38, 0.38) * pulse
	if aura_glow:
		aura_glow.scale = Vector2(1.15, 1.15) * (1.0 + 0.15 * cos(waktu_hidup * 22.0))
		
	var target_aktif = false
	if is_instance_valid(target):
		var mati = false
		if "is_dead" in target and target.is_dead:
			mati = true
		if "sudah_mati" in target and target.sudah_mati:
			mati = true
		if "status" in target and str(target.status) == "3": # Status.MATI
			mati = true
		if not mati:
			target_terakhir_pos = _ambil_posisi_target()
			target_aktif = true
			
	var diff = target_terakhir_pos - global_position
	if diff.length_squared() > 0.001:
		arah = diff.normalized()
		rotation = arah.angle()
		
	var jarak = global_position.distance_to(target_terakhir_pos)
	var langkah = speed * delta
	
	if jarak <= 18.0 or langkah >= jarak:
		sudah_meledak = true
		set_physics_process(false)
		global_position = target_terakhir_pos
		
		# Berikan damage ke musuh
		if target_aktif and is_instance_valid(target):
			if target.has_method("terima_damage"):
				target.terima_damage(damage)
			elif target.has_method("take_damage"):
				target.take_damage(damage)
				
		_spawn_efek_ledakan()
		queue_free()
	else:
		global_position += arah * langkah

func _spawn_efek_ledakan() -> void:
	if scene_hit_effect:
		var efek = scene_hit_effect.instantiate() as Node2D
		if efek:
			efek.global_position = global_position
			if get_tree() and get_tree().current_scene:
				get_tree().current_scene.add_child(efek)
			elif get_parent():
				get_parent().add_child(efek)
			else:
				add_child(efek)
