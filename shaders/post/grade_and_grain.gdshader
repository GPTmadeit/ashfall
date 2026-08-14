shader_type canvas_item;

// The ONE fullscreen pass: LUT grade, vignette, chromatic aberration, eerie pulse, grain -- in that
// order, on a single ColorRect on a CanvasLayer.
//
// Do not add a second fullscreen quad for any reason. Each one is a full-resolution fill-rate hit,
// and two of them is how a 60 FPS scene becomes a 40 FPS scene on a Mali GPU. Anything new belongs
// in this chain, not beside it.

uniform sampler2D screen_texture : hint_screen_texture, filter_linear;

// 32x32x32 LUT as a 1024x32 strip. Two of them, cross-faded, so a biome transition grades
// continuously instead of snapping when the mood crosses its halfway point.
uniform sampler2D lut_a : filter_linear, hint_default_white;
uniform sampler2D lut_b : filter_linear, hint_default_white;
uniform float lut_mix : hint_range(0.0, 1.0) = 0.0;
uniform float lut_blend : hint_range(0.0, 1.0) = 1.0;

uniform float vignette_strength : hint_range(0.0, 1.0) = 0.18;
uniform float vignette_softness : hint_range(0.01, 1.0) = 0.55;
uniform float grain_amount : hint_range(0.0, 0.3) = 0.02;
uniform float chromatic_aberration : hint_range(0.0, 1.0) = 0.0;

// Eerie-state scanline pulse. Zero everywhere except the Ossuary.
uniform float pulse_strength : hint_range(0.0, 1.0) = 0.0;
uniform float pulse_speed : hint_range(0.0, 8.0) = 1.5;

const float LUT_SIZE = 32.0;

vec3 sample_lut(sampler2D lut, vec3 color) {
	// Strip layout: 32 slices of 32x32, side by side. The two nearest blue slices are blended
	// because banding would otherwise show in exactly the near-black shadows the Ossuary is made of.
	vec3 c = clamp(color, 0.0, 1.0);
	float blue = c.b * (LUT_SIZE - 1.0);
	float slice_lo = floor(blue);
	float slice_hi = min(slice_lo + 1.0, LUT_SIZE - 1.0);
	float t = blue - slice_lo;

	float u = (c.r * (LUT_SIZE - 1.0) + 0.5) / (LUT_SIZE * LUT_SIZE);
	float v = (c.g * (LUT_SIZE - 1.0) + 0.5) / LUT_SIZE;

	vec3 lo = texture(lut, vec2(u + slice_lo / LUT_SIZE, v)).rgb;
	vec3 hi = texture(lut, vec2(u + slice_hi / LUT_SIZE, v)).rgb;
	return mix(lo, hi, t);
}

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 from_centre = uv - vec2(0.5);

	vec3 color;
	if (chromatic_aberration > 0.0) {
		// Radial split: zero at the centre, strongest at the corners, which is how real glass fails.
		vec2 offset = from_centre * chromatic_aberration * 0.01;
		color.r = texture(screen_texture, uv + offset).r;
		color.g = texture(screen_texture, uv).g;
		color.b = texture(screen_texture, uv - offset).b;
	} else {
		color = texture(screen_texture, uv).rgb;
	}

	vec3 graded = mix(sample_lut(lut_a, color), sample_lut(lut_b, color), lut_mix);
	color = mix(color, graded, lut_blend);

	float vignette = 1.0 - smoothstep(vignette_softness, 1.0, length(from_centre) * 1.414);
	color *= mix(1.0, vignette, vignette_strength);

	if (pulse_strength > 0.0) {
		float scan = sin(uv.y * 620.0 + TIME * pulse_speed) * 0.5 + 0.5;
		color *= mix(1.0, 0.92 + scan * 0.08, pulse_strength);
	}

	if (grain_amount > 0.0) {
		float noise = hash(uv * vec2(1920.0, 1080.0) + fract(TIME) * 37.0) - 0.5;
		color += noise * grain_amount;
	}

	COLOR = vec4(color, 1.0);
}
