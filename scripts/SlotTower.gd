extends Node2D

var terisi: bool = false
var punya_tower: bool = false
var punya_prajurit: bool = false

signal slot_diklik(slot: Node2D)

@onready var area2d: Area2D = $Area2D

func _ready() -> void:
	if area2d:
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
