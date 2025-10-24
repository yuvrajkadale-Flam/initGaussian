//
//  Renderer.swift
//  Init_GaussianSplat
//
//  Created by Yuvraj Kadale on 24/10/25.
//

import MetalKit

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

        let pipelineDescriptor = MTLRenderPipelineDescriptor()
        pipelineDescriptor.vertexFunction = vertexFunc
        pipelineDescriptor.fragmentFunction = fragmentFunc
        pipelineDescriptor.colorAttachments[0].pixelFormat = .bgra8Unorm

        do {
            renderPipeline = try device.makeRenderPipelineState(descriptor: pipelineDescriptor)
        } catch {
            fatalError("Could not create render pipeline: \(error)")
        }
    }
    
    private func createTriangleBuffer(){
        let scale = Float(0.5)
        let quadStripVertices: [SIMD3<Float>] = [
            SIMD3(-1.0,  1.0, 0.0) * scale, // top-left
            SIMD3(-1.0, -1.0, 0.0) * scale, // bottom-left
            SIMD3( 1.0,  1.0, 0.0) * scale, // top-right
            SIMD3( 1.0, -1.0, 0.0) * scale,  // bottom-right
        ]
        
            quadBuffer = device.makeBuffer(
            bytes: quadStripVertices,
            length: MemoryLayout<SIMD3<Float>>.stride * quadStripVertices.count,
            options: []
        )
        
    }
    
}
