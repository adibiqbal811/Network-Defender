class_name DigitalScanBeam
extends Line2D

## Efek Sinar Pemindaian & Energi Digital (IDS / IPS Scanning Ray)
## Menghubungkan ujung tower IDS langsung ke musuh dengan laser pulsa digital ungu.

var target: Node2D = null
var damage: int = 25
var duration: float = 0.18

func _ready() -> void:
	z_index = 18
	default_color = Color("#9370DB")
	width = 5.0
	
	var tw = create_tween()
	tw.set_parallel(true)
	tw.tween_property(self, "width", 1.0, duration)
	tw.tween_property(self, "modulate:a", 0.0, duration)
	tw.chain().tween_callback(queue_free)
	
	if points.size() >= 2 and is_instance_valid(target):
		set_point_position(1, to_local(target.global_position))
		
	if is_instance_valid(target):
		if target.has_method("take_damage"):
			target.take_damage(damage)
		elif target.has_method("terima_damage"):
			target.terima_damage(damage)

func _process(_delta: float) -> void:
	if points.size() >= 2 and is_instance_valid(target):
		set_point_position(1, to_local(target.global_position))
