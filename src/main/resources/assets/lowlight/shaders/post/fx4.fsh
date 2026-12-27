#version 330
uniform sampler2D InSampler;
in vec2 texCoord;
out vec4 fragColor;

void main() {
    vec3 c = texture(InSampler, texCoord).rgb;
    c *= 1.0 - smoothstep(0.4, 0.8, distance(texCoord, vec2(0.5))) * 0.3;
    fragColor = vec4(clamp(c, 0.0, 1.0), 1.0);
}
