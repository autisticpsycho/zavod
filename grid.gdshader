shader_type spatial;
render_mode unshaded, cull_back, depth_draw_always;

uniform vec4 light_color : source_color = vec4(0.85, 0.85, 0.85, 1.0);
uniform vec4 dark_color  : source_color = vec4(0.65, 0.65, 0.65, 1.0);
uniform float cell_size = 8.0;
uniform float pulse_speed = 2.0;
uniform float glow_intensity = 0.15;

float hash(vec2 p) {
    return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
    vec2 pos = UV * cell_size;
    vec2 cell_id = floor(pos);

    float checker = mod(cell_id.x + cell_id.y, 2.0);

    vec3 base_col = (checker < 1.0) ? light_color.rgb : dark_color.rgb;

    float rnd = hash(cell_id);

    float flicker = 1.0 + glow_intensity * sin(TIME * pulse_speed + rnd * 6.283);

    vec3 final_color = base_col * flicker;

    ALBEDO = final_color;
    ALPHA = 1.0;
}
