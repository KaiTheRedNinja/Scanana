//
//  DocumentSegmentFinder.swift
//  Scanana
//
//  Created by Kai Quan Tay on 29/12/26.
//

import Vision
import SwiftUI

@Observable
class DocumentSegmentFinder: CameraManagerDelegate {
    var camera: CameraManager!
    var isCameraAuthorized: Bool

    private var segmentationTask: Task<Void, Never>?
    var currentQuad: NormalizedQuad?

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
                withAnimation(.default) {
                    currentQuad = .init(
                        topLeft: result.topLeft,
                        topRight: result.topRight,
                        btmLeft: result.bottomLeft,
                        btmRight: result.bottomRight
                    )
                }
            } catch {
                print("Error getting quads: \(error)")
            }
        }
    }
}

struct ArbitraryAnimatableData: VectorArithmetic {
    var values: [Double]

    static var zero: ArbitraryAnimatableData {
        ArbitraryAnimatableData(values: [])
    }

    static func + (lhs: ArbitraryAnimatableData, rhs: ArbitraryAnimatableData) -> ArbitraryAnimatableData {
        ArbitraryAnimatableData(values: zip(lhs.values, rhs.values).map(+))
    }

    static func - (lhs: ArbitraryAnimatableData, rhs: ArbitraryAnimatableData) -> ArbitraryAnimatableData {
        ArbitraryAnimatableData(values: zip(lhs.values, rhs.values).map(-))
    }

    mutating func scale(by rhs: Double) {
        values = values.map { $0 * rhs }
    }

    var magnitudeSquared: Double {
        values.reduce(0) { $0 + $1 * $1 }
    }
}

struct NormalizedQuad: Equatable, Animatable {
    var topLeft: NormalizedPoint
    var topRight: NormalizedPoint
    var btmLeft: NormalizedPoint
    var btmRight: NormalizedPoint

    var animatableData: ArbitraryAnimatableData {
        get { .init(values: [
            topLeft.x, topLeft.y,
            topRight.x, topRight.y,
            btmLeft.x, btmLeft.y,
            btmRight.x, btmRight.y
        ]) }
        set {
            guard newValue.values.count == 8 else { return }
            topLeft = .init(x: newValue.values[0], y: newValue.values[1])
            topRight = .init(x: newValue.values[2], y: newValue.values[3])
            btmLeft = .init(x: newValue.values[4], y: newValue.values[5])
            btmRight = .init(x: newValue.values[6], y: newValue.values[7])
        }
    }
}

struct NormalizedQuadShape: Shape, Animatable {
    var quad: NormalizedQuad

    var animatableData: ArbitraryAnimatableData {
        get { quad.animatableData }
        set { quad.animatableData = newValue }
    }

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
