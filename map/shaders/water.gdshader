shader_type canvas_item;

uniform sampler2D screen_texture: hint_screen_texture;
//Noise texture to apply the distortion effect
uniform sampler2D noise_texture: filter_nearest, repeat_enable;

//Speed of the water waves
uniform vec2 speed = vec2(0.5, 0.2);
// Strength of the distortion effect
uniform float distortion = 0.01;

void vertex() {
	
}

void fragment() {
	//Change UV over time to make the water move
	vec2 uv = UV + speed * TIME;
	// Get a noise value in the [-1, 1] range
	vec2 noise = 2.0 * texture(noise_texture, uv).rg - vec2(1.0);
	//Sample the water texture
	COLOR = texture(TEXTURE, UV);
	//Multiply the color with the water texture
	COLOR *= texture(screen_texture, SCREEN_UV + noise * distortion);
}

//void light() {
//	// Called for every pixel for every light affecting the material.
//	// Uncomment to replace the default light processing function with this one.
//}
