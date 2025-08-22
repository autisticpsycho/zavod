shader_type spatial;
render_mode unshaded, cull_back, depth_draw_always;

uniform vec4 belt_color   : source_color = vec4(0.15, 0.15, 0.2, 1.0);
uniform vec4 stripe_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);

uniform float speed = 1.0;
uniform float direction : hint_range(-1.0, 1.0) = 1.0; // +1 ввверх, -1 назад

uniform float stripe_repeat : hint_range(1.0, 20.0) = 5.0;
uniform float stripe_width  : hint_range(0.01, 0.5) = 0.3;
uniform float stripe_offset : hint_range(-1.0, 1.0) = 0.0;
uniform float stripe_scale  : hint_range(0.1, 3.0) = 1.0;

varying vec3 world_pos;
varying vec3 world_normal;
varying vec3 world_tangent;

void vertex() {
    world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
    world_normal = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);

 
    world_tangent = normalize((MODEL_MATRIX * vec4(0.0, 0.0, 1.0, 0.0)).xyz);
}

float stripe_pattern(vec2 uv, vec2 dir) {
    uv /= stripe_scale;

  
    bool vertical = abs(dir.x) > abs(dir.y);

    float stripe = 0.0;
    if (vertical) {
        uv.x += stripe_offset;
        stripe = step(fract(uv.x * stripe_repeat), stripe_width);
    } else {
        uv.y += stripe_offset;
        stripe = step(fract(uv.y * stripe_repeat), stripe_width);
    }
    return stripe;
}

void fragment() {
    // 23
    vec2 dir = normalize(vec2(world_tangent.x, world_tangent.z)) * direction;

    vec2 movement = TIME * speed * dir;

    vec2 uv_x = world_pos.yz + movement;
    vec2 uv_y = world_pos.xz + movement;
    vec2 uv_z = world_pos.xy + movement;

    float sx = stripe_pattern(uv_x, dir);
    float sy = stripe_pattern(uv_y, dir);
    float sz = stripe_pattern(uv_z, dir);

    vec3 blend = abs(world_normal);
    blend /= (blend.x + blend.y + blend.z);

    float stripe = sx * blend.x + sy * blend.y + sz * blend.z;

    vec3 col = mix(belt_color.rgb, stripe_color.rgb, stripe);
    ALBEDO = col;
    ALPHA = belt_color.a;
}
