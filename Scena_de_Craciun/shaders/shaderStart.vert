#version 410 core

layout(location = 0) in vec3 vPosition;
layout(location = 1) in vec3 vNormal;
layout(location = 2) in vec2 vTexCoords;

out vec3 fNormal;
out vec4 fPosEye;
out vec2 fragTexCoords;
out vec3 fPosWorld;

uniform mat4 model;
uniform mat4 view;
uniform mat4 projection;

void main()
{
    fPosEye = view * model * vec4(vPosition, 1.0f);
    fNormal = normalize(mat3(transpose(inverse(view * model))) * vNormal);
    fragTexCoords = vTexCoords;
    fPosWorld = vec3(model * vec4(vPosition, 1.0));
    gl_Position = projection * fPosEye;
}