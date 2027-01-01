//
//  ContentView.swift
//  Scanana
//
//  Created by Kai Quan Tay on 28/12/26.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        NavigationStack {
            CapturesListView()
        }
    }
}

struct CapturesListView: View {
    @State var capturesManager: CapturesManager = .init()
    @Namespace var namespace

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 20) {
                NavigationLink {
                    // creates a new capture
                    CameraScannerView(docManager: .init(capture: .new()), namespace: namespace, save: capturesManager.updateCapture(to:))
                } label: {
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
                        NavigationLink {
                            CameraScannerView(
                                docManager: .init(capture: capture),
                                namespace: namespace,
                                save: capturesManager.updateCapture(to:)
                            )
                        } label: {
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
    }
}

#Preview {
    ContentView()
}
