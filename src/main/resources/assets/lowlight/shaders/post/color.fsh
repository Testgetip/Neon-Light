#version 330
uniform sampler2D InSampler;
in vec2 texCoord;
out vec4 fragColor;

void main() {
    vec3 c = texture(InSampler, texCoord).rgb;
    float luma = dot(c, vec3(0.299, 0.587, 0.114));
    c = mix(vec3(luma), c, 1.2);              // saturation
    c = (c - 0.5) * 1.12 + 0.5;               // contrast
    c *= vec3(1.07, 1.01, 0.92);              // warmth
    float d = distance(texCoord, vec2(0.5));
    c *= 1.0 - smoothstep(0.4, 0.8, d) * 0.3; // vignette
    fragColor = vec4(clamp(c, 0.0, 1.0), 1.0);
}
