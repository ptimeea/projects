#version 410 core
out vec4 fColor;

void main() {
    float d = length(gl_PointCoord - vec2(0.5));
    if (d > 0.5) discard;
    fColor = vec4(1.0, 1.0, 1.0, 0.9 * (1.0 - smoothstep(0.3, 0.5, d)));
}