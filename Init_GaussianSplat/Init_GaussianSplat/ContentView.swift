//
//  ContentView.swift
//  Init_GaussianSplat
//
//  Created by Yuvraj Kadale on 24/10/25.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        MetalView()
            .frame(width: 512, height: 512 )
    }
}

#Preview {
    ContentView()
}
