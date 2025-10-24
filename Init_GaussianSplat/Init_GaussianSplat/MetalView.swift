//
//  MetalView.swift
//  Init_GaussianSplat
//
//  Created by Yuvraj Kadale on 24/10/25.
//

import MetalKit
import SwiftUI

// MARK: - iOS
#if os(iOS)
struct MetalView: UIViewRepresentable {
    func makeUIView(context: Context) -> MTKView { makeMTKView(context: context) }
    func updateUIView(_ uiView: MTKView, context: Context) {}
    func makeCoordinator() -> Coordinator { Coordinator() }
}
#endif

// MARK: - macOS
#if os(macOS)
struct MetalView: NSViewRepresentable {
    func makeNSView(context: Context) -> MTKView { makeMTKView(context: context) }
    func updateNSView(_ nsView: MTKView, context: Context) {}
    func makeCoordinator() -> Coordinator { Coordinator() }
}
#endif

// MARK: - Shared implementation
extension MetalView {
    
    fileprivate func makeMTKView(context: Context) -> MTKView {
        guard let device = MTLCreateSystemDefaultDevice() else {
            fatalError("Metal not supported")
        }

        let view = MTKView()
        view.device = device
        view.colorPixelFormat = .bgra8Unorm
        view.clearColor = MTLClearColor(red: 0.1, green: 0.1, blue: 0.1, alpha: 1)

        let renderer = Renderer(device: device)
        view.delegate = renderer
        context.coordinator.renderer = renderer
        return view
    }

    class Coordinator {
        var renderer: Renderer?
    }
}
