#version 330
uniform sampler2D InSampler;
in vec2 texCoord;
out vec4 fragColor;

void main() {
    vec3 c = texture(InSampler, texCoord).rgb;
    vec2 t = 2.5 / vec2(textureSize(InSampler, 0));
    vec3 glow = vec3(0.0);
    for (int i = 0; i < 8; i++) {
        float a = float(i) * 0.785398;
        vec2 dir = vec2(cos(a), sin(a)) * t;
        glow += max(texture(InSampler, texCoord + dir * 2.0).rgb - 0.62, 0.0);
        glow += max(texture(InSampler, texCoord + dir * 4.0).rgb - 0.62, 0.0);
    }
    c += glow / 16.0 * 3.0;
    c *= 1.06;
    c *= 1.0 - smoothstep(0.4, 0.8, distance(texCoord, vec2(0.5))) * 0.3;
    fragColor = vec4(clamp(c, 0.0, 1.0), 1.0);
}
