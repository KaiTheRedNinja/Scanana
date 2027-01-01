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

    @State var exportItems: ShareablePayload? = nil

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

                    if docManager.capturedImages.isEmpty {
                        Image(systemName: "rectangle.dashed")
                            .resizable()
                            .scaledToFit()
                            .foregroundStyle(.gray)
                            .frame(width: 50, height: 50)
                            .rotationEffect(.degrees(90))
                            .shadow(radius: 10)
                    }
                }
                .overlay(alignment: .bottomTrailing) {
                    if !docManager.capturedImages.isEmpty {
                        let circleContent = docManager.capturedImages.count <= 50 ? String(docManager.capturedImages.count) : "ellipsis"
                        Image(systemName: "\(circleContent).circle.fill")
                            .resizable()
                            .scaledToFit()
                            .foregroundStyle(Color(white: 0.2))
                            .background {
                                Circle().fill(Color.white)
                            }
                            .frame(width: 20, height: 20)
                            .shadow(radius: 10)
                    }
                }
                .padding(20)
                .matchedTransitionSource(id: "pictureStack", in: namespace)
            }
            .contextMenu {
                Button("Clear All", role: .destructive) {
                    withAnimation {
                        docManager.capturedImages = []
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .toolbar {
            ToolbarItemGroup {
                Button {
                    // export as a PDF
                    guard let representation = docManager.exportPDF().dataRepresentation() else {
                        print("Could not export PDF")
                        return
                    }
                    exportItems = .init(one: representation)
                } label: {
                    Image(systemName: "arrow.down.document")
                }
                .disabled(docManager.capturedImages.isEmpty)

                Button {
                    // export as a series of images
                    exportItems = .init(items: docManager.exportImageArray())
                } label: {
                    Image(systemName: "photo.badge.arrow.down")
                }
                .disabled(docManager.capturedImages.isEmpty)
            }
        }
        .sheet(item: $exportItems) { export in
            ActivityView(items: export.items)
        }
    }
}

struct ShareablePayload: Identifiable {
    let id = UUID()
    let items: [Any]

    init(items: [Any]) {
        self.items = items
    }

    init(one: Any) {
        self.items = [one]
    }
}

struct ActivityView: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {
    }
}
