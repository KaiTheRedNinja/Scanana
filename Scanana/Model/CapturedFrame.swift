//
//  CapturedFrame.swift
//  Scanana
//
//  Created by Kai Quan Tay on 1/1/27.
//

import SwiftUI

struct CapturedFrame: Identifiable {
    var id: UUID = .init()
    var captureDate: Date = .now
    var rawFrame: UIImage
    var quad: NormalizedQuad
    var crop: UIImage
}
