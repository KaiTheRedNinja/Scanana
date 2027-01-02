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

    func exportImageArray(filter: ((CapturedFrame) -> Bool)? = nil) -> [URL] {
        var urls: [URL] = []
        let tempDir = FileManager.default.temporaryDirectory

        for frame in frames where filter?(frame) ?? true {
            guard let pngData = frame.crop.pngData() else {
                print("Could not create PNG data")
                continue
            }
            let fileName = frame.captureDate.formatted() + String(frame.id.uuidString.split(separator: "-")[0]) + ".png"
            let fileUrl = tempDir.appending(component: fileName)

            do {
                try pngData.write(to: fileUrl)
                urls.append(fileUrl)
            } catch {
                print("Could not write PNG to temp dir: \(error)")
            }
        }

        return urls
    }

    func exportPDF() -> URL? {
        do {
            let pdfData = try ImagePDFBuilder.makePDFData(from: frames.map { $0.crop })

            let tempDir = FileManager.default.temporaryDirectory
            let fileName = id.uuidString + ".pdf"
            let fileUrl = tempDir.appending(component: fileName)

            try pdfData.write(to: fileUrl)
            return fileUrl
        } catch {
            print("Could not create or save PDF: \(error)")
            return nil
        }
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
