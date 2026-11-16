extends Node2D

@export var skala_efek: float = 1.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	z_index = 16
	if sprite:
		if skala_efek != 1.0:
			sprite.scale *= skala_efek
		sprite.animation_finished.connect(_on_animation_finished)
		sprite.play("default")

func _on_animation_finished() -> void:
	queue_free()
