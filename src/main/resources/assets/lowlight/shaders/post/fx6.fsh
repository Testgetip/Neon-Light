#version 330
uniform sampler2D InSampler;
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
    float luma = dot(c, vec3(0.299, 0.587, 0.114));
    c = mix(vec3(luma), c, 1.1);
    c = mix(c, c * c * (3.0 - 2.0 * c), 0.2);
    c *= vec3(1.02, 1.0, 0.97);
    c = clamp(c, 0.0, 1.0);
    c += light * (1.0 - c);
    c *= 1.0 - smoothstep(0.45, 0.8, distance(texCoord, vec2(0.5))) * 0.2;
    fragColor = vec4(clamp(c, 0.0, 1.0), 1.0);
}
