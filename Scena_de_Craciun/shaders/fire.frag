#version 410 core
in float age;
out vec4 fColor;

void main() {
    float d = length(gl_PointCoord - vec2(0.5));
    if (d > 0.5) discard;
    float soft = 1.0 - smoothstep(0.0, 0.5, d);
    vec3 col = mix(vec3(1.0, 0.9, 0.3), vec3(1.0, 0.25, 0.0), age);   // galben -> rosu
    fColor = vec4(col, 0.6 * soft * (1.0 - age));
}