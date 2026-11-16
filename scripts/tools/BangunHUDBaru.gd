@tool
extends SceneTree

func _init() -> void:
	print("=== MEMBANGUN ULANG scenes/ui/HUD.tscn (BORDERLESS) ===")
	
	var hud = CanvasLayer.new()
	hud.name = "HUD"
	var hud_script = load("res://scripts/HUD.gd")
	hud.set_script(hud_script)
	
	# Root container
	var hud_container = Control.new()
	hud_container.name = "HUDContainer"
	hud_container.set_anchors_preset(Control.PRESET_FULL_RECT)
	hud_container.grow_horizontal = Control.GROW_DIRECTION_BOTH
	hud_container.grow_vertical = Control.GROW_DIRECTION_BOTH
	hud_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(hud_container)
	hud_container.owner = hud
	
	# MarginTopLeft (16 px margin dari pojok kiri-atas)
	var margin_tl = MarginContainer.new()
	margin_tl.name = "MarginTopLeft"
	margin_tl.add_theme_constant_override("margin_left", 16)
	margin_tl.add_theme_constant_override("margin_top", 16)
	margin_tl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_container.add_child(margin_tl)
	margin_tl.owner = hud
	
	# BarInfo (HBoxContainer)
	var bar_info = HBoxContainer.new()
	bar_info.name = "BarInfo"
	bar_info.add_theme_constant_override("separation", 28)
	bar_info.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar_info.alignment = BoxContainer.ALIGNMENT_CENTER
	margin_tl.add_child(bar_info)
	bar_info.owner = hud
	
	# PanelNyawa (HBoxContainer)
	var panel_nyawa = HBoxContainer.new()
	panel_nyawa.name = "PanelNyawa"
	panel_nyawa.alignment = BoxContainer.ALIGNMENT_CENTER
	panel_nyawa.add_theme_constant_override("separation", 10)
	panel_nyawa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar_info.add_child(panel_nyawa)
	panel_nyawa.owner = hud
	
	var hati = TextureRect.new()
	hati.name = "Hati"
	hati.texture = load("res://assets/heart/heart.png")
	hati.custom_minimum_size = Vector2(38, 34)
	hati.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	hati.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	hati.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel_nyawa.add_child(hati)
	hati.owner = hud
	
	var label_nyawa = Label.new()
	label_nyawa.name = "LabelNyawa"
	label_nyawa.text = "5"
	label_nyawa.add_theme_font_size_override("font_size", 28)
	label_nyawa.add_theme_color_override("font_color", Color(1, 0.96, 0.94, 1))
	label_nyawa.add_theme_color_override("font_outline_color", Color(0.08, 0.08, 0.12, 0.95))
	label_nyawa.add_theme_constant_override("outline_size", 5)
	label_nyawa.add_theme_constant_override("shadow_offset_x", 2)
	label_nyawa.add_theme_constant_override("shadow_offset_y", 2)
	label_nyawa.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.7))
	label_nyawa.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label_nyawa.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label_nyawa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel_nyawa.add_child(label_nyawa)
	label_nyawa.owner = hud
	
	# PanelItem (HBoxContainer)
	var panel_item = HBoxContainer.new()
	panel_item.name = "PanelItem"
	panel_item.alignment = BoxContainer.ALIGNMENT_CENTER
	panel_item.add_theme_constant_override("separation", 10)
	panel_item.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar_info.add_child(panel_item)
	panel_item.owner = hud
	
	var wadah_ikon = Control.new()
	wadah_ikon.name = "WadahIkonItem"
	wadah_ikon.custom_minimum_size = Vector2(30, 38)
	wadah_ikon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel_item.add_child(wadah_ikon)
	wadah_ikon.owner = hud
	
	var anim_spr = AnimatedSprite2D.new()
	anim_spr.name = "AnimatedSprite2D"
	anim_spr.sprite_frames = load("res://resources/frames_item.tres")
	anim_spr.animation = "melayang"
	anim_spr.autoplay = "melayang"
	anim_spr.position = Vector2(15, 19)
	anim_spr.scale = Vector2(0.22, 0.22)
	wadah_ikon.add_child(anim_spr)
	anim_spr.owner = hud
	
	var label_packet = Label.new()
	label_packet.name = "LabelPacket"
	label_packet.text = "3"
	label_packet.add_theme_font_size_override("font_size", 28)
	label_packet.add_theme_color_override("font_color", Color(0.25, 0.9, 1, 1))
	label_packet.add_theme_color_override("font_outline_color", Color(0.08, 0.08, 0.12, 0.95))
	label_packet.add_theme_constant_override("outline_size", 5)
	label_packet.add_theme_constant_override("shadow_offset_x", 2)
	label_packet.add_theme_constant_override("shadow_offset_y", 2)
	label_packet.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.7))
	label_packet.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label_packet.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label_packet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel_item.add_child(label_packet)
	label_packet.owner = hud
	
	# PesanServerDown
	var pesan_down = CenterContainer.new()
	pesan_down.name = "PesanServerDown"
	pesan_down.visible = false
	pesan_down.set_anchors_preset(Control.PRESET_FULL_RECT)
	pesan_down.grow_horizontal = Control.GROW_DIRECTION_BOTH
	pesan_down.grow_vertical = Control.GROW_DIRECTION_BOTH
	pesan_down.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_container.add_child(pesan_down)
	pesan_down.owner = hud
	
	var style_panel = StyleBoxFlat.new()
	style_panel.bg_color = Color(0.04, 0.05, 0.08, 0.88)
	style_panel.set_corner_radius_all(10)
	style_panel.content_margin_left = 24.0
	style_panel.content_margin_top = 24.0
	style_panel.content_margin_right = 24.0
	style_panel.content_margin_bottom = 24.0
	
	var panel_pesan = PanelContainer.new()
	panel_pesan.name = "PanelPesan"
	panel_pesan.add_theme_stylebox_override("panel", style_panel)
	panel_pesan.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pesan_down.add_child(panel_pesan)
	panel_pesan.owner = hud
	
	var lbl_down = Label.new()
	lbl_down.name = "LabelServerDown"
	lbl_down.text = "SERVER DOWN"
	lbl_down.add_theme_font_size_override("font_size", 48)
	lbl_down.add_theme_color_override("font_color", Color(1.0, 0.25, 0.25, 1.0))
	lbl_down.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 1.0))
	lbl_down.add_theme_constant_override("outline_size", 6)
	lbl_down.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_down.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl_down.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel_pesan.add_child(lbl_down)
	lbl_down.owner = hud
	
	var packed = PackedScene.new()
	packed.pack(hud)
	ResourceSaver.save(packed, "res://scenes/ui/HUD.tscn")
	print("SUKSES: res://scenes/ui/HUD.tscn borderless berhasil disimpan!")
	quit()
