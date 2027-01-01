//
//  NormalizedQuad.swift
//  Scanana
//
//  Created by Kai Quan Tay on 30/12/26.
//

import SwiftUI
import Vision

struct NormalizedQuad: Hashable, AdditiveArithmetic, Codable {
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

struct NormalizedQuadShape: Shape, Animatable {
    var quad: NormalizedQuad

    var animatableData: ArbitraryAnimatableData {
        get { .init(values: [
            quad.topLeft.x, quad.topLeft.y,
            quad.topRight.x, quad.topRight.y,
            quad.btmLeft.x, quad.btmLeft.y,
            quad.btmRight.x, quad.btmRight.y
        ]) }
        set {
            guard newValue.values.count == 8 else { return }
            quad.topLeft = .init(x: newValue.values[0], y: newValue.values[1])
            quad.topRight = .init(x: newValue.values[2], y: newValue.values[3])
            quad.btmLeft = .init(x: newValue.values[4], y: newValue.values[5])
            quad.btmRight = .init(x: newValue.values[6], y: newValue.values[7])
        }
    }

    func path(in rect: CGRect) -> Path {
        let topLeft = quad.topLeft.flipXY().denormalise(using: rect, flipYAxis: false)
        let topRight = quad.topRight.flipXY().denormalise(using: rect, flipYAxis: false)
        let btmLeft = quad.btmLeft.flipXY().denormalise(using: rect, flipYAxis: false)
        let btmRight = quad.btmRight.flipXY().denormalise(using: rect, flipYAxis: false)

        var path = Path()
        path.move(to: topLeft)
        path.addLine(to: topRight)
        path.addLine(to: btmRight)
        path.addLine(to: btmLeft)
        path.addLine(to: topLeft)
        path.closeSubpath()

        return path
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

    func flipXY() -> NormalizedPoint {
        .init(x: y, y: x)
    }

    func denormalise(using rect: CGRect, flipYAxis: Bool) -> CGPoint {
        if flipYAxis {
            CGPoint(
                x: rect.minX + x*rect.width,
                y: rect.maxY - y*rect.height // inverse y-axis
            )
        } else {
            CGPoint(
                x: rect.minX + x*rect.width,
                y: rect.minY + y*rect.height // keep y axis the same
            )
        }
    }
}

extension CGPoint {
    func normalise(using rect: CGRect, flipYAxis: Bool) -> NormalizedPoint {
        if flipYAxis {
            NormalizedPoint(
                x: (x - rect.minX) / rect.width,
                y: (rect.maxY - y) / rect.height // inverse y-axis
            )
        } else {
            NormalizedPoint(
                x: (x - rect.minX) / rect.width,
                y: (y - rect.minY) / rect.height // keep y axis the same
            )
        }
    }
}
