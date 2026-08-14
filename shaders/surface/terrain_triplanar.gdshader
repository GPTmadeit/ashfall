shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

// Cliffs and ground. Triplanar projection so level geometry never needs a UV1 unwrap -- chunks can
// be built, cut and rescaled in the editor without an artist touching them.
//
// NOTE: this removes the need for UV1 only. LightmapGI still requires a UV2 unwrap on every static
// mesh, which Godot generates at import. Triplanar does not get you out of that, and the Phase 0
// spec's claim that it did was wrong.
//
// Two material sets blended by vertex colour: paint red in the editor to expose rock through grass.

uniform sampler2D albedo_a : source_color, filter_linear_mipmap, repeat_enable, hint_default_white;
uniform sampler2D normal_a : hint_normal, filter_linear_mipmap, repeat_enable;
uniform vec4 tint_a : source_color = vec4(0.42, 0.44, 0.38, 1.0);
uniform float roughness_a : hint_range(0.0, 1.0) = 0.95;

uniform sampler2D albedo_b : source_color, filter_linear_mipmap, repeat_enable, hint_default_white;
uniform sampler2D normal_b : hint_normal, filter_linear_mipmap, repeat_enable;
uniform vec4 tint_b : source_color = vec4(0.35, 0.31, 0.28, 1.0);
uniform float roughness_b : hint_range(0.0, 1.0) = 0.85;

// World-space tiling, metres per texture repeat.
uniform float texture_scale : hint_range(0.05, 4.0) = 0.35;

// How sharply the three projections cut over. High values band; low values smear.
uniform float blend_sharpness : hint_range(1.0, 16.0) = 4.0;

// Vertex-colour channel driving the A/B blend.
uniform float vertex_blend_strength : hint_range(0.0, 1.0) = 1.0;

// Biome 4 rain. Darkens albedo and drops roughness, which is all "wet" actually is.
uniform float wetness : hint_range(0.0, 1.0) = 0.0;
uniform vec4 wet_tint : source_color = vec4(0.55, 0.58, 0.62, 1.0);

varying vec3 tri_position;
varying vec3 tri_normal;
varying float blend_mask;

void vertex() {
	tri_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz * texture_scale;
	tri_normal = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	blend_mask = clamp(COLOR.r * vertex_blend_strength, 0.0, 1.0);
}

vec4 triplanar(sampler2D tex, vec3 pos, vec3 weights) {
	return texture(tex, pos.zy) * weights.x
		+ texture(tex, pos.xz) * weights.y
		+ texture(tex, pos.xy) * weights.z;
}

void fragment() {
	vec3 weights = pow(abs(tri_normal), vec3(blend_sharpness));
	weights /= (weights.x + weights.y + weights.z);

	vec4 a = triplanar(albedo_a, tri_position, weights) * tint_a;
	vec4 b = triplanar(albedo_b, tri_position, weights) * tint_b;
	vec3 base = mix(a.rgb, b.rgb, blend_mask);

	float rough = mix(roughness_a, roughness_b, blend_mask);

	// Wet ground is darker and smoother, never shinier in albedo.
	ALBEDO = mix(base, base * wet_tint.rgb * 0.65, wetness);
	ROUGHNESS = mix(rough, rough * 0.25, wetness);
	METALLIC = 0.0;

	vec3 n = mix(
		triplanar(normal_a, tri_position, weights).rgb,
		triplanar(normal_b, tri_position, weights).rgb,
		blend_mask
	);
	NORMAL_MAP = n;
}
