extends Node2D

@export var umur: float = 15.0

var GameState: Node:
	get:
		if is_inside_tree():
			return get_tree().root.get_node_or_null("GameState")
		var ml = Engine.get_main_loop() as SceneTree
		if ml and ml.root:
			return ml.root.get_node_or_null("GameState")
		return null

var sudah_diambil: bool = false
var waktu_hidup: float = 0.0
var sedang_kedip: bool = false
var tween_float: Tween = null
var tween_blink: Tween = null

@onready var sprite: Sprite2D = $Sprite2D
@onready var area2d: Area2D = $Area2D

func _ready() -> void:
	z_index = 20
	add_to_group("item_packet")
	
	if area2d:
		area2d.input_event.connect(_on_area_input_event)
		
	# Efek melayang naik-turun halus
	if sprite:
		tween_float = create_tween().set_loops()
		tween_float.tween_property(sprite, "position:y", -5.0, 0.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tween_float.tween_property(sprite, "position:y", 5.0, 0.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func _process(delta: float) -> void:
	if sudah_diambil:
		return
		
	waktu_hidup += delta
	
	# Berkedip pada 3 detik terakhir
	if waktu_hidup >= (umur - 3.0) and not sedang_kedip:
		sedang_kedip = true
		mulai_berkedip()
		
	if waktu_hidup >= umur:
		queue_free()

func mulai_berkedip() -> void:
	tween_blink = create_tween().set_loops()
	tween_blink.tween_property(self, "modulate:a", 0.25, 0.2)
	tween_blink.tween_property(self, "modulate:a", 1.0, 0.2)

func _on_area_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if sudah_diambil:
		return
		
	var diklik = false
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		diklik = true
	elif event is InputEventScreenTouch and event.pressed:
		diklik = true
		
	if diklik:
		sudah_diambil = true
		var vp = get_viewport()
		if vp:
			vp.set_input_as_handled()
		
		if GameState:
			GameState.tambah_packet(1)
			
		# Matikan tween melayang dan berkedip
		if tween_float:
			tween_float.kill()
		if tween_blink:
			tween_blink.kill()
			
		# Animasi pop dan fade
		var tw = create_tween()
		tw.set_parallel(true)
		tw.tween_property(self, "scale", scale * 1.35, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(self, "modulate:a", 0.0, 0.2)
		tw.chain().tween_callback(queue_free)
