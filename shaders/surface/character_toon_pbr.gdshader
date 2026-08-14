shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

// Hybrid toon/PBR: quantized diffuse bands with real specular. The workhorse -- player, every
// enemy, every boss. Mobile renderer only; nothing here needs a feature Forward+ has and it lacks.
//
// rim_color comes from a GLOBAL uniform written once per frame by MoodDirector, not per material.
// That is what stops characters from vanishing into the Ossuary's near-black shadows without
// lighting each of them individually.

global uniform vec4 ashfall_rim_color;

uniform vec4 albedo_color : source_color = vec4(0.63, 0.65, 0.70, 1.0);
uniform sampler2D albedo_texture : source_color, filter_linear_mipmap, hint_default_white;
uniform float roughness_value : hint_range(0.0, 1.0) = 0.75;
uniform float metallic_value : hint_range(0.0, 1.0) = 0.0;

// Diffuse quantization. 3 bands is the house look; 2 reads as flat, 5 stops reading as toon.
uniform int band_count : hint_range(2, 6) = 3;
uniform float band_softness : hint_range(0.0, 0.5) = 0.05;

uniform float rim_power : hint_range(0.5, 8.0) = 3.0;
uniform float rim_strength : hint_range(0.0, 2.0) = 0.8;

// 0..1, driven by the hitstop system. Lerps albedo to white on impact.
uniform float hit_flash : hint_range(0.0, 1.0) = 0.0;

// 0..1 death dissolve, with an emissive burn edge.
uniform float dissolve_amount : hint_range(0.0, 1.0) = 0.0;
uniform vec4 dissolve_edge_color : source_color = vec4(1.0, 0.45, 0.12, 1.0);
uniform float dissolve_edge_width : hint_range(0.0, 0.3) = 0.06;
uniform sampler2D dissolve_noise : hint_default_white, filter_linear;

// Emissive pulse while staggered, so a riposte opening is visible at a glance.
uniform float poise_break_glow : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec4 base = texture(albedo_texture, UV) * albedo_color;

	// Dissolve discards before any lighting work, so a dissolving corpse costs less, not more.
	if (dissolve_amount > 0.0) {
		float noise = texture(dissolve_noise, UV * 3.0).r;
		if (noise < dissolve_amount) {
			discard;
		}
		float edge = smoothstep(dissolve_amount, dissolve_amount + dissolve_edge_width, noise);
		EMISSION += dissolve_edge_color.rgb * (1.0 - edge) * 4.0;
	}

	ALBEDO = mix(base.rgb, vec3(1.0), hit_flash);
	ROUGHNESS = roughness_value;
	METALLIC = metallic_value;

	float fresnel = pow(1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0), rim_power);
	EMISSION += ashfall_rim_color.rgb * fresnel * rim_strength;
	EMISSION += base.rgb * poise_break_glow * 1.5;
}

void light() {
	// Quantize N.L into bands, then hand the result back as ordinary diffuse. Leaving specular
	// unquantized is what stops the toon look from reading as flat plastic.
	float n_dot_l = clamp(dot(normalize(NORMAL), normalize(LIGHT)), 0.0, 1.0);
	float steps = float(band_count);
	float lower = floor(n_dot_l * steps) / steps;
	float upper = min(lower + 1.0 / steps, 1.0);
	float within = fract(n_dot_l * steps);
	float banded = mix(lower, upper, smoothstep(0.0, band_softness + 0.001, within) * band_softness);

	DIFFUSE_LIGHT += ALBEDO * LIGHT_COLOR * ATTENUATION * banded;

	float half_dot = clamp(dot(normalize(NORMAL), normalize(LIGHT + VIEW)), 0.0, 1.0);
	float gloss = 1.0 - ROUGHNESS;
	SPECULAR_LIGHT += LIGHT_COLOR * ATTENUATION * pow(half_dot, mix(2.0, 64.0, gloss)) * gloss;
}
