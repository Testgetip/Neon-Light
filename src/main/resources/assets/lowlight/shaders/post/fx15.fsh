#version 330
uniform sampler2D InSampler;
uniform sampler2D SunSampler;
in vec2 texCoord;
out vec4 fragColor;

// Only near-white light counts, so blue sky does not glow
float bright(vec2 uv) {
    vec3 s = texture(InSampler, uv).rgb;
    return smoothstep(0.86, 1.0, min(s.r, min(s.g, s.b)));
}

void main() {
    vec3 c = texture(InSampler, texCoord).rgb;
    vec3 light = vec3(0.0);
    vec2 px = 1.0 / vec2(textureSize(InSampler, 0));
    float g = 0.0, total = 0.0;
    for (int i = 0; i < 24; i++) {
        float r = sqrt((float(i) + 0.5) / 24.0);
        float a = float(i) * 2.39996;
        float w = 1.0 - r * 0.7;
        g += bright(texCoord + vec2(cos(a), sin(a)) * r * 14.0 * px) * w;
        total += w;
    }
    light += vec3(1.0, 0.95, 0.85) * (g / total) * 0.3;
    vec4 sun = texture(SunSampler, vec2(0.5));
    if (sun.b > 0.5) {
        vec2 stepUv = (sun.rg - texCoord) / 40.0;
        float noise = fract(52.9829189 * fract(dot(gl_FragCoord.xy, vec2(0.06711056, 0.00583715))));
        vec2 pos = texCoord + stepUv * noise;
        float ray = 0.0, weight = 1.0;
        for (int i = 0; i < 40; i++) {
            vec3 s = texture(InSampler, pos).rgb;
            float near = 1.0 - smoothstep(0.08, 0.2, distance(pos, sun.rg));
            ray += smoothstep(0.75, 0.95, min(s.r, min(s.g, s.b))) * near * weight;
            pos += stepUv;
            weight *= 0.97;
        }
        light += vec3(1.0, 0.82, 0.5) * min(ray / 8.0, 1.0) * 0.55;
    }
    float luma = dot(c, vec3(0.299, 0.587, 0.114));
    c = mix(vec3(luma), c, 1.1);
    c = mix(c, c * c * (3.0 - 2.0 * c), 0.2);
    c *= vec3(1.02, 1.0, 0.97);
    c = clamp(c, 0.0, 1.0);
    c += light * (1.0 - c);
    c *= 1.0 - smoothstep(0.45, 0.8, distance(texCoord, vec2(0.5))) * 0.2;
    fragColor = vec4(clamp(c, 0.0, 1.0), 1.0);
}
