class_name PintuInternet
extends Node2D

## Marker Simbol Pintu Keluar / Spawn Musuh
## Menggantikan teks "Internet" dengan simbol portal ancaman musuh interaktif

@onready var simbol: Sprite2D = $Simbol

func _ready() -> void:
	if simbol:
		simbol.scale = Vector2(0.75, 0.75)
		var tween = create_tween().set_loops()
		tween.tween_property(simbol, "scale", Vector2(0.85, 0.85), 1.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tween.tween_property(simbol, "scale", Vector2(0.70, 0.70), 1.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
