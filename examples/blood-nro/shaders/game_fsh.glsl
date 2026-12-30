#version 460

layout (location = 0) in vec2 inUV;
layout (location = 0) out vec4 outColor;

layout (binding = 0) uniform sampler2D gameTex;
layout (std140, binding = 0) uniform ShaderParams
{
    vec4 params; // x = time seconds
} u;

void main()
{
    vec2 uv = inUV;
    vec2 centered = uv - vec2(0.5);
    float r2 = dot(centered, centered);

    // Strong radial RGB split: clearly visible colored fringes on ship/HUD edges.
    vec2 split = centered * (0.0030 + 0.0120 * r2);
    vec3 col;
    col.r = texture(gameTex, uv + split).r;
    col.g = texture(gameTex, uv).g;
    col.b = texture(gameTex, uv - split).b;

    // 4-pixel-period scanlines: 1-pixel alternating rows are too fine to resolve on the
    // 720p handheld display, while a 4-row period reads as clear horizontal scanlines.
    float scan = 0.78 + 0.22 * sin(uv.y * 360.0 * 3.14159265);
    col *= scan;

    // Darkened corners.
    col *= max(0.0, 1.0 - r2 * 1.15);

    // Animated neon edge glow (magenta/cyan swap) and a moving horizontal scan bar.
    float t = u.params.x;
    float edge = smoothstep(0.12, 0.48, r2);
    float wave = 0.5 + 0.5 * sin(t * 4.0 + uv.x * 9.0 + uv.y * 13.0);
    vec3 neon = mix(vec3(0.10, 0.55, 0.70), vec3(0.55, 0.15, 0.85), wave);
    col += edge * neon * 0.45;

    float band = fract(uv.y + t * 0.15);
    float d = (band - 0.5) * 10.0;
    float bar = exp(-(d * d));
    col += vec3(0.25, 0.55, 0.75) * bar * 0.35;

    outColor = vec4(col, 1.0);
}
