@tool
extends Control

signal tombol_diklik(nama: String, biaya: int)

@export var nama_pilihan: String = "Tower":
	set(val):
		nama_pilihan = val

@export var biaya: int = 3:
	set(val):
		biaya = val
		if label_harga:
			label_harga.text = str(biaya)

@export var ikon: Texture2D:
	set(val):
		ikon = val
		if rect_ikon:
			rect_ikon.texture = val

@export var skala_papan: float = 1.0:
	set(val):
		skala_papan = val
		if papan_harga:
			papan_harga.scale = Vector2(val, val)

@export var warna_kayu_tombol: Color = Color(0.52, 0.30, 0.16, 0.95)
@export var warna_besi_tombol: Color = Color(0.22, 0.18, 0.16, 0.95)

var bisa_dipakai: bool = true:
	set(val):
		bisa_dipakai = val
		_perbarui_tampilan_bisa_dipakai()

var is_hovered: bool = false
var is_pressed: bool = false

@onready var rect_ikon: TextureRect = $Ikon
@onready var papan_harga: Control = $PapanHarga
@onready var label_harga: Label = $PapanHarga/HBox/LabelHarga

func _ready() -> void:
	custom_minimum_size = Vector2(64, 72)
	size = Vector2(64, 72)
	pivot_offset = Vector2(32, 36)
	mouse_filter = Control.MOUSE_FILTER_STOP
	
	if label_harga:
		label_harga.text = str(biaya)
	if rect_ikon and ikon:
		rect_ikon.texture = ikon
	if papan_harga:
		papan_harga.pivot_offset = papan_harga.size * 0.5
		papan_harga.scale = Vector2(skala_papan, skala_papan)
		
	_perbarui_tampilan_bisa_dipakai()
	queue_redraw()

func _draw() -> void:
	var c = Vector2(32, 24)
	var r = 22.0
	
	# 1. Cincin terluar (besi tempa gelap)
	var besi = warna_besi_tombol if bisa_dipakai else Color(0.20, 0.18, 0.17, 0.90)
	draw_arc(c, r, 0.0, TAU, 36, besi, 2.5, true)
	
	# 2. Bevel perunggu dalam
	var perunggu = Color(0.50, 0.38, 0.22, 0.85) if bisa_dipakai else Color(0.28, 0.24, 0.20, 0.70)
	draw_arc(c, r - 2.0, 0.0, TAU, 36, perunggu, 1.5, true)
	
	# 3. Lingkaran dasar kayu (warna hangat CraftPix)
	var kayu = warna_kayu_tombol
	if not bisa_dipakai:
		kayu = Color(0.30, 0.26, 0.24, 0.90)
	elif is_pressed:
		kayu = kayu.darkened(0.25)
	elif is_hovered:
		kayu = kayu.lightened(0.18)
		
	draw_circle(c, r - 2.5, kayu)
	
	# 4. Guratan melingkar serat kayu konsentris
	var serat = Color(0.36, 0.20, 0.10, 0.50) if bisa_dipakai else Color(0.22, 0.18, 0.16, 0.40)
	draw_arc(c, 13.0, 0.0, TAU, 24, serat, 1.0, true)
	
	# 5. 4 rivet/paku perunggu di 4 penjuru cincin
	var rivet = Color(0.85, 0.68, 0.35, 0.90) if bisa_dipakai else Color(0.45, 0.40, 0.36, 0.65)
	var jarak_rivet = 20.0
	for angle in [0.0, PI * 0.5, PI, PI * 1.5]:
		var pos_rivet = c + Vector2(cos(angle), sin(angle)) * jarak_rivet
		draw_circle(pos_rivet, 1.5, rivet)
		
	# 6. Highlight kilap cahaya atas
	if bisa_dipakai:
		var kilap = Color(0.95, 0.85, 0.65, 0.45 if not is_hovered else 0.80)
		draw_arc(c, r - 1.0, -PI * 0.80, -PI * 0.20, 16, kilap, 1.2, true)

func _perbarui_tampilan_bisa_dipakai() -> void:
	if bisa_dipakai:
		modulate = Color(1.0, 1.0, 1.0, 1.0)
		if label_harga:
			label_harga.add_theme_color_override("font_color", Color(0.35, 0.95, 1.0, 1.0))
		if rect_ikon:
			rect_ikon.modulate = Color(1.0, 1.0, 1.0, 1.0)
		if papan_harga:
			papan_harga.modulate = Color(1.0, 1.0, 1.0, 1.0)
	else:
		modulate = Color(0.68, 0.68, 0.72, 0.85)
		if label_harga:
			label_harga.add_theme_color_override("font_color", Color(1.0, 0.35, 0.35, 0.90)) # merah redup
		if rect_ikon:
			rect_ikon.modulate = Color(0.55, 0.55, 0.60, 0.75)
		if papan_harga:
			papan_harga.modulate = Color(0.60, 0.60, 0.65, 0.85) # papan dikelabukan
	queue_redraw()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			is_pressed = true
			var tw = create_tween()
			tw.tween_property(self, "scale", Vector2(0.92, 0.92), 0.06)
			accept_event()
		else:
			if is_pressed:
				is_pressed = false
				var tw = create_tween()
				tw.tween_property(self, "scale", Vector2.ONE, 0.08)
				accept_event()
				tombol_diklik.emit(nama_pilihan, biaya)
		queue_redraw()
	elif event is InputEventScreenTouch:
		if event.pressed:
			is_pressed = true
			var tw = create_tween()
			tw.tween_property(self, "scale", Vector2.ONE * 0.92, 0.06)
			accept_event()
		else:
			if is_pressed:
				is_pressed = false
				var tw = create_tween()
				tw.tween_property(self, "scale", Vector2.ONE, 0.08)
				accept_event()
				tombol_diklik.emit(nama_pilihan, biaya)
		queue_redraw()

func _notification(what: int) -> void:
	if what == NOTIFICATION_MOUSE_ENTER:
		is_hovered = true
		queue_redraw()
	elif what == NOTIFICATION_MOUSE_EXIT:
		is_hovered = false
		is_pressed = false
		scale = Vector2.ONE
		queue_redraw()

func getar() -> void:
	var tw = create_tween()
	var pos_awal = position
	tw.tween_property(self, "position:x", pos_awal.x - 5.0, 0.04)
	tw.tween_property(self, "position:x", pos_awal.x + 5.0, 0.04)
	tw.tween_property(self, "position:x", pos_awal.x - 4.0, 0.04)
	tw.tween_property(self, "position:x", pos_awal.x + 4.0, 0.04)
	tw.tween_property(self, "position:x", pos_awal.x, 0.04)
