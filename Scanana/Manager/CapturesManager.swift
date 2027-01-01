//
//  CapturesManager.swift
//  Scanana
//
//  Created by Kai Quan Tay on 1/1/27.
//

import SwiftUI

@MainActor
@Observable
class CapturesManager {
    var captureManifests: [CaptureManifest] = []
    private var captures: [CaptureManifest.ID: Capture] = [:]

    func loadManifests() {
        guard captureManifests.isEmpty else { return }
        let manifest = FileSystem.read(relativePath: "manifest.json", as: [CaptureManifest].self)
        guard let manifest else {
            print("No manifest!")
            return
        }

        self.captureManifests = manifest
    }

    func captureFor(manifest: CaptureManifest) -> Capture? {
        if let existing = captures[manifest.id] {
            return existing
        }

        // read the capture from the file system
        // this might take a while? im not sure. If it does then we can change this to async/await
        let item = FileSystem.read(relativePath: manifest.id.uuidString + "_frames.json", as: Capture.self)

        guard let item else {
            print("Item \(manifest.id) does not exist in the file system")
            return nil
        }

        captures[manifest.id] = item
        return item
    }

    /// Updates a capture, creating a new entry in the manifest if needed. Also ensures that
    /// ordering in the manifest is most-recent-first.
    ///
    /// If the new capture is empty, it deletes the capture instead.
    func updateCapture(to newCapture: Capture) {
        if newCapture.frames.isEmpty {
            captureManifests.removeAll(where: { $0.id == newCapture.id })
            saveManifest()
            return
        }

        captures[newCapture.id] = newCapture

        if let existingIndex = captureManifests.firstIndex(where: { $0.id == newCapture.id }) {
            captureManifests[existingIndex].lastSaveDate = .now
        } else {
            captureManifests.append(newCapture.manifest)

            captureManifests.sort(by: { $0.creationDate > $1.creationDate })
        }

        saveManifest()
        save(capture: newCapture)
    }

    func saveAll() {
        saveManifest()
        captures.values.forEach { save(capture: $0) }
    }

    func saveManifest() {
        FileSystem.write(relativePath: "manifest.json", value: captureManifests)
    }

    func save(capture: Capture) {
        FileSystem.write(relativePath: capture.id.uuidString + "_frames.json", value: capture)
    }
}
