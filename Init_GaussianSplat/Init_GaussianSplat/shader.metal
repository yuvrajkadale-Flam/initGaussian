//
//  shader.metal
//  Init_GaussianSplat
//
//  Created by Yuvraj Kadale on 24/10/25.
//

#include <metal_stdlib>
using namespace metal;

vertex float4 vertex_main(const device float3* vertices [[buffer(0)]], uint vid [[vertex_id]]) {
    return float4(vertices[vid], 1);
}

fragment float4 fragment_main() {
    return float4(0,0,1,1); 
}
