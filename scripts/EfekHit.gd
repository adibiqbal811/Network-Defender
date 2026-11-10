extends Node2D

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	z_index = 16
	if sprite:
		sprite.animation_finished.connect(_on_animation_finished)
		sprite.play("default")

func _on_animation_finished() -> void:
	queue_free()
