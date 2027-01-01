//
//  Capture.swift
//  Scanana
//
//  Created by Kai Quan Tay on 1/1/27.
//

import Foundation

struct Capture: Identifiable, Codable {
    var id: UUID = .init()
    var creationDate: Date
    var lastSaveDate: Date
    var frames: [CapturedFrame]

    static func new() -> Capture {
        .init(creationDate: .now, lastSaveDate: .now, frames: [])
    }
}
