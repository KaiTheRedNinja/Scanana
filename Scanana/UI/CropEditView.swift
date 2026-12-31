//
//  CropEditView.swift
//  Scanana
//
//  Created by Kai Quan Tay on 31/12/26.
//

import SwiftUI
import Vision

struct CropEditView: View {
    @State var docManager: DocumentSegmentFinder = .init()
    var namespace: Namespace.ID

    @State var selectedFrameId: CapturedFrame.ID? = nil

    var body: some View {
        ZStack(alignment: .bottom) {
            if let selectedFrameId, let index = docManager.capturedImages.firstIndex(where: { $0.id == selectedFrameId }) {
                let frame = docManager.capturedImages[index]

                Image(uiImage: frame.rawFrame)
                    .resizable()
                    .scaledToFit()
                    .overlay {
                        EditableNormalizedQuadView(
                            quad: $docManager.capturedImages[index].quad,
                            rawImage: frame.rawFrame,
                            onConfirm: { newQuad in
                                // re-crop the image
                                guard let newFrame = docManager.processIncomingQuad(newQuad: newQuad, image: frame.rawFrame.cgImage!) else { return }
                                docManager.capturedImages[index].crop = newFrame.crop
                            }
                        )
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
                    .ignoresSafeArea()
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack {
                    ForEach(docManager.capturedImages) { frame in
                        Image(uiImage: frame.crop)
                            .resizable()
                            .scaledToFit()
                            .matchedGeometryEffect(id: frame.id, in: namespace)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                            .overlay {
                                if selectedFrameId == frame.id {
                                    RoundedRectangle(cornerRadius: 8).stroke(Color.accentColor, lineWidth: 2)
                                }
                            }
                            .frame(width: 80, height: 80)
                            .id(frame.id)
                    }
                }
                .scrollTargetBehavior(.viewAligned)
            }
            .scrollPosition(id: $selectedFrameId, anchor: .center)
        }
        .onAppear { selectedFrameId = docManager.capturedImages.last?.id }
    }
}

struct EditableNormalizedQuadView: View {
    @Binding var quad: NormalizedQuad
    var rawImage: UIImage
    var onConfirm: (NormalizedQuad) -> Void

    @State var currentDragPosition: CGPoint?

    var body: some View {
        GeometryReader { geom in
            ZStack {
                NormalizedQuadShape(quad: quad)
                    .stroke(Color.blue, lineWidth: 3)

                let paths: [WritableKeyPath<NormalizedQuad, NormalizedPoint>] = [\.topLeft, \.topRight, \.btmLeft, \.btmRight]
                ForEach(paths.enumerated(), id: \.offset) { (_, path) in
                    Circle()
                        .fill(.white)
                        .stroke(Color.blue, lineWidth: 3)
                        .frame(width: 20, height: 20)
                        .position(quad[keyPath: path].flipXY().denormalise(using: .init(origin: .zero, size: geom.size), flipYAxis: false))
                        .gesture(
                            DragGesture(minimumDistance: 0, coordinateSpace: .named("image"))
                                .onChanged { value in
                                    quad[keyPath: path] = value.location.normalise(using: .init(origin: .zero, size: geom.size), flipYAxis: false).flipXY()
                                    currentDragPosition = value.location
                                }
                                .onEnded { value in
                                    quad[keyPath: path] = value.location.normalise(using: .init(origin: .zero, size: geom.size), flipYAxis: false).flipXY()
                                    currentDragPosition = nil
                                    onConfirm(quad)
                                }
                        )
                }

                if let currentDragPosition {
                    Image(uiImage: rawImage)
                        .resizable()
                        .scaledToFit()
                        .scaleEffect(2, anchor: .init(
                            x: currentDragPosition.x / geom.size.width,
                            y: currentDragPosition.y / geom.size.height,
                        ))
                        .overlay {
                            NormalizedQuadShape(quad: quad)
                                .stroke(Color.blue, lineWidth: 3)
                            Circle()
                                .fill(.white)
                                .stroke(Color.blue, lineWidth: 3)
                                .frame(width: 10, height: 10)
                                .position(currentDragPosition)
                        }
                        .mask {
                            Circle()
                                .frame(width: 80, height: 80)
                                .position(currentDragPosition)
                        }
                        .shadow(radius: 10)
                        .offset(y: -100)
                }
            }
        }
        .coordinateSpace(name: "image")
    }
}
