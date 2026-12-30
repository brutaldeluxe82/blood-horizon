#version 460

layout (location = 0) out vec2 outUV;

void main()
{
    vec2 pos = vec2(
        (gl_VertexID == 1) ? 3.0 : -1.0,
        (gl_VertexID == 2) ? 3.0 : -1.0
    );
    gl_Position = vec4(pos, 0.0, 1.0);
    // deko3d defaults to Y-up clip space and top-to-bottom image rows: flip V so the
    // shadow buffer's row 0 (top) lands at the top of the screen.
    outUV = vec2(pos.x * 0.5 + 0.5, 0.5 - pos.y * 0.5);
}
