//
//  ContentView.swift
//  Scanana
//
//  Created by Kai Quan Tay on 28/12/26.
//

import SwiftUI

struct ContentView: View {
    @State var docManager: DocumentSegmentFinder = .init()

    var body: some View {
        ZStack {
            Color.black

            if docManager.isCameraAuthorized {
                // preview view
                CameraPreviewView(session: docManager.camera.session)
                    .overlay {
                        if let quad = docManager.currentQuad {
                            NormalizedQuadShape(quad: quad)
                                .stroke(Color.blue, lineWidth: 3)
                        }
                        if let crop = docManager.currentCrop {
                            Image(uiImage: crop)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 200, height: 200)
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .onAppear {
                        docManager.camera.startSession()
                    }
                    .onDisappear {
                        docManager.camera.stopSession()
                    }
            } else {
                // Denied Permissions Screen
                VStack(spacing: 20) {
                    Image(systemName: "camera.slash")
                        .font(.system(size: 50))
                        .foregroundColor(.gray)
                    Text("No camera access")
                        .font(.title3)
                        .foregroundColor(.white)
                    Text("Please enable access in Settings.")
                        .foregroundColor(.gray)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    ContentView()
}
