//
//  CameraScannerView.swift
//  Scanana
//
//  Created by Kai Quan Tay on 31/12/26.
//

import SwiftUI

struct CameraScannerView: View {
    @State var docManager: DocumentSegmentFinder
    var namespace: Namespace.ID

    var body: some View {
        ZStack {
            Color.black
                .ignoresSafeArea()

            if docManager.isCameraAuthorized {
                // preview view
                CameraPreviewView(session: docManager.camera.session)
                    .overlay {
                        if let frame = docManager.currentFrame {
                            GeometryReader { geom in
                                // fit the width/height given the raw frame's extent
                                let fitWidth = CGSize(
                                    width: geom.size.width,
                                    height: frame.rawFrame.size.height * (geom.size.width / frame.rawFrame.size.width)
                                )
                                let fitHeight = CGSize(
                                    width: frame.rawFrame.size.width * (geom.size.height / frame.rawFrame.size.height),
                                    height: geom.size.height
                                )
                                let size = if fitWidth.height < geom.size.height { fitWidth } else { fitHeight}

                                NormalizedQuadShape(quad: frame.quad)
                                    .stroke(Color.blue, lineWidth: 3)
                                    .frame(width: size.width, height: size.height)
                                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center) // center the shape
                                    .animation(.interpolatingSpring, value: frame.quad)
                            }

                            if !docManager.isCapturing {
                                Image(uiImage: frame.crop)
                                    .resizable()
                                    .scaledToFit()
                                    .matchedGeometryEffect(id: frame.id, in: namespace)
                                    .frame(width: 200, height: 200)
                                    .onTapGesture {
                                        docManager.capture()
                                    }
                            }
                        }
                    }
                    .overlay(alignment: .top) {
                        ProgressView(value: docManager.autoCaptureState.percentDone)
                            .progressViewStyle(.linear)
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

            NavigationLink {
                CropEditView(docManager: docManager)
                    .navigationTransition(.zoom(sourceID: "pictureStack", in: namespace))
            } label: {
                ZStack {
                    let totalCount = docManager.capturedImages.count
                    ForEach(docManager.capturedImages.enumerated(), id: \.element.id) { (index, frame) in
                        let distFromTop = CGFloat(totalCount - index - 1)

                        Image(uiImage: frame.crop)
                            .resizable()
                            .scaledToFit()
                            .matchedGeometryEffect(id: frame.id, in: namespace)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                            .frame(width: 50, height: 50)
                            .rotationEffect(.degrees(15 * distFromTop))
                            .shadow(radius: 10)
                            .scaleEffect(pow(0.9, distFromTop))
                    }
                }
                .padding(20)
                .matchedTransitionSource(id: "pictureStack", in: namespace)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
