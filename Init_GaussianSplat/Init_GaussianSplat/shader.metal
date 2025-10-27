//
//  shader.metal
//  Init_GaussianSplat
//
//  Created by Yuvraj Kadale on 24/10/25.
//

#include <metal_stdlib>
using namespace metal;

struct VertexIn {
    float3 position [[attribute(0)]];
    float2 uv [[attribute(1)]];
};

struct VertexOut {
    float4 position [[position]];
    float2 uv;
};

vertex VertexOut vertex_main(const device VertexIn* vertices [[buffer(0)]], uint vid [[vertex_id]]) {
    VertexOut out;
    out.position = float4(vertices[vid].position, 1.0);
    out.uv = vertices[vid].uv;
    return out;
}

fragment float4 fragment_main(VertexOut in [[stage_in]]) {
    // Map UV [0,1] → NDC [-1,1]
    float2 p = in.uv * 2.0 - 1.0;
    
    // Gaussian parameters
    float sigma = 0.2;
    float gaussian = exp(-0.5 * dot(p, p) / (sigma * sigma));
    
    float3 color = float3(1.0, 0.8, 0.2);
    return float4(color * gaussian, 1.0);
}
