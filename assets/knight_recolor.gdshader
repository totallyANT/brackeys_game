shader_type canvas_item;
// Swaps the knight's red, gold and green, and tints the greys of the armor.
// Only the color changes, so fading the sprite with modulate still works.

uniform vec4 plume : source_color = vec4(0.824, 0.125, 0.173, 1.0);
uniform vec4 trim : source_color = vec4(0.922, 0.655, 0.141, 1.0);
uniform vec4 cloth : source_color = vec4(0.039, 0.439, 0.188, 1.0);
uniform vec4 metal : source_color = vec4(1.0);

void fragment() {
	vec3 c = texture(TEXTURE, UV).rgb;
	float high = max(c.r, max(c.g, c.b));
	float low = min(c.r, min(c.g, c.b));
	if (high > 0.2) {
		if (high - low < 0.15) {
			COLOR.rgb = c * metal.rgb;
		} else if (c.g > c.r) {
			COLOR.rgb = cloth.rgb;
		} else if (c.g > 0.4) {
			COLOR.rgb = trim.rgb;
		} else {
			COLOR.rgb = plume.rgb;
		}
	}
}
