shader_type spatial;
render_mode unshaded, cull_back, depth_draw_always;

uniform vec4 grid_color : source_color = vec4(0.0, 0.0, 0.0, 0.4); 
uniform vec4 glow_color : source_color = vec4(1.0, 1.0, 1.0, 1.0); 
uniform float cell_size = 4.0;
uniform float line_width = 0.03;
uniform float blur = 0.05;
uniform float glow_intensity : hint_range(0.0, 10.0) = 5.0;
uniform float glow_size : hint_range(0.0, 1.0) = 0.5;
uniform float pulse_speed : hint_range(0.0, 10.0) = 1.5;

float hash(vec2 p) {
    return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
    vec2 pos = UV * cell_size;

    float fx = fract(pos.x);
    float fy = fract(pos.y);

    float dist_x = min(fx, 1.0 - fx);
    float dist_y = min(fy, 1.0 - fy);
    float dist = min(dist_x, dist_y);

    float line = 1.0 - smoothstep(line_width, line_width + blur, dist);
    float glow_line = 1.0 - smoothstep(line_width, line_width + glow_size, dist);

    vec2 cell_id = floor(pos);

    float rnd = hash(cell_id);

    float flicker = 0.5 + 0.5 * sin(TIME * pulse_speed + rnd * 10.0);

    glow_line *= flicker;

    vec3 base_col = grid_color.rgb * line;
    vec3 glow_col = glow_color.rgb * glow_line * glow_intensity;

    vec3 final_color = base_col + glow_col;
    float final_alpha = max(grid_color.a * line, glow_color.a * glow_line);

    ALBEDO = final_color;
    ALPHA = final_alpha;
}
