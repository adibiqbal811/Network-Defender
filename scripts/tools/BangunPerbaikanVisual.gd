extends SceneTree

const DIR_RESOURCES = "res://resources/"
const DIR_OBJEK = "res://scenes/objek/"
const DIR_UI = "res://scenes/ui/"

func _init():
	print("=== MEMBANGUN PERBAIKAN VISUAL HUD & ITEM ===")
	buat_resource_border_dan_item()
	bangun_scene_item_packet()
	bangun_scene_hud()
	print("=== PERBAIKAN VISUAL SELESAI ===")
	quit()

func simpan_resource(res: Resource, path: String):
	var err = ResourceSaver.save(res, path)
	if err == OK:
		print("Tersimpan resource: ", path)
	else:
		printerr("Gagal menyimpan resource: ", path, " err: ", err)

func simpan_scene(root_node: Node, path: String):
	var scene = PackedScene.new()
	var err = scene.pack(root_node)
	if err == OK:
		var save_err = ResourceSaver.save(scene, path)
		if save_err == OK:
			print("Tersimpan scene: ", path)
		else:
			printerr("Gagal menyimpan scene: ", path, " err: ", save_err)
	else:
		printerr("Gagal me-pack scene: ", path, " err: ", err)
	root_node.free()

func buat_resource_border_dan_item():
	# 1. AtlasTexture untuk Border Heart (trimmed bbox: 26, 8, 909, 247)
	var tex_border = load("res://assets/border-heart/border-heart.png")
	var atlas_border = AtlasTexture.new()
	atlas_border.atlas = tex_border
	atlas_border.region = Rect2(26, 8, 909, 247)
	simpan_resource(atlas_border, DIR_RESOURCES + "texture_border_heart.tres")
	
	# 2. frames_item.tres (8 frame dari item.png, seragam 120 x 173 px)
	var tex_item = load("res://assets/item/item.png")
	var frames_item = SpriteFrames.new()
	if not frames_item.has_animation("melayang"):
		frames_item.add_animation("melayang")
	frames_item.set_animation_loop("melayang", true)
	frames_item.set_animation_speed("melayang", 10.0)
	
	# Koordinat X visual center 8 frame:
	# 1: 96, 2: 279, 3: 456, 4: 636, 5: 818, 6: 990, 7: 1167, 8: 1352
	var frame_rects = [
		Rect2(36, 0, 120, 173),
		Rect2(219, 0, 120, 173),
		Rect2(396, 0, 120, 173),
		Rect2(576, 0, 120, 173),
		Rect2(758, 0, 120, 173),
		Rect2(930, 0, 120, 173),
		Rect2(1107, 0, 120, 173),
		Rect2(1292, 0, 120, 173)
	]
	
	for i in range(frame_rects.size()):
		var at = AtlasTexture.new()
		at.atlas = tex_item
		at.region = frame_rects[i]
		frames_item.add_frame("melayang", at)
		
	simpan_resource(frames_item, DIR_RESOURCES + "frames_item.tres")
	
	# Perbarui juga texture_packet.tres ke frame 1 agar konsisten
	var at_packet1 = AtlasTexture.new()
	at_packet1.atlas = tex_item
	at_packet1.region = frame_rects[0]
	simpan_resource(at_packet1, DIR_RESOURCES + "texture_packet.tres")

func bangun_scene_item_packet():
	var root = Node2D.new()
	root.name = "ItemPacket"
	root.z_index = 20
	root.set_script(load("res://scripts/ItemPacket.gd"))
	
	var spr = AnimatedSprite2D.new()
	spr.name = "AnimatedSprite2D"
	spr.sprite_frames = load(DIR_RESOURCES + "frames_item.tres")
	spr.animation = "melayang"
	spr.autoplay = "melayang"
	spr.centered = true
	# Tinggi tampil sekitar 45 px (45 / 173 ≈ 0.26)
	spr.scale = Vector2(0.26, 0.26)
	root.add_child(spr)
	spr.owner = root
	
	var area = Area2D.new()
	area.name = "Area2D"
	var col = CollisionShape2D.new()
	col.name = "CollisionShape2D"
	var shape = CircleShape2D.new()
	shape.radius = 30.0
	col.shape = shape
	area.add_child(col)
	root.add_child(area)
	area.owner = root
	col.owner = root
	
	simpan_scene(root, DIR_OBJEK + "ItemPacket.tscn")

func bangun_scene_hud():
	var root = CanvasLayer.new()
	root.name = "HUD"
	root.set_script(load("res://scripts/HUD.gd"))
	
	var hud_ctrl = Control.new()
	hud_ctrl.name = "HUDContainer"
	hud_ctrl.set_anchors_preset(Control.PRESET_FULL_RECT)
	hud_ctrl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(hud_ctrl)
	hud_ctrl.owner = root
	
	# Margin Container pojok kiri atas (margin 16 px)
	var margin = MarginContainer.new()
	margin.name = "MarginTopLeft"
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_top", 16)
	hud_ctrl.add_child(margin)
	margin.owner = root
	
	# BarPanel menampung PanelNyawa dan PanelItem berdampingan
	# Tinggi panel 58 px, lebar 212 px (proporsi pas dengan border 3.68)
	var bar_panel = HBoxContainer.new()
	bar_panel.name = "BarPanel"
	bar_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar_panel.add_theme_constant_override("separation", 16)
	margin.add_child(bar_panel)
	bar_panel.owner = root
	
	var tex_border = load(DIR_RESOURCES + "texture_border_heart.tres")
	var tex_hati = load("res://assets/heart/heart.png")
	var frames_item = load(DIR_RESOURCES + "frames_item.tres")
	
	# 1. PanelNyawa
	var p_nyawa = Control.new()
	p_nyawa.name = "PanelNyawa"
	p_nyawa.custom_minimum_size = Vector2(212, 58)
	p_nyawa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar_panel.add_child(p_nyawa)
	p_nyawa.owner = root
	
	var bg_nyawa = TextureRect.new()
	bg_nyawa.name = "Bingkai"
	bg_nyawa.texture = tex_border
	bg_nyawa.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg_nyawa.stretch_mode = TextureRect.STRETCH_SCALE
	bg_nyawa.size = Vector2(212, 58)
	bg_nyawa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p_nyawa.add_child(bg_nyawa)
	bg_nyawa.owner = root
	
	var icon_hati = TextureRect.new()
	icon_hati.name = "Hati"
	icon_hati.texture = tex_hati
	icon_hati.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon_hati.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon_hati.size = Vector2(38, 32)
	icon_hati.position = Vector2(18, 13)
	icon_hati.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p_nyawa.add_child(icon_hati)
	icon_hati.owner = root
	
	var lbl_nyawa = Label.new()
	lbl_nyawa.name = "LabelNyawa"
	lbl_nyawa.text = "5"
	lbl_nyawa.position = Vector2(62, 10)
	lbl_nyawa.size = Vector2(134, 38)
	lbl_nyawa.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_nyawa.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl_nyawa.add_theme_font_size_override("font_size", 26)
	lbl_nyawa.add_theme_color_override("font_color", Color(1.0, 0.96, 0.94))
	lbl_nyawa.add_theme_constant_override("outline_size", 5)
	lbl_nyawa.add_theme_color_override("font_outline_color", Color(0.08, 0.08, 0.12, 0.95))
	lbl_nyawa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p_nyawa.add_child(lbl_nyawa)
	lbl_nyawa.owner = root
	
	# 2. PanelItem
	var p_item = Control.new()
	p_item.name = "PanelItem"
	p_item.custom_minimum_size = Vector2(212, 58)
	p_item.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar_panel.add_child(p_item)
	p_item.owner = root
	
	var bg_item = TextureRect.new()
	bg_item.name = "Bingkai"
	bg_item.texture = tex_border
	bg_item.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg_item.stretch_mode = TextureRect.STRETCH_SCALE
	bg_item.size = Vector2(212, 58)
	bg_item.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p_item.add_child(bg_item)
	bg_item.owner = root
	
	var c_icon_item = Control.new()
	c_icon_item.name = "WadahIkonItem"
	c_icon_item.position = Vector2(37, 29) # Titik tengah wadah ikon
	c_icon_item.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p_item.add_child(c_icon_item)
	c_icon_item.owner = root
	
	var anim_item_hud = AnimatedSprite2D.new()
	anim_item_hud.name = "AnimatedSprite2D"
	anim_item_hud.sprite_frames = frames_item
	anim_item_hud.animation = "melayang"
	anim_item_hud.autoplay = "melayang"
	anim_item_hud.scale = Vector2(0.20, 0.20)
	anim_item_hud.centered = true
	c_icon_item.add_child(anim_item_hud)
	anim_item_hud.owner = root
	
	var lbl_packet = Label.new()
	lbl_packet.name = "LabelPacket"
	lbl_packet.text = "3"
	lbl_packet.position = Vector2(62, 10)
	lbl_packet.size = Vector2(134, 38)
	lbl_packet.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_packet.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl_packet.add_theme_font_size_override("font_size", 26)
	lbl_packet.add_theme_color_override("font_color", Color(0.25, 0.90, 1.0))
	lbl_packet.add_theme_constant_override("outline_size", 5)
	lbl_packet.add_theme_color_override("font_outline_color", Color(0.08, 0.08, 0.12, 0.95))
	lbl_packet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p_item.add_child(lbl_packet)
	lbl_packet.owner = root
	
	# 3. Pesan Server Down Tengah Layar
	var c_down = CenterContainer.new()
	c_down.name = "PesanServerDown"
	c_down.set_anchors_preset(Control.PRESET_FULL_RECT)
	c_down.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c_down.visible = false
	hud_ctrl.add_child(c_down)
	c_down.owner = root
	
	var panel = PanelContainer.new()
	panel.name = "PanelPesan"
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sbox = StyleBoxFlat.new()
	sbox.bg_color = Color(0.04, 0.05, 0.08, 0.88)
	sbox.set_corner_radius_all(10)
	sbox.set_content_margin_all(24)
	panel.add_theme_stylebox_override("panel", sbox)
	c_down.add_child(panel)
	panel.owner = root
	
	var lbl_down = Label.new()
	lbl_down.name = "LabelServerDown"
	lbl_down.text = "SERVER DOWN"
	lbl_down.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_down.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl_down.add_theme_font_size_override("font_size", 48)
	lbl_down.add_theme_color_override("font_color", Color(1.0, 0.25, 0.25))
	lbl_down.add_theme_constant_override("outline_size", 6)
	lbl_down.add_theme_color_override("font_outline_color", Color.BLACK)
	lbl_down.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(lbl_down)
	lbl_down.owner = root
	
	simpan_scene(root, DIR_UI + "HUD.tscn")
