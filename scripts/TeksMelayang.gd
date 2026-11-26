extends Node2D

@onready var label: Label = $Label

func _ready() -> void:
	z_index = 30
	var tw = create_tween()
	tw.set_parallel(true)
	tw.tween_property(self, "position:y", position.y - 40.0, 1.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(self, "modulate:a", 0.0, 1.0).set_ease(Tween.EASE_IN)
	tw.chain().tween_callback(queue_free)

func set_teks(teks: String, warna: Color = Color.WHITE) -> void:
	if label:
		label.text = teks
		if warna != Color.WHITE:
			label.add_theme_color_override("font_color", warna)
	else:
		call_deferred("_set_teks_deferred", teks, warna)

func _set_teks_deferred(teks: String, warna: Color = Color.WHITE) -> void:
	if label:
		label.text = teks
		if warna != Color.WHITE:
			label.add_theme_color_override("font_color", warna)
