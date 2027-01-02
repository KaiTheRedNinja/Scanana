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

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 20) {
                NavigationLink(value: Capture.new()) {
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

                                VStack {
                                    Spacer()

                                    Button {
                                        // TODO: attach export products
                                        print("Exporting!")
                                    } label: {
                                        Image(systemName: "square.and.arrow.up")
                                    }

                                    Spacer()

                                    NavigationLink(value: capture) {
                                        Image(systemName: "plus")
                                    }

                                    Spacer()
                                }
                            }
                        }
                        .clipShape(RoundedRectangle(cornerRadius: 10))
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
        .navigationDestination(for: Capture.self) { capture in
            CameraScannerView(docManager: .init(capture: capture), namespace: namespace, save: capturesManager.updateCapture(to:))
        }
    }
}
