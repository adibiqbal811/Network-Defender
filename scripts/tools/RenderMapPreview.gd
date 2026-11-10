extends SceneTree

var canvas: Image

func _init():
	print("=== RENDERING PREVIEW MAP LEVEL 1 ===")
	var sc = load("res://scenes/layar/GameSession.tscn") as PackedScene
	var root = sc.instantiate()
	
	canvas = Image.create(1280, 720, false, Image.FORMAT_RGBA8)
	canvas.fill(Color(0.1, 0.12, 0.15, 1.0))
	
	render_recursive(root, Transform2D.IDENTITY)
	
	var out_path = ProjectSettings.globalize_path("res://scripts/tools/map_level1_final_preview.png")
	canvas.save_png(out_path)
	print("Preview successfully saved to: ", out_path)
	root.free()
	quit()

func render_recursive(n: Node, parent_trans: Transform2D):
	var cur_trans = parent_trans
	if n is Node2D:
		cur_trans = parent_trans * n.transform
		
	if n is Sprite2D and n.texture:
		var tex = n.texture
		var src_img = tex.get_image()
		if src_img:
			src_img = src_img.duplicate()
			src_img.convert(Image.FORMAT_RGBA8)
			
			if n.region_enabled and n.region_rect != Rect2():
				src_img = src_img.get_region(Rect2i(n.region_rect))
				
			if n.flip_h:
				src_img.flip_x()
			if n.flip_v:
				src_img.flip_y()
				
			var final_scale = cur_trans.get_scale()
			var w = int(round(src_img.get_width() * abs(final_scale.x)))
			var h = int(round(src_img.get_height() * abs(final_scale.y)))
			if w > 0 and h > 0:
				src_img.resize(w, h, Image.INTERPOLATE_BILINEAR)
				var pos = cur_trans.origin
				var top_left = pos - Vector2(w / 2.0, h / 2.0)
				
				for py in range(h):
					var dy = int(round(top_left.y)) + py
					if dy < 0 or dy >= 720: continue
					for px in range(w):
						var dx = int(round(top_left.x)) + px
						if dx < 0 or dx >= 1280: continue
						var sc_col = src_img.get_pixel(px, py)
						if sc_col.a > 0.01:
							var bg = canvas.get_pixel(dx, dy)
							var out = bg.lerp(sc_col, sc_col.a)
							out.a = 1.0
							canvas.set_pixel(dx, dy, out)
							
	if n is ColorRect:
		var pos = cur_trans.origin + n.position
		var sz = n.size
		for py in range(int(sz.y)):
			var dy = int(round(pos.y)) + py
			if dy < 0 or dy >= 720: continue
			for px in range(int(sz.x)):
				var dx = int(round(pos.x)) + px
				if dx < 0 or dx >= 1280: continue
				canvas.set_pixel(dx, dy, n.color)
				
	if n is Line2D and n.visible:
		for pt in n.points:
			var world_pt = cur_trans * pt
			var ix = int(round(world_pt.x))
			var iy = int(round(world_pt.y))
			for oy in range(-1, 2):
				for ox in range(-1, 2):
					var dx = ix + ox
					var dy = iy + oy
					if dx >= 0 and dx < 1280 and dy >= 0 and dy < 720:
						var bg = canvas.get_pixel(dx, dy)
						var out = bg.lerp(n.default_color, n.default_color.a)
						out.a = 1.0
						canvas.set_pixel(dx, dy, out)

	for child in n.get_children():
		render_recursive(child, cur_trans)
