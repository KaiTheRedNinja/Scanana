//
//  DocumentSegmentFinder.swift
//  Scanana
//
//  Created by Kai Quan Tay on 29/12/26.
//

import Vision
import SwiftUI
import Collections

@Observable
class DocumentSegmentFinder: CameraManagerDelegate {
    var camera: CameraManager!
    var isCameraAuthorized: Bool

    private var segmentationTask: Task<Void, Never>?
    var currentQuad: NormalizedQuad?
    var priorQuads: Deque<NormalizedQuad> = []

    init() {
        self.camera = nil
        self.isCameraAuthorized = false

        self.camera = CameraManager(delegate: self)
    }

    func cameraAuthorizationChanged(authorized: Bool) { isCameraAuthorized = authorized }

    func frameWasCaptured(_ image: CGImage) {
        guard segmentationTask?.isCancelled != false else { return } // must not be running a task right now
        segmentationTask = Task {
            defer { self.segmentationTask = nil }
            let request = DetectDocumentSegmentationRequest()
            do {
                let result = try await request.perform(on: image)
                guard let result else {
                    currentQuad = nil
                    return
                }
                processIncomingQuad(newQuad: .init(
                    topLeft: result.topLeft,
                    topRight: result.topRight,
                    btmLeft: result.bottomLeft,
                    btmRight: result.bottomRight
                ))
            } catch {
                print("Error getting quads: \(error)")
            }
        }
    }

    func processIncomingQuad(newQuad: NormalizedQuad) {
        priorQuads.append(newQuad)
        let excess = priorQuads.count - 20
        if excess > 0 {
            priorQuads.removeFirst(excess)
        }
        currentQuad = priorQuads
            .reduce(NormalizedQuad.zero, +)
            .scaled(by: 1 / CGFloat(priorQuads.count))
    }
}

extension NormalizedPoint: @retroactive AdditiveArithmetic {
    public static func + (lhs: NormalizedPoint, rhs: NormalizedPoint) -> NormalizedPoint {
        .init(x: lhs.x + rhs.x, y: lhs.y + rhs.y)
    }
    public static func - (lhs: NormalizedPoint, rhs: NormalizedPoint) -> NormalizedPoint {
        .init(x: lhs.x - rhs.x, y: lhs.y - rhs.y)
    }
    func scaled(by scale: CGFloat) -> NormalizedPoint {
        .init(
            x: x * scale,
            y: y * scale,
        )
    }
}

struct NormalizedQuad: Equatable, AdditiveArithmetic {
    var topLeft: NormalizedPoint
    var topRight: NormalizedPoint
    var btmLeft: NormalizedPoint
    var btmRight: NormalizedPoint

    static let zero: NormalizedQuad = .init(topLeft: .zero, topRight: .zero, btmLeft: .zero, btmRight: .zero)
    static func + (lhs: NormalizedQuad, rhs: NormalizedQuad) -> NormalizedQuad {
        .init(
            topLeft: lhs.topLeft + rhs.topLeft,
            topRight: lhs.topRight + rhs.topRight,
            btmLeft: lhs.btmLeft + rhs.btmLeft,
            btmRight: lhs.btmRight + rhs.btmRight
        )
    }
    static func - (lhs: NormalizedQuad, rhs: NormalizedQuad) -> NormalizedQuad {
        .init(
            topLeft: lhs.topLeft - rhs.topLeft,
            topRight: lhs.topRight - rhs.topRight,
            btmLeft: lhs.btmLeft - rhs.btmLeft,
            btmRight: lhs.btmRight - rhs.btmRight
        )
    }
    func scaled(by scale: CGFloat) -> NormalizedQuad {
        .init(
            topLeft: topLeft.scaled(by: scale),
            topRight: topRight.scaled(by: scale),
            btmLeft: btmLeft.scaled(by: scale),
            btmRight: btmRight.scaled(by: scale)
        )
    }
}

struct NormalizedQuadShape: Shape {
    var quad: NormalizedQuad

    func path(in rect: CGRect) -> Path {
        let topLeft = denormalise(point: quad.topLeft, using: rect)
        let topRight = denormalise(point: quad.topRight, using: rect)
        let btmLeft = denormalise(point: quad.btmLeft, using: rect)
        let btmRight = denormalise(point: quad.btmRight, using: rect)

        var path = Path()
        path.move(to: topLeft)
        path.addLine(to: topRight)
        path.addLine(to: btmRight)
        path.addLine(to: btmLeft)
        path.addLine(to: topLeft)
        path.closeSubpath()
        return path
    }

    private func denormalise(point: NormalizedPoint, using rect: CGRect, flipAxis: Bool = true) -> CGPoint {
        if flipAxis {
            CGPoint(
                x: rect.minX + point.y*rect.width,
                y: rect.minY + point.x*rect.height
            )
        } else {
            CGPoint(
                x: rect.minX + point.x*rect.width,
                y: rect.minY + point.y*rect.height
            )
        }
    }
}
