//
//  ContentView.swift
//  Scanana
//
//  Created by Kai Quan Tay on 28/12/26.
//

import SwiftUI

struct ContentView: View {
//    @State var cameraManager: CameraManager = .init()

    var body: some View {
//        ZStack {
//            Color.black
//
//            if cameraManager.isCameraAuthorized {
//                // preview view
//                CameraPreviewView(session: cameraManager.session)
//                    .frame(maxWidth: .infinity, maxHeight: .infinity)
//                    .onAppear {
//                        cameraManager.startSession()
//                    }
//                    .onDisappear {
//                        cameraManager.stopSession()
//                    }
//            } else {
//                // Denied Permissions Screen
//                VStack(spacing: 20) {
//                    Image(systemName: "camera.slash")
//                        .font(.system(size: 50))
//                        .foregroundColor(.gray)
//                    Text("No camera access")
//                        .font(.title3)
//                        .foregroundColor(.white)
//                    Text("Please enable access in Settings.")
//                        .foregroundColor(.gray)
//                }
//            }
//        }
//        .frame(maxWidth: .infinity, maxHeight: .infinity)
        DocumentScannerView { scan in
            print("Successful scan: \(scan)")
        } onFailOrCancel: { error in
            if let error {
                print("Failed to scan: \(error)")
            } else {
                print("User cancelled")
            }
        }
    }
}

#Preview {
    ContentView()
}
