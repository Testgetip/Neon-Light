#version 330
uniform sampler2D InSampler;
out vec4 fragColor;

// Runs on a 1x1 target: finds the average position of the sun's pixels
void main() {
    vec2 sum = vec2(0.0);
    float count = 0.0;
    for (int x = 0; x < 48; x++) {
        for (int y = 0; y < 27; y++) {
            vec2 uv = (vec2(x, y) + 0.5) / vec2(48.0, 27.0);
            vec3 s = texture(InSampler, uv).rgb;
            if (dot(s, vec3(0.299, 0.587, 0.114)) > 0.92 && min(s.r, min(s.g, s.b)) > 0.75) {
                sum += uv;
                count += 1.0;
            }
        }
    }
    vec2 p = count > 0.0 ? sum / count : vec2(0.5);
    // A very large bright area is not the sun
    float found = count > 0.0 && count < 120.0 ? 1.0 : 0.0;
    fragColor = vec4(p, found, 1.0);
}
