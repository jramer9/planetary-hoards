shader_type canvas_item;
render_mode unshaded;

// Noise textures
uniform sampler2D displacement_noise_texture : source_color;
uniform sampler2D panning_noise_texture : source_color;
uniform sampler2D haze_noise_texture : source_color;
uniform sampler2D SCREENTEXTURE : hint_screen_texture, repeat_disable, filter_linear_mipmap;

// Colours
uniform vec4 base_colour : source_color = vec4(0.14, 0.21, 0.57, 1.0);
uniform vec4 secondary_colour : source_color = vec4(0.53, 0.68, 1.0, 1.0);

// Adjustments
uniform float displacement_amount : hint_range(0.0, 1.0, 0.05) = 0.15;
uniform float displacement_speed : hint_range(0.0, 1.0, 0.1) = 0.1;
uniform float distortion_speed : hint_range(0.0, 1.0, 0.1) = 0.1;
uniform float alpha_amount : hint_range(0.0, 1.0, 0.1) = 0.6;

void fragment() {
	// 1. CIRCLE MASK: Throw away pixels outside the circle
	float dist = distance(UV, vec2(0.5, 0.5));
	if (dist > 0.5) {
		discard; // This completely removes the pixel
	}

	// 2. 2D "wobble" by distorting the UVs based on noise
	float noise_val = texture(displacement_noise_texture, UV + (TIME * displacement_speed)).r;
	vec2 displaced_uv = UV + (noise_val * displacement_amount * 0.1);
	
	// 3. Set up force field colour
	vec2 noise_panning = vec2(-0.1, 0.0) * TIME + displaced_uv;
	float mix_value = texture(panning_noise_texture, noise_panning).r;
	vec3 final_colour = mix(base_colour.rgb, secondary_colour.rgb, mix_value);
	
	// 4. Adding haze / screen distortion
	float noise = texture(haze_noise_texture, displaced_uv + TIME * distortion_speed).r * 2.0;
	vec3 distorted_screen = texture(SCREENTEXTURE, SCREEN_UV + noise * 0.01).rgb;
	
	// 5. Combine the colours
	COLOR.rgb = final_colour + distorted_screen;
	COLOR.a = alpha_amount;
}