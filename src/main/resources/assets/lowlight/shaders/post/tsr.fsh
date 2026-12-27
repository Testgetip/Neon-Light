#version 330
// TSR resolve pass. Not hooked into the renderer yet.
uniform sampler2D CurrentSampler;   // low-res jittered color
uniform sampler2D DepthSampler;     // low-res depth
uniform sampler2D HistorySampler;   // previous full-res output

layout(std140) uniform TsrInfo {
    mat4 InvViewProj;   // current frame, unjittered
    mat4 PrevViewProj;  // previous frame, unjittered, includes camera movement
    vec2 Jitter;        // UV offset of this frame
    float HistoryWeight;
};

in vec2 texCoord;
out vec4 fragColor;

void main() {
    vec2 uv = texCoord + Jitter;
    vec3 current = texture(CurrentSampler, uv).rgb;

    // Where was this pixel last frame? (camera motion only)
    float depth = texture(DepthSampler, uv).r;
    vec4 world = InvViewProj * vec4(vec3(texCoord, depth) * 2.0 - 1.0, 1.0);
    world /= world.w;
    vec4 prev = PrevViewProj * world;
    vec2 prevUv = prev.xy / prev.w * 0.5 + 0.5;

    // Clamp history to nearby colors to limit ghosting
    vec2 texel = 1.0 / vec2(textureSize(CurrentSampler, 0));
    vec3 lo = current, hi = current;
    for (int x = -1; x <= 1; x++) {
        for (int y = -1; y <= 1; y++) {
            vec3 c = texture(CurrentSampler, uv + vec2(x, y) * texel).rgb;
            lo = min(lo, c);
            hi = max(hi, c);
        }
    }
    vec3 history = clamp(texture(HistorySampler, prevUv).rgb, lo, hi);

    bool offScreen = prev.w <= 0.0 || any(lessThan(prevUv, vec2(0.0))) || any(greaterThan(prevUv, vec2(1.0)));
    fragColor = vec4(mix(current, history, offScreen ? 0.0 : HistoryWeight), 1.0);
}
