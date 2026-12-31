//
//  PhotosPagnationTest.swift
//  Scanana
//
//  Created by Kai Quan Tay on 31/12/26.
//

import SwiftUI

struct PhotosPagnationTest: View {
    struct Page: Identifiable {
        var id: UUID = .init()
        var color: Color
    }

    @State var pages: [Page] = [
        .init(color: .red),
        .init(color: .orange),
        .init(color: .yellow),
        .init(color: .green),
        .init(color: .mint),
        .init(color: .teal),
        .init(color: .cyan),
        .init(color: .blue),
        .init(color: .indigo),
        .init(color: .purple),
        .init(color: .pink),
        .init(color: .brown),
        .init(color: .black),
    ]

    @State var selectedFrameId: Page.ID? = nil

    @State var offset: CGFloat = 0
    @State var oldOffset: CGFloat = 0

    var body: some View {
        VStack {
            if let selectedFrameId, let index = pages.firstIndex(where: { $0.id == selectedFrameId }) {
                let page = pages[index]

                page.color
                    .aspectRatio(0.8, contentMode: .fit)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
                    .ignoresSafeArea()
            }

            Spacer()

            ZStack {
                ForEach(pages.enumerated(), id: \.element.id) { (index, page) in
                    page.color
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                        .overlay {
                            if selectedFrameId == page.id {
                                RoundedRectangle(cornerRadius: 8).stroke(Color.accentColor, lineWidth: 2)
                            }
                        }
                        .frame(width: 80, height: 80)
                        .tag(page.id)
                        .onTapGesture {
                            selectedFrameId = page.id
                            updateOffsetForSelectionChange()
                        }
                        .offset(x: CGFloat(pages.count - index - 1) * -80 + offset)
                }
            }
            .frame(maxWidth: .infinity, alignment: .center)
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        withAnimation(.interactiveSpring) {
                            offset = oldOffset + value.translation.width
                        }
                        let indexOfCenterItem = (pages.count - Int((offset / 80).rounded(.toNearestOrEven)) - 1).clamped(min: 0, max: pages.count-1)
                        selectedFrameId = pages[indexOfCenterItem].id
                    }
                    .onEnded { value in
                        withAnimation(.interactiveSpring) {
                            // round offset to nearest 80
                            let predictedEndOffset = offset + (value.predictedEndLocation.x - value.location.x)
                            offset = (predictedEndOffset / 80.0).rounded(.toNearestOrEven).clamped(min: 0, max: CGFloat(pages.count-1)) * 80
                            oldOffset = offset
                        }
                        let indexOfCenterItem = max(0, min(pages.count - Int((offset / 80).rounded(.toNearestOrEven)) - 1, pages.count-1))
                        selectedFrameId = pages[indexOfCenterItem].id
                    }
            )
        }
        .onAppear { selectedFrameId = pages.last?.id }
        .sensoryFeedback(.selection, trigger: selectedFrameId)
    }

    func updateOffsetForSelectionChange() {
        guard let selectedFrameId, let index = pages.firstIndex(where: { $0.id == selectedFrameId }) else { return }
        withAnimation(.default) {
            offset = CGFloat(pages.count - index - 1) * 80
            oldOffset = offset
        }
    }
}

extension Comparable {
    func clamped(min: Self, max: Self) -> Self {
        if self < min { return min }
        else if self > max { return max }
        return self
    }
}
