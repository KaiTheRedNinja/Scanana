//
//  CapturesListView.swift
//  Scanana
//
//  Created by Kai Quan Tay on 2/1/27.
//

import SwiftUI

struct CapturesListView: View {
    @State var capturesManager: CapturesManager = .init()
    @Namespace var namespace

    @State private var exportItems: ShareablePayload? = nil

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 20) {
                NavigationLink(value: Destination.edit(Capture.new())) {
                    HStack {
                        Image(systemName: "plus")
                        Spacer()
                        Text("New Scan")
                        Spacer()
                    }
                    .frame(maxWidth: .infinity)
                    .padding(25)
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.center)
                    .font(.largeTitle)
                    .background {
                        RoundedRectangle(cornerRadius: 30)
                            .fill(.clear)
                            .glassEffect(.regular.interactive(), in: RoundedRectangle(cornerRadius: 30))
                    }
                }
                .buttonStyle(.plain)

                ForEach(capturesManager.captureManifests) { manifest in
                    if let capture = capturesManager.captureFor(manifest: manifest) {
                        GroupBox {
                            HStack {
                                NavigationLink(value: Destination.view(capture)) {
                                    VStack(alignment: .leading) {
                                        Text("Created on \(manifest.creationDate.formatted())")
                                        ScrollView(.horizontal, showsIndicators: false) {
                                            HStack(spacing: 10) {
                                                ForEach(capture.frames) { frame in
                                                    Image(uiImage: frame.crop)
                                                        .resizable()
                                                        .scaledToFit()
                                                }
                                            }
                                        }
                                        .frame(height: 50)
                                    }
                                    .foregroundStyle(.primary)
                                }
                                .foregroundStyle(.primary)
                                .buttonStyle(.plain)

                                VStack {
                                    Spacer()

                                    Menu {
                                        Button {
                                            // export as a PDF
                                            guard let representation = capture.exportPDF() else {
                                                print("Could not export PDF")
                                                return
                                            }
                                            exportItems = .init(one: representation)
                                        } label: {
                                            Label("Export as PDF", systemImage: "arrow.down.document")
                                        }

                                        Button {
                                            // export as a series of images
                                            exportItems = .init(items: capture.exportImageArray())
                                        } label: {
                                            Label("Export as ^[\(capture.frames.count) image](inflect: true)", systemImage: "photo.badge.arrow.down")
                                        }
                                    } label: {
                                        Image(systemName: "square.and.arrow.up")
                                    }
                                    .disabled(capture.frames.isEmpty)

                                    Spacer()

                                    NavigationLink(value: Destination.edit(capture)) {
                                        Image(systemName: "plus")
                                    }

                                    Spacer()
                                }
                            }
                        }
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                        .contextMenu {
                            Button("Delete", role: .destructive) {
                                // deletes the capture by removing all of its frames
                                withAnimation {
                                    capturesManager.updateCapture(
                                        to: .init(
                                            manifest: .init(id: capture.id, creationDate: .distantPast, lastSaveDate: .distantPast),
                                            frames: []
                                        )
                                    )
                                }
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, 20)
        }
        .navigationTitle("Your Scans")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            capturesManager.loadManifests()
        }
        .onDisappear {
            capturesManager.saveAll()
        }
        .navigationDestination(for: Destination.self) { destination in
            switch destination {
            case let .edit(capture):
                CameraScannerView(docManager: .init(capture: capture), namespace: namespace, save: capturesManager.updateCapture(to:))
            case let .view(capture):
                CropEditView(docManager: .init(capture: capture), inCropMode: false)
            }
        }
        .sheet(item: $exportItems) { export in
            ActivityView(items: export.items)
        }
    }

    enum Destination: Hashable {
        case edit(Capture)
        case view(Capture)
    }
}
