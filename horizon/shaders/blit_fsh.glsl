#version 460

layout (location = 0) in vec2 inUV;
layout (location = 0) out vec4 outColor;

layout (binding = 0) uniform sampler2D blitTex;

void main()
{
    outColor = vec4(texture(blitTex, inUV).rgb, 1.0);
}
