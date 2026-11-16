extends Node2D

@export var jangkauan: float = 200.0
@export var damage: int = 10
@export var jeda_tembak: float = 0.9
@export var jenis: String = "Firewall"

@export var skala_tower: float = 0.40:
	set(val):
		skala_tower = val
		if visual_tower:
			visual_tower.scale = Vector2(val, val)

@export var offset_sprite: Vector2 = Vector2(0.0, 21.0):
	set(val):
		offset_sprite = val
		if visual_tower:
			visual_tower.position = val

@export var scene_proyektil: PackedScene = preload("res://scenes/objek/PeluruBesi.tscn")

@onready var timer_tembak: Timer = $TembakTimer
@onready var area_jangkauan: Area2D = $AreaJangkauan
@onready var shape_jangkauan: CollisionShape2D = $AreaJangkauan/CollisionShape2D
@onready var visual_tower: Node2D = get_node_or_null("TowerFirewall")
@onready var titik_tembak: Marker2D = find_child("TitikTembak", true, false)

func _ready() -> void:
	z_index = 8
	y_sort_enabled = true
	
	if visual_tower:
		visual_tower.scale = Vector2(skala_tower, skala_tower)
		visual_tower.position = offset_sprite
		
	if timer_tembak:
		timer_tembak.wait_time = jeda_tembak
		timer_tembak.timeout.connect(_on_tembak_timer_timeout)
		timer_tembak.start()
		
	if shape_jangkauan and shape_jangkauan.shape is CircleShape2D:
		(shape_jangkauan.shape as CircleShape2D).radius = jangkauan

func _on_tembak_timer_timeout() -> void:
	var target = cari_target_terjauh()
	if target:
		tembak(target)

func cari_target_terjauh() -> Node2D:
	var musuh_list = get_tree().get_nodes_in_group("musuh")
	var target_terbaik: Node2D = null
	var progress_terjauh: float = -1.0
	
	for m in musuh_list:
		var musuh = m as PathFollow2D
		if not musuh or musuh.sudah_mati:
			continue
			
		var jarak = global_position.distance_to(musuh.global_position)
		if jarak <= jangkauan:
			if musuh.progress > progress_terjauh:
				progress_terjauh = musuh.progress
				target_terbaik = musuh
				
	return target_terbaik

func tembak(target: Node2D) -> void:
	if not scene_proyektil:
		return
	var proy = scene_proyektil.instantiate() as Node2D
	if not proy:
		return
		
	# Gunakan TitikTembak jika tersedia, atau fallback offset
	var titik_keluar = global_position + Vector2(0, -56)
	if titik_tembak:
		titik_keluar = titik_tembak.global_position
		
	proy.global_position = titik_keluar
	proy.target = target
	proy.damage = damage
	
	_efek_sentak_tembak()
	
	if get_tree() and get_tree().current_scene:
		get_tree().current_scene.add_child(proy)
	elif get_parent():
		get_parent().add_child(proy)
	else:
		add_child(proy)

func _efek_sentak_tembak() -> void:
	if not visual_tower:
		return
	var s_awal = Vector2(skala_tower, skala_tower)
	var tw = create_tween()
	tw.tween_property(visual_tower, "scale", s_awal * 0.95, 0.06).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_property(visual_tower, "scale", s_awal, 0.06).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
