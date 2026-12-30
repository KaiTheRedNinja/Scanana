//
//  ArbitraryAnimatableData.swift
//  Scanana
//
//  Created by Kai Quan Tay on 30/12/26.
//

import SwiftUI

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
