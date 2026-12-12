shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;
uniform float blur_amount : hint_range(0.0, 5.0) = 1.5;

void fragment() {
	vec4 blurred_color = vec4(0.0);
	float total = 0.0;
	
	// Creates a 9-tap Gaussian blur
	for (float x = -1.0; x <= 1.0; x += 1.0) {
		for (float y = -1.0; y <= 1.0; y += 1.0) {
			vec2 offset = vec2(x, y) * blur_amount * SCREEN_PIXEL_SIZE;
			blurred_color += texture(screen_texture, SCREEN_UV + offset);
			total += 1.0;
		}
	}
	
	blurred_color /= total;
	
	// Optional: Add a slight dark tint over the blurred background
	blurred_color.rgb *= 0.6; 
	
	COLOR = blurred_color;
}