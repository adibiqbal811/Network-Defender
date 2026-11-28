extends Node2D

@export var umur: float = 25.0
@export var amplitudo_melayang: float = 4.0
@export var kecepatan_melayang: float = 2.2

var sudah_diambil: bool = false
var waktu_hidup: float = 0.0
var fase_melayang: float = 0.0

@onready var ikon: Sprite2D = get_node_or_null("Ikon")
@onready var area: Area2D = get_node_or_null("Area2D")

var GameState: Node:
	get:
		if is_inside_tree():
			return get_tree().root.get_node_or_null("GameState")
		return null

func _ready() -> void:
	z_index = 22
	add_to_group("item_threat_intel")
	fase_melayang = randf() * TAU
	if area and not area.input_event.is_connected(_on_input_event):
		area.input_event.connect(_on_input_event)

func _process(delta: float) -> void:
	if sudah_diambil:
		return
	waktu_hidup += delta
	var bob := sin(waktu_hidup * kecepatan_melayang + fase_melayang) * amplitudo_melayang
	if ikon:
		ikon.position.y = bob
		var pulse := 1.0 + sin(waktu_hidup * 3.0 + fase_melayang) * 0.08
		ikon.scale = Vector2.ONE * 0.42 * pulse
	if waktu_hidup >= umur - 4.0:
		modulate.a = 0.55 if int(waktu_hidup * 5.0) % 2 == 0 else 1.0
	if waktu_hidup >= umur:
		queue_free()

func _on_input_event(_viewport: Node, event: InputEvent, _shape_index: int) -> void:
	if sudah_diambil:
		return
	var diklik: bool = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	var disentuh: bool = event is InputEventScreenTouch and event.pressed
	if not diklik and not disentuh:
		return

	sudah_diambil = true
	get_viewport().set_input_as_handled()
	if GameState and GameState.has_method("tambah_fragmen_intel"):
		GameState.tambah_fragmen_intel(1)

	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(self, "scale", scale * 1.35, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(self, "modulate:a", 0.0, 0.18)
	tw.chain().tween_callback(queue_free)
