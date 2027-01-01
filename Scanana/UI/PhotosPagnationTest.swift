//
//  PhotosPagnationTest.swift
//  Scanana
//
//  Created by Kai Quan Tay on 31/12/26.
//

import SwiftUI

/*

/// The width between the centers of pages
private let pageSpacing: CGFloat = 60
/// The width of a single page
private let pageWidth: CGFloat = 50
/// The height of a single page
private let pageHeight: CGFloat = 50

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
        ZStack(alignment: .bottom) {
            if let selectedFrameId, let index = pages.firstIndex(where: { $0.id == selectedFrameId }) {
                let page = pages[index]

                page.color
                    .aspectRatio(0.8, contentMode: .fit)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
                    .ignoresSafeArea()
            } else {
                Color.clear
            }

            ZStack {
                ForEach(pages.enumerated(), id: \.element.id) { (index, page) in
                    let xOffset = CGFloat(pages.count - index - 1) * -pageSpacing + offset

                    page.color
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                        .overlay {
                            if selectedFrameId == page.id {
                                RoundedRectangle(cornerRadius: 8).stroke(Color.accentColor, lineWidth: 2)
                            }
                        }
                        .contextMenu {
                            Button("Delete", role: .destructive) {
                                withAnimation {
                                    pages.remove(at: index)
                                    if selectedFrameId == page.id {
                                        if index-1 > 0 { selectedFrameId = pages[index-1].id }
                                        else if index+1 < pages.count { selectedFrameId = pages[index+1].id }
                                        else { selectedFrameId = pages.last?.id }
                                    }

                                    updateOffsetForSelectionChange()
                                }
                            }
                        }
                        .shadow(radius: selectedFrameId == page.id ? 10 : 0)
                        .scaleEffect(selectedFrameId == page.id ? 1.1 : 1, anchor: .center)
                        .frame(width: pageWidth, height: pageHeight)
                        .tag(page.id)
                        .onTapGesture {
                            selectedFrameId = page.id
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
                            let indexOfCenterItem = (pages.count - Int((offset / pageSpacing).rounded(.toNearestOrEven)) - 1).clamped(min: 0, max: pages.count-1)
                            selectedFrameId = pages[indexOfCenterItem].id
                        }
                    }
                    .onEnded { value in
                        withAnimation(.interactiveSpring) {
                            let predictedEndOffset = offset + (value.predictedEndLocation.x - value.location.x)
                            offset = (predictedEndOffset / pageSpacing).rounded(.toNearestOrEven).clamped(min: 0, max: CGFloat(pages.count-1)) * pageSpacing
                            oldOffset = offset
                            let indexOfCenterItem = (pages.count - Int((offset / pageSpacing).rounded(.toNearestOrEven)) - 1).clamped(min: 0, max: pages.count-1)
                            selectedFrameId = pages[indexOfCenterItem].id
                        }
                    }
            )
        }
        .onAppear { selectedFrameId = pages.last?.id }
        .sensoryFeedback(.selection, trigger: selectedFrameId)
    }

    func updateOffsetForSelectionChange() {
        guard let selectedFrameId, let index = pages.firstIndex(where: { $0.id == selectedFrameId }) else { return }
        withAnimation(.default) {
            offset = CGFloat(pages.count - index - 1) * pageSpacing
            oldOffset = offset
        }
    }
}
 */

extension Comparable {
    func clamped(min: Self, max: Self) -> Self {
        if self < min { return min }
        else if self > max { return max }
        return self
    }
}
