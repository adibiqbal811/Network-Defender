shader_type canvas_item;

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	if (c.r < 0.03 && c.g < 0.03 && c.b < 0.03) {
		discard;
	}
	COLOR = c;
}
