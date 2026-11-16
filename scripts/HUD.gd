extends CanvasLayer

var GameState: Node:
	get:
		if is_inside_tree():
			return get_tree().root.get_node_or_null("GameState")
		var ml = Engine.get_main_loop() as SceneTree
		if ml and ml.root:
			return ml.root.get_node_or_null("GameState")
		return null

@onready var label_nyawa: Label = find_child("LabelNyawa", true, false)
@onready var label_packet: Label = find_child("LabelPacket", true, false)
@onready var pesan_server_down: Control = find_child("PesanServerDown", true, false)

func _ready() -> void:
	if GameState:
		if label_nyawa:
			label_nyawa.text = str(GameState.nyawa)
		if label_packet:
			label_packet.text = str(GameState.data_packet)
			
		GameState.nyawa_berubah.connect(_on_nyawa_berubah)
		GameState.packet_berubah.connect(_on_packet_berubah)
		GameState.server_down.connect(_on_server_down)
		
	if pesan_server_down:
		pesan_server_down.visible = false

func _on_nyawa_berubah(nilai: int) -> void:
	if label_nyawa:
		label_nyawa.text = str(nilai)
		_animasi_pop(label_nyawa)

func _on_packet_berubah(nilai: int) -> void:
	if label_packet:
		label_packet.text = str(nilai)
		_animasi_pop(label_packet)

func _animasi_pop(ctrl: Control) -> void:
	if not ctrl:
		return
	ctrl.pivot_offset = ctrl.size / 2.0
	ctrl.scale = Vector2.ONE
	var tw = create_tween()
	tw.tween_property(ctrl, "scale", Vector2(1.35, 1.35), 0.08).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(ctrl, "scale", Vector2(1.0, 1.0), 0.1).set_trans(Tween.TRANS_LINEAR)

func _on_server_down() -> void:
	if pesan_server_down:
		pesan_server_down.visible = true
		pesan_server_down.modulate.a = 0.0
		var tw = create_tween()
		tw.tween_property(pesan_server_down, "modulate:a", 1.0, 0.4)
