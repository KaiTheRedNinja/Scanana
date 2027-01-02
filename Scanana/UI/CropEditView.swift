//
//  CropEditView.swift
//  Scanana
//
//  Created by Kai Quan Tay on 31/12/26.
//

import SwiftUI
import Vision

/// The width between the centers of pages
let captureSpacing: CGFloat = 60
/// The width of a single page
let captureWidth: CGFloat = 50
/// The height of a single page
let captureHeight: CGFloat = 50

struct CropEditView: View {
    @State var docManager: DocumentSegmentFinder

    @State var selectedFrameId: CapturedFrame.ID? = nil
    @State var inCropMode: Bool = true

    @State var offset: CGFloat = 0
    @State var oldOffset: CGFloat = 0

    @State private var exportItems: ShareablePayload? = nil

    private var pages: [CapturedFrame] {
        get { docManager.capture.frames }
        // we use this instead of set because its more efficient and saves a copy of potentially
        // megabytes worth of UIImages
        _modify { yield &docManager.capture.frames }
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            if let selectedFrameId, let index = pages.firstIndex(where: { $0.id == selectedFrameId }) {
                let frame = pages[index]

                if inCropMode {
                    Image(uiImage: frame.rawFrame)
                        .resizable()
                        .scaledToFit()
                        .overlay {
                            EditableNormalizedQuadView(
                                quad: $docManager.capture.frames[index].quad,
                                rawImage: frame.rawFrame,
                                onConfirm: { newQuad in
                                    // re-crop the image
                                    guard let newFrame = docManager.processIncomingQuad(newQuad: newQuad, image: frame.rawFrame.cgImage!) else { return }
                                    docManager.capture.frames[index].crop = newFrame.crop
                                }
                            )
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
                        .ignoresSafeArea()
                } else {
                    Image(uiImage: frame.crop)
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
                        .ignoresSafeArea()
                }
            } else {
                Color.clear
            }

            ZStack {
                ForEach(pages.enumerated(), id: \.element.id) { (index, frame) in
                    let xOffset = CGFloat(pages.count - index - 1) * -captureSpacing + offset

                    Image(uiImage: frame.crop)
                        .resizable()
                        .scaledToFit()
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                        .overlay {
                            if selectedFrameId == frame.id {
                                RoundedRectangle(cornerRadius: 8).stroke(Color.accentColor, lineWidth: 2)
                            }
                        }
                        .contextMenu {
                            Button("Delete", role: .destructive) {
                                delete(frameId: frame.id)
                            }
                        }
                        .shadow(radius: selectedFrameId == frame.id ? 10 : 0)
                        .scaleEffect(selectedFrameId == frame.id ? 1.1 : 1, anchor: .center)
                        .frame(width: captureWidth, height: captureHeight)
                        .tag(frame.id)
                        .onTapGesture {
                            selectedFrameId = frame.id
                            updateOffsetForSelectionChange()
                        }
                        .offset(x: xOffset)
                }
            }
            .frame(maxWidth: .infinity, alignment: .center)
            .padding(.vertical, 20)
            .background {
                Rectangle()
                    .fill(.regularMaterial)
                    .ignoresSafeArea(edges: .bottom)
            }
            .overlay(alignment: .top) {
                VStack { Divider() }
            }
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        withAnimation(.interactiveSpring) {
                            offset = oldOffset + value.translation.width
                            let indexOfCenterItem = (pages.count - Int((offset / captureSpacing).rounded(.toNearestOrEven)) - 1).clamped(min: 0, max: pages.count-1)
                            selectedFrameId = pages[indexOfCenterItem].id
                        }
                    }
                    .onEnded { value in
                        withAnimation(.interactiveSpring) {
                            let predictedEndOffset = offset + (value.predictedEndLocation.x - value.location.x)
                            offset = (predictedEndOffset / captureSpacing).rounded(.toNearestOrEven).clamped(min: 0, max: CGFloat(pages.count-1)) * captureSpacing
                            oldOffset = offset
                            let indexOfCenterItem = (pages.count - Int((offset / captureSpacing).rounded(.toNearestOrEven)) - 1).clamped(min: 0, max: pages.count-1)
                            selectedFrameId = pages[indexOfCenterItem].id
                        }
                    }
            )
        }
        .onAppear { selectedFrameId = docManager.capture.frames.last?.id }
        .sensoryFeedback(.selection, trigger: selectedFrameId)
        .toolbar {
            Button {
                inCropMode.toggle()
            } label: {
                Image(systemName: "crop")
            }
            .glassEffect(.regular.tint(inCropMode ? Color.accentColor : nil), in: .circle)

            Button(role: .destructive) {
                // delete the item
                if let selectedFrameId {
                    delete(frameId: selectedFrameId)
                }
            } label: {
                Image(systemName: "trash")
            }
            .disabled(selectedFrameId == nil)

            if let selectedFrameId {
                Menu {
                    Button {
                        // export as a PDF
                        guard let representation = docManager.capture.exportPDF() else {
                            print("Could not export PDF")
                            return
                        }
                        exportItems = .init(one: representation)
                    } label: {
                        Label("Export all as PDF", systemImage: "arrow.down.document")
                    }

                    Button {
                        // export as a series of images
                        exportItems = .init(items: docManager.capture.exportImageArray())
                    } label: {
                        Label("Export all as ^[\(docManager.capture.frames.count) image](inflect: true)", systemImage: "photo.on.rectangle")
                    }

                    Button {
                        // export as a series of images
                        exportItems = .init(items: docManager.capture.exportImageArray(filter: { $0.id == selectedFrameId }))
                    } label: {
                        Label("Export just this picture", systemImage: "photo")
                    }
                } label: {
                    Image(systemName: "square.and.arrow.up")
                }
                .disabled(docManager.capture.frames.isEmpty)
            }
        }
        .sheet(item: $exportItems) { export in
            ActivityView(items: export.items)
        }
    }

    func updateOffsetForSelectionChange() {
        guard let selectedFrameId, let index = pages.firstIndex(where: { $0.id == selectedFrameId }) else { return }
        withAnimation(.default) {
            offset = CGFloat(pages.count - index - 1) * captureSpacing
            oldOffset = offset
        }
    }

    func delete(frameId: CapturedFrame.ID) {
        guard let index = pages.firstIndex(where: { $0.id == frameId }) else { return }
        withAnimation {
            // remove the item in question
            docManager.capture.frames.remove(at: index)

            // if the item in question was the selected frame, we move it
            if selectedFrameId == frameId {
                if index-1 > 0 { selectedFrameId = pages[index-1].id }
                else if index+1 < pages.count { selectedFrameId = pages[index+1].id }
                else { selectedFrameId = pages.last?.id }
            }

            // update the current offset to account for any movement
            updateOffsetForSelectionChange()
        }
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
