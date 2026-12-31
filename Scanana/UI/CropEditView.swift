//
//  CropEditView.swift
//  Scanana
//
//  Created by Kai Quan Tay on 31/12/26.
//

import SwiftUI

struct CropEditView: View {
    @State var docManager: DocumentSegmentFinder = .init()
    var namespace: Namespace.ID

    @State var selectedFrameId: CapturedFrame.ID? = nil

    var body: some View {
        VStack {
            if let selectedFrameId, let frame = docManager.capturedImages.first(where: { $0.id == selectedFrameId }) {
                Image(uiImage: frame.rawFrame)
                    .resizable()
                    .scaledToFit()
                    .overlay {
                        NormalizedQuadShape(quad: frame.quad)
                            .stroke(Color.blue, lineWidth: 3)
                    }
            }

            Spacer()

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
                        .frame(width: 50, height: 50)
                        .onTapGesture {
                            selectedFrameId = frame.id
                        }
                }
            }
            .scrollTargetBehavior(.viewAligned)
        }
        .onAppear { selectedFrameId = docManager.capturedImages.last?.id }
    }
}
