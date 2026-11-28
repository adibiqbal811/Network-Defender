extends Node2D

var terisi: bool = false
var punya_tower: bool = false
var punya_prajurit: bool = false

signal slot_diklik(slot: Node2D)

@onready var area2d: Area2D = $Area2D

func _ready() -> void:
	if area2d:
		if area2d.get_node_or_null("CollisionShape2D") == null:
			var collision = CollisionShape2D.new()
			collision.name = "CollisionShape2D"
			var circle = CircleShape2D.new()
			circle.radius = 45.0
			collision.shape = circle
			area2d.add_child(collision)
		if not area2d.input_event.is_connected(_on_area_input_event):
			area2d.input_event.connect(_on_area_input_event)

func _on_area_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	var diklik = false
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		diklik = true
	elif event is InputEventScreenTouch and event.pressed:
		diklik = true
		
	if diklik:
		var vp = get_viewport()
		if vp:
			vp.set_input_as_handled()
		slot_diklik.emit(self)
