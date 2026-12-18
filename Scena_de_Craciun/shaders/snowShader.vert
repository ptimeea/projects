#version 410 core

layout(location = 0) in vec3 vPosition;

uniform mat4 view;
uniform mat4 projection;

void main()
{
    vec4 posEye = view * vec4(vPosition, 1.0);
    gl_Position = projection * posEye;
    gl_PointSize = clamp(100.0 / max(-posEye.z, 0.1), 1.0, 12.0);
}