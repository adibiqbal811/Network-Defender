extends Control

## Script kompatibilitas untuk Gameplay.tscn
## Mengalihkan eksekusi ke GameSession.tscn yang merupakan prototipe aktif Network Defender.

func _ready() -> void:
	# Mengalihkan ke GameSession secara deferred saat scene lama ini dijalankan
	get_tree().change_scene_to_file.call_deferred("res://scenes/GameSession.tscn")
