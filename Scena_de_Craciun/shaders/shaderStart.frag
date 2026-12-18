#version 410 core

in vec3 fNormal;
in vec4 fPosEye;
in vec2 fragTexCoords;
in vec3 fPosWorld;

out vec4 fColor;

uniform bool smoothMode;

//lumina foc
uniform vec3 firePosEye;
uniform float fireIntensity;

// lumina de apus
uniform vec3 lightPosEye;
uniform vec3 lightColor;

//Shadow Mapping
uniform mat4 lightSpaceMatrix;
uniform sampler2D shadowMap;

uniform bool isGlass;
uniform float glassAlpha = 0.3;

// lumina spot (lampa)
uniform vec3 spotPosEye;
uniform vec3 spotDirEye;
uniform vec3 spotColor;
uniform float cutOff;
uniform float outerCutOff;

//lumina stea
uniform vec3 starPosEye;
uniform vec3 starColor;

uniform sampler2D diffuseTexture;
uniform sampler2D specularTexture;

float ambientStrength = 0.4;
float specularStrength = 0.5;
float shininess = 32.0;

float constant = 1.0;
float linear = 0.0045;
float quadratic = 0.0001;

vec3 computeFire(vec3 n) {
    vec3 toLight = firePosEye - fPosEye.xyz;
    float dist = length(toLight);
    vec3 L = toLight / dist;
    float diff = max(dot(n, L), 0.0);
    float att = 1.0 / (1.0 + 0.5 * dist + 1.0 * dist * dist);
    return 3.0 * fireIntensity * diff * att * vec3(1.0, 0.45, 0.1);
}

vec3 computeSpot() {
    vec3 toLight = spotPosEye - fPosEye.xyz;
    float dist = length(toLight);
    vec3 L = toLight / dist;

    float theta = dot(-L, normalize(spotDirEye));
    float cone = clamp((theta - outerCutOff) / (cutOff - outerCutOff), 0.0, 1.0);

    vec3 n = smoothMode ? normalize(fNormal) : normalize(cross(dFdx(fPosEye.xyz), dFdy(fPosEye.xyz)));
    float diff = max(dot(n, L), 0.0);
    float att = 1.0 / (1.0 + 0.5 * dist + 0.9 * dist * dist);

    return 5.0 * diff * cone * att * spotColor;
}

vec3 computeStar() {
    vec3 toLight = starPosEye - fPosEye.xyz;
    float dist = length(toLight);
    vec3 L = toLight / dist;
    vec3 n = smoothMode ? normalize(fNormal) : normalize(cross(dFdx(fPosEye.xyz), dFdy(fPosEye.xyz)));
    float diff = max(dot(n, L), 0.0);
    float att = 1.0 / (1.0 + 0.5 * dist + 0.8 * dist * dist);

    return 10.0 * diff * att * starColor;
}

float computeShadow(vec3 n, vec3 l) {
    vec4 p = lightSpaceMatrix * vec4(fPosWorld, 1.0);
    vec3 c = p.xyz / p.w * 0.5 + 0.5;
    if (c.z > 1.0) return 0.0;

    float bias = max(0.003 * (1.0 - dot(n, l)), 0.0005);
    vec2 texel = 1.0 / vec2(textureSize(shadowMap, 0));
    float shadow = 0.0;
    for (int x = -1; x <= 1; x++)
        for (int y = -1; y <= 1; y++)
            if (c.z - bias > texture(shadowMap, c.xy + vec2(x, y) * texel).r)
                shadow += 1.0;
    return shadow / 9.0;
}

void main()
{
    
    vec3 flatN = normalize(cross(dFdx(fPosEye.xyz), dFdy(fPosEye.xyz)));
    vec3 normalEye = smoothMode ? normalize(fNormal) : flatN;
    vec3 lightVec = lightPosEye - fPosEye.xyz;
    float dist = length(lightVec);
    vec3 lightDirN = normalize(lightPosEye);  
    vec3 viewDirN = normalize(-fPosEye.xyz);

    float att = 1.0;  

    vec3 lc = (length(lightColor) > 0.001) ? lightColor : vec3(1.0);

    vec3 ambient = att * ambientStrength * lc;
    vec3 diffuse = att * max(dot(normalEye, lightDirN), 0.0) * lc;

    vec3 halfVector = normalize(lightDirN + viewDirN);
    float specCoeff = pow(max(dot(normalEye, halfVector), 0.0), shininess);
    vec3 specular = att * specularStrength * specCoeff * lc;

    vec3 texDiffuse = texture(diffuseTexture, fragTexCoords).rgb;
    vec3 texSpecular = texture(specularTexture, fragTexCoords).rgb;

    // fara textura => culoare de rezerva
    if (length(texDiffuse) < 0.001) {
        texDiffuse = vec3(0.78, 0.68, 0.55);
    }
    if (length(texSpecular) < 0.001) {
        texSpecular = vec3(0.35);
    }

    float lit = isGlass ? 1.0 : 1.0 - computeShadow(normalEye, lightDirN);
    vec3 color = (ambient + lit * diffuse) * texDiffuse + lit * specular * texSpecular;
    color += computeSpot() * texDiffuse;
    color += computeStar() * texDiffuse;
    color += computeFire(normalEye) * texDiffuse;
    color = pow(color, vec3(1.0 / 2.2));

    fColor = vec4(color, isGlass ? glassAlpha : 1.0);
}