#version 410 core
layout(location = 0) in vec4 vData;

uniform mat4 view;
uniform mat4 projection;
out float age;

void main() {
    age = vData.w;
    vec4 posEye = view * vec4(vData.xyz, 1.0);
    gl_Position = projection * posEye;
    gl_PointSize = clamp(mix(50.0, 15.0, age) / max(-posEye.z, 0.1), 1.0, 64.0);
}