shader_type canvas_item;
render_mode unshaded, blend_disabled;

uniform sampler2D scene_frame : hint_screen_texture, repeat_disable, filter_linear;
uniform float fringe_px : hint_range(0.0, 2.0, 0.05) = 1.75;
uniform float bleed_px : hint_range(0.0, 4.0, 0.1) = 3.4;
uniform float bleed_mix : hint_range(0.0, 0.6, 0.01) = 0.46;
uniform float grain : hint_range(0.0, 0.08, 0.001) = 0.054;
uniform float scanlines : hint_range(0.0, 0.12, 0.001) = 0.075;
uniform float vignette : hint_range(0.0, 0.3, 0.01) = 0.12;
uniform float color_levels : hint_range(32.0, 255.0, 1.0) = 80.0;
uniform float dither : hint_range(0.0, 1.0, 0.05) = 0.95;

float noise_at(vec2 pixel, float tick) {
    vec3 p = fract(vec3(pixel.xyx) * 0.1031 + fract(tick * 0.127));
    p += dot(p, p.yzx + 33.33);
    return fract((p.x + p.y) * p.z);
}

void fragment() {
    vec2 uv = SCREEN_UV;
    vec2 dx = vec2(SCREEN_PIXEL_SIZE.x, 0.0);
    vec2 radial = uv * 2.0 - 1.0;
    float edge = dot(radial, radial) * 0.5;
    vec2 fringe = dx * fringe_px * (0.3 + edge);
    vec3 color = texture(scene_frame, uv).rgb;
    color.r = texture(scene_frame, uv + fringe).r;
    color.b = texture(scene_frame, uv - fringe).b;
    const vec3 weights = vec3(0.299, 0.587, 0.114);
    vec3 trail = texture(scene_frame, uv - dx * bleed_px).rgb;
    vec3 delta = trail - color;
    color += bleed_mix * (delta - dot(delta, weights));
    float luma = clamp(dot(color, weights), 0.0, 1.0);
    vec2 pixel = floor(FRAGCOORD.xy);
    color *= 1.0 - vignette * edge * edge;
    color *= 1.0 - scanlines * (0.5 + 0.5 * cos(pixel.y * 2.0944));
    color += grain * (noise_at(pixel, floor(TIME * 30.0)) - 0.5) * mix(1.35, 0.35, luma);
    color = floor(clamp(color, 0.0, 1.0) * color_levels + 0.5 + dither * (noise_at(pixel, 0.0) - 0.5)) / color_levels;
    COLOR = vec4(color, 1.0);
}