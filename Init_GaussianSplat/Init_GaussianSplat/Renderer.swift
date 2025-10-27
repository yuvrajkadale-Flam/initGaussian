//
//  Renderer.swift
//  Init_GaussianSplat
//
//  Created by Yuvraj Kadale on 24/10/25.
//

import MetalKit

struct Vertex {
    var position: SIMD3<Float>
    var uv: SIMD2<Float>
}

class Renderer: NSObject, MTKViewDelegate{
    private let device: MTLDevice
    private let commandQueue: MTLCommandQueue
    private var renderPipeline: MTLRenderPipelineState!
    
    private var quadBuffer: MTLBuffer!
    
    init(device: MTLDevice) {
        self.device = device
        self.commandQueue = device.makeCommandQueue()!
        
        super.init()
        setupPipeline()
        createTriangleBuffer()
    }
    
    func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {
    
    }
    
    func draw(in view: MTKView) {
        guard let drawable = view.currentDrawable,
              let renderPassDescriptor = view.currentRenderPassDescriptor,
              let commandBuffer = commandQueue.makeCommandBuffer() else {
            return
        }
        
        let RenderEncoder = commandBuffer.makeRenderCommandEncoder(descriptor: renderPassDescriptor)
        RenderEncoder?.setRenderPipelineState(renderPipeline)
        RenderEncoder?.setVertexBuffer(quadBuffer, offset: 0, index: 0)
        RenderEncoder?.drawPrimitives(type: .triangleStrip, vertexStart: 0, vertexCount: 4)
        
        RenderEncoder?.endEncoding()
        commandBuffer.present(drawable)
        commandBuffer.commit()
    }
    
    private func setupPipeline(){
        guard let library = device.makeDefaultLibrary() else {
            fatalError("Could not create Metal library")
        }
        
        let vertexFunc = library.makeFunction(name: "vertex_main")
        let fragmentFunc = library.makeFunction(name: "fragment_main")
        
        // ---- Define Vertex Descriptor ----
       let vertexDescriptor = MTLVertexDescriptor()
       
       // Position attribute (float3)
       vertexDescriptor.attributes[0].format = .float3
       vertexDescriptor.attributes[0].offset = 0
       vertexDescriptor.attributes[0].bufferIndex = 0
       
       // UV attribute (float2)
       vertexDescriptor.attributes[1].format = .float2
       vertexDescriptor.attributes[1].offset = MemoryLayout<SIMD3<Float>>.stride
       vertexDescriptor.attributes[1].bufferIndex = 0
        
        // Layout for buffer(0)
        vertexDescriptor.layouts[0].stride = MemoryLayout<Vertex>.stride
        vertexDescriptor.layouts[0].stepRate = 1
        vertexDescriptor.layouts[0].stepFunction = .perVertex

        let pipelineDescriptor = MTLRenderPipelineDescriptor()
        pipelineDescriptor.vertexFunction = vertexFunc
        pipelineDescriptor.fragmentFunction = fragmentFunc
        pipelineDescriptor.vertexDescriptor = vertexDescriptor
        pipelineDescriptor.colorAttachments[0].pixelFormat = .bgra8Unorm

        do {
            renderPipeline = try device.makeRenderPipelineState(descriptor: pipelineDescriptor)
        } catch {
            fatalError("Could not create render pipeline: \(error)")
        }
    }
    
    private func createTriangleBuffer(){
        let scale = Float(0.5)
        let quadVertices: [Vertex] = [
            Vertex(position: SIMD3(-1.0,  1.0, 0.0) * scale, uv: SIMD2(0, 1)),
            Vertex(position: SIMD3(-1.0, -1.0, 0.0) * scale, uv: SIMD2(0, 0)),
            Vertex(position: SIMD3( 1.0,  1.0, 0.0) * scale, uv: SIMD2(1, 1)),
            Vertex(position: SIMD3( 1.0, -1.0, 0.0) * scale, uv: SIMD2(1, 0)),
        ]
        
        quadBuffer = device.makeBuffer(
            bytes: quadVertices,
            length: MemoryLayout<Vertex>.stride * quadVertices.count,
            options: []
        )
    }
    
}
