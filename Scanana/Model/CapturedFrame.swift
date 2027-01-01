//
//  CapturedFrame.swift
//  Scanana
//
//  Created by Kai Quan Tay on 1/1/27.
//

import SwiftUI

struct CapturedFrame: Identifiable, Codable, Hashable {
    var id: UUID = .init()
    var captureDate: Date = .now
    var rawFrame: CodableImage
    var quad: NormalizedQuad
    var crop: CodableImage
}

class CodableImage: UIImage, Codable, @unchecked Sendable {
    public func encode(to encoder: any Encoder) throws {
        guard let data = self.pngData() else {
            throw EncodingError.invalidValue(self, .init(codingPath: encoder.codingPath, debugDescription: "Could not get PNG data from the image"))
        }
        try data.encode(to: encoder)
    }

    required public convenience init(from decoder: any Decoder) throws {
        let data = try Data(from: decoder)
        self.init(data: data)!
    }
}
