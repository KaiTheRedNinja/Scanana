//
//  Capture.swift
//  Scanana
//
//  Created by Kai Quan Tay on 1/1/27.
//

import Foundation

struct Capture: Identifiable, Codable, Hashable {
    var id: UUID { manifest.id }
    var manifest: CaptureManifest
    var frames: [CapturedFrame]

    static func new() -> Capture {
        .init(manifest: .new(), frames: [])
    }
}

/// A capture
struct CaptureManifest: Identifiable, Codable, Hashable {
    var id: UUID = .init()
    var creationDate: Date
    var lastSaveDate: Date

    static func new() -> CaptureManifest {
        .init(creationDate: .now, lastSaveDate: .now)
    }
}
