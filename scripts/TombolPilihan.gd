@tool
extends Control

## TombolPilihan: Tombol menu radial ala Kingdom Rush
## Memiliki bingkai batu berbevel, plat sudut berpaku besi, ikon khas (Panah, Tameng, Sihir, Bom),
## serta plang harga emas di bagian bawah.

signal tombol_diklik(nama: String, biaya: int)

@export var nama_pilihan: String = "Firewall":
	set(val):
		nama_pilihan = val
		queue_redraw()

@export var jenis_simbol: String = "ARROWS": # "ARROWS", "SHIELD", "MAGIC", "BOMB"
	set(val):
		jenis_simbol = val
		queue_redraw()

@export var biaya: int = 5:
	set(val):
		biaya = val
		if label_harga:
			label_harga.text = str(biaya)

@export var ikon: Texture2D:
	set(val):
		ikon = val
		if rect_ikon:
			rect_ikon.texture = val
		queue_redraw()

var bisa_dipakai: bool = true:
	set(val):
		bisa_dipakai = val
		_perbarui_status()

var is_hovered: bool = false
var is_pressed: bool = false

@onready var rect_ikon: TextureRect = get_node_or_null("Ikon")
@onready var papan_harga: Control = get_node_or_null("PapanHarga")
@onready var label_harga: Label = get_node_or_null("PapanHarga/HBox/LabelHarga")

func _ready() -> void:
	custom_minimum_size = Vector2(64, 74)
	size = Vector2(64, 74)
	pivot_offset = Vector2(32, 37)
	mouse_filter = Control.MOUSE_FILTER_STOP
	
	if rect_ikon:
		rect_ikon.visible = (ikon != null)
		if ikon:
			rect_ikon.texture = ikon
			
	if label_harga:
		label_harga.text = str(biaya)
		
	_perbarui_status()
	queue_redraw()

func _perbarui_status() -> void:
	if label_harga:
		if bisa_dipakai:
			label_harga.add_theme_color_override("font_color", Color(1.0, 0.88, 0.25, 1.0)) # Emas cerah KR
		else:
			label_harga.add_theme_color_override("font_color", Color(0.9, 0.35, 0.35, 0.85)) # Merah redup
	queue_redraw()

func _draw() -> void:
	# Ukuran kotak tombol utama
	var btn_rect = Rect2(4, 2, 56, 52)
	
	# 1. Bayangan bawah tombol
	draw_rect(Rect2(6, 5, 54, 52), Color(0.08, 0.08, 0.10, 0.55), true, -1.0)
	
	# 2. Bingkai luar metalik/batu gelap
	var col_frame = Color(0.24, 0.23, 0.26, 1.0) if bisa_dipakai else Color(0.18, 0.17, 0.19, 0.85)
	if is_hovered and bisa_dipakai:
		col_frame = Color(0.38, 0.36, 0.40, 1.0)
	draw_rect(btn_rect, col_frame, true, -1.0)
	
	# Bevel highlight luar
	var col_bevel = Color(0.48, 0.46, 0.50, 0.9) if bisa_dipakai else Color(0.28, 0.27, 0.30, 0.6)
	draw_rect(btn_rect, col_bevel, false, 2.0)
	
	# 3. Latar dalam batu hitam legam
	var inner_rect = Rect2(9, 7, 46, 42)
	var col_inner = Color(0.13, 0.13, 0.15, 1.0) if bisa_dipakai else Color(0.10, 0.10, 0.11, 0.85)
	if is_pressed:
		col_inner = col_inner.darkened(0.25)
	elif is_hovered and bisa_dipakai:
		col_inner = col_inner.lightened(0.12)
	draw_rect(inner_rect, col_inner, true, -1.0)
	
	# Garis inner shadow
	draw_rect(inner_rect, Color(0.05, 0.05, 0.06, 0.7), false, 1.5)
	
	# 4. Plat Sudut Besi & Rivet Paku ala Kingdom Rush
	var rivet_color = Color(0.85, 0.75, 0.40, 0.95) if bisa_dipakai else Color(0.40, 0.38, 0.35, 0.7)
	var rivet_pts = [
		Vector2(11, 9),
		Vector2(53, 9),
		Vector2(11, 47),
		Vector2(53, 47)
	]
	for pt in rivet_pts:
		draw_circle(pt, 2.0, Color(0.2, 0.2, 0.22, 1.0))
		draw_circle(pt + Vector2(-0.4, -0.4), 1.4, rivet_color)
		
	# 5. Gambar Simbol Vektor jika tidak ada tekstur
	if not ikon or not rect_ikon or not rect_ikon.visible:
		_gambar_simbol_vektor()
		
	# 6. Efek Aura Hover
	if is_hovered and bisa_dipakai:
		draw_rect(btn_rect.grow(1.5), Color(1.0, 0.85, 0.30, 0.35), false, 1.8)

func _gambar_simbol_vektor() -> void:
	var alpha_unit = 1.0 if bisa_dipakai else 0.45
	
	match jenis_simbol.to_upper():
		"ARROWS", "PANAH", "FIREWALL":
			# 3 Panah Ranged menghadap kiri atas
			var shaft_col = Color(0.85, 0.65, 0.30, alpha_unit)
			var head_col = Color(0.95, 0.96, 0.98, alpha_unit)
			var fletch_col = Color(1.0, 0.42, 0.22, alpha_unit)
			
			# Panah 1 (Tengah)
			draw_line(Vector2(44, 38), Vector2(23, 17), shaft_col, 2.4, true)
			draw_line(Vector2(44, 38), Vector2(48, 42), fletch_col, 2.8, true)
			_draw_arrowhead(Vector2(21, 15), Vector2(-1, -1).normalized(), head_col)
			
			# Panah 2 (Kanan Atas)
			draw_line(Vector2(49, 31), Vector2(30, 12), shaft_col, 2.2, true)
			draw_line(Vector2(49, 31), Vector2(53, 35), fletch_col, 2.6, true)
			_draw_arrowhead(Vector2(28, 10), Vector2(-1, -1).normalized(), head_col)
			
			# Panah 3 (Kiri Bawah)
			draw_line(Vector2(38, 44), Vector2(19, 25), shaft_col, 2.2, true)
			draw_line(Vector2(38, 44), Vector2(42, 48), fletch_col, 2.6, true)
			_draw_arrowhead(Vector2(17, 23), Vector2(-1, -1).normalized(), head_col)
			
		"SHIELD", "TAMENG", "PRAJURIT":
			# Tameng Ksatria / Cyber Shield
			var rim_col = Color(0.80, 0.84, 0.88, alpha_unit)
			var body_col = Color(0.30, 0.48, 0.70, alpha_unit)
			var cross_col = Color(0.95, 0.95, 0.95, alpha_unit)
			
			var pts = PackedVector2Array([
				Vector2(20, 14),
				Vector2(44, 14),
				Vector2(44, 28),
				Vector2(32, 42),
				Vector2(20, 28)
			])
			draw_colored_polygon(pts, body_col)
			
			# Rim luar tameng
			draw_polyline(pts, rim_col, 2.2, true)
			draw_line(Vector2(20, 14), Vector2(44, 14), rim_col, 2.2, true)
			
			# Salib perak tengah
			draw_line(Vector2(32, 16), Vector2(32, 38), cross_col, 2.0, true)
			draw_line(Vector2(23, 23), Vector2(41, 23), cross_col, 2.0, true)
			draw_circle(Vector2(32, 23), 2.2, Color(1, 0.85, 0.3, alpha_unit))
			
		"MAGIC", "SIHIR", "IDS", "ANTIVIRUS":
			# Tongkat Sihir & Bola Kristal Biru/Ungu Bercahaya
			var staff_col = Color(0.88, 0.74, 0.28, alpha_unit)
			var orb_col = Color(0.40, 0.88, 1.0, alpha_unit)
			var glow_col = Color(0.65, 0.45, 0.95, 0.4 * alpha_unit)
			
			# Tongkat emas miring
			draw_line(Vector2(20, 42), Vector2(36, 22), staff_col, 3.2, true)
			draw_line(Vector2(20, 42), Vector2(23, 44), Color(0.6, 0.45, 0.15, alpha_unit), 3.2, true)
			
			# Penyangga orb
			draw_arc(Vector2(37, 21), 6.5, -PI * 0.2, PI * 0.9, 16, staff_col, 2.5, true)
			
			# Bola Kristal Luminous
			draw_circle(Vector2(38, 19), 11.0, glow_col)
			draw_circle(Vector2(38, 19), 7.5, orb_col)
			draw_circle(Vector2(36, 17), 2.8, Color(1, 1, 1, 0.9 * alpha_unit))
			
		"BOMB", "BOM", "ARTILLERY":
			# Bom Besi Hitam dengan Sumbu Menyala
			var bomb_col = Color(0.26, 0.28, 0.32, alpha_unit)
			var fuse_neck = Color(0.72, 0.58, 0.25, alpha_unit)
			var fuse_cord = Color(0.90, 0.82, 0.65, alpha_unit)
			var spark_col = Color(1.0, 0.80, 0.10, alpha_unit)
			var flame_col = Color(1.0, 0.35, 0.10, alpha_unit)
			
			# Bola bom
			draw_circle(Vector2(30, 29), 11.5, bomb_col)
			draw_circle(Vector2(27, 25), 3.0, Color(0.55, 0.60, 0.68, 0.7 * alpha_unit)) # specular
			
			# Leher sumbu
			draw_rect(Rect2(32, 17, 6, 4), fuse_neck, true)
			
			# Tali sumbu
			draw_line(Vector2(36, 17), Vector2(41, 12), fuse_cord, 2.0, true)
			
			# Percikan api meletup
			draw_circle(Vector2(41, 12), 4.5, flame_col)
			draw_circle(Vector2(41, 12), 2.5, spark_col)
			draw_line(Vector2(41, 12), Vector2(46, 9), spark_col, 1.5, true)
			draw_line(Vector2(41, 12), Vector2(43, 6), spark_col, 1.5, true)
			draw_line(Vector2(41, 12), Vector2(39, 7), spark_col, 1.5, true)

func _draw_arrowhead(pos: Vector2, dir: Vector2, col: Color) -> void:
	var perp = Vector2(-dir.y, dir.x)
	var tip = pos + dir * 6.0
	var left = pos - dir * 4.0 + perp * 4.5
	var right = pos - dir * 4.0 - perp * 4.5
	draw_colored_polygon(PackedVector2Array([tip, left, pos - dir * 1.5, right]), col)

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			is_pressed = true
			var tw = create_tween()
			tw.tween_property(self, "scale", Vector2(0.92, 0.92), 0.05)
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
			tw.tween_property(self, "scale", Vector2.ONE * 0.92, 0.05)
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
		var tw = create_tween()
		tw.tween_property(self, "scale", Vector2(1.06, 1.06), 0.08)
		queue_redraw()
	elif what == NOTIFICATION_MOUSE_EXIT:
		is_hovered = false
		is_pressed = false
		var tw = create_tween()
		tw.tween_property(self, "scale", Vector2.ONE, 0.08)
		queue_redraw()

func getar() -> void:
	var tw = create_tween()
	var pos_awal = position
	tw.tween_property(self, "position:x", pos_awal.x - 5.0, 0.03)
	tw.tween_property(self, "position:x", pos_awal.x + 5.0, 0.03)
	tw.tween_property(self, "position:x", pos_awal.x - 3.0, 0.03)
	tw.tween_property(self, "position:x", pos_awal.x + 3.0, 0.03)
	tw.tween_property(self, "position:x", pos_awal.x, 0.03)
