//
//  DocumentSegmentFinder.swift
//  Scanana
//
//  Created by Kai Quan Tay on 29/12/26.
//

import Vision
import SwiftUI
import Collections
import CoreImage
import CoreImage.CIFilterBuiltins

let recentFrameDuration: TimeInterval = 1.5
let autoCaptureThreshold: CGFloat = 0.0005

@MainActor
@Observable
class DocumentSegmentFinder: CameraManagerDelegate {
    var camera: CameraManager!
    var isCameraAuthorized: Bool

    private var segmentationTask: Task<Void, Never>?
    private var context: CIContext
    var currentFrame: CapturedFrame?
    var isCapturing: Bool = false

    var autoCaptureState: AutoCaptureState = .zero
    var capturedImages: [CapturedFrame] = []

    init() {
        self.camera = nil
        self.isCameraAuthorized = false
        self.context = CIContext()

        self.camera = CameraManager(delegate: self)
    }

    func cameraAuthorizationChanged(authorized: Bool) { isCameraAuthorized = authorized }

    func frameWasCaptured(_ image: CGImage) {
        // change percent done of current auto capture state
        if let firstFrame = autoCaptureState.recentFrames.first {
            let stdevScalingFactor = log(autoCaptureState.currentStdev) / log(autoCaptureThreshold)
            autoCaptureState.percentDone = max(0, min(1,
                Date.now.timeIntervalSince(firstFrame.captureDate) / recentFrameDuration * stdevScalingFactor,
            ))
        }

        guard segmentationTask?.isCancelled != false else { return } // must not be running a task right now
        segmentationTask = Task {
            defer { self.segmentationTask = nil }
            let request = DetectDocumentSegmentationRequest()
            do {
                let result = try await request.perform(on: image, orientation: .up)
                guard let result else {
                    currentFrame = nil
                    autoCaptureState = .zero
                    return
                }
                let newFrame = processIncomingQuad(newQuad: .init(
                    topLeft: result.topLeft,
                    topRight: result.topRight,
                    btmLeft: result.bottomLeft,
                    btmRight: result.bottomRight
                ), image: image)
                guard let newFrame else {
                    currentFrame = nil
                    autoCaptureState = .zero
                    return
                }

                currentFrame = newFrame
                autoCaptureState.add(newFrame: newFrame)

                decideToAutoCapture()
            } catch {
                print("Error getting quads: \(error)")
            }
        }
    }

    func processIncomingQuad(newQuad: NormalizedQuad, image: CGImage) -> CapturedFrame? {
        // process the image using core image
        let ciImage = CIImage(cgImage: image)

        // use perspective correction filter
        let filter = CIFilter.perspectiveCorrection()

        // set up the filter
        filter.inputImage = ciImage
        filter.topLeft = newQuad.topLeft.denormalise(using: ciImage.extent, flipYAxis: false)
        filter.topRight = newQuad.topRight.denormalise(using: ciImage.extent, flipYAxis: false)
        filter.bottomLeft = newQuad.btmLeft.denormalise(using: ciImage.extent, flipYAxis: false)
        filter.bottomRight = newQuad.btmRight.denormalise(using: ciImage.extent, flipYAxis: false)

        // use it?
        guard let output = filter.outputImage else {
            print("Could not apply filter")
            return nil
        }

        // convert back
        let outputImage = context.createCGImage(output, from: output.extent)
        guard let outputImage else {
            print("Could not create output image")
            return nil
        }

        let newFrame = CapturedFrame(
            rawFrame: UIImage(cgImage: image, scale: 1, orientation: .right),
            quad: newQuad,
            crop: UIImage(cgImage: outputImage, scale: 1, orientation: .right)
        )
        return newFrame
    }

    func decideToAutoCapture() {
        guard !isCapturing else { return }

        // decide if we want to auto capture. auto capture happens if the standard deviation of the position of each of the four corners
        // (in normalised terms) does not exceed a given threshold over 1 second.
        var totalStdev: CGFloat = 0
        let paths: [KeyPath<NormalizedQuad, CGFloat>] = [
            \.topLeft.x, \.topLeft.y,
             \.topRight.x, \.topRight.y,
             \.btmLeft.x, \.btmLeft.y,
             \.btmRight.x, \.btmRight.y,
        ]
        let frameCount = CGFloat(autoCaptureState.recentFrames.count)
        for path in paths {
            let mean = autoCaptureState.recentFrames.reduce(CGFloat.zero) { $0 + $1.quad[keyPath: path] } / frameCount
            let variance = autoCaptureState.recentFrames.reduce(CGFloat.zero) { $0 + ($1.quad[keyPath: path] - mean)*($1.quad[keyPath: path] - mean) } / frameCount
            totalStdev += variance
        }

        print("Total stdev for the last 1 second: \(totalStdev) across \(frameCount) samples")
        autoCaptureState.currentStdev = totalStdev

        if totalStdev < autoCaptureThreshold {
            if autoCaptureState.meetsMinimumDuration {
                print("Capturing!")
                capture()
            } else {
                print("Not enough samples!")
            }
        } else {
            print("Doesn't meet threshold, no picture being taken")
//            autoCaptureState = .zero
        }
    }

    func capture() {
        guard let currentFrame else { return }

        withAnimation(.bouncy) {
            isCapturing = true
            capturedImages.append(currentFrame)
        } completion: { [weak self] in
            guard let self else { return }
            isCapturing = false
            autoCaptureState = .zero
        }
    }

    func exportImageArray() -> [URL] {
        var urls: [URL] = []
        let tempDir = FileManager.default.temporaryDirectory
        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .medium
        dateFormatter.timeStyle = .short

        for frame in capturedImages {
            guard let pngData = frame.crop.pngData() else {
                print("Could not create PNG data")
                continue
            }
            let fileName = dateFormatter.string(from: frame.captureDate) + String(frame.id.uuidString.split(separator: "-")[0]) + ".png"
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
            let pdfData = try ImagePDFBuilder.makePDFData(from: capturedImages.map { $0.crop })

            let dateFormatter = DateFormatter()
            dateFormatter.dateStyle = .medium
            dateFormatter.timeStyle = .short

            let tempDir = FileManager.default.temporaryDirectory
            let fileName = dateFormatter.string(from: Date.now) + ".pdf"
            let fileUrl = tempDir.appending(component: fileName)

            try pdfData.write(to: fileUrl)
            return fileUrl
        } catch {
            print("Could not create or save PDF: \(error)")
            return nil
        }
    }
}

struct CapturedFrame: Identifiable {
    var id: UUID = .init()
    var captureDate: Date = .now
    var rawFrame: UIImage
    var quad: NormalizedQuad
    var crop: UIImage
}

struct AutoCaptureState {
    var recentFrames: Deque<CapturedFrame>
    var meetsMinimumDuration: Bool
    var percentDone: CGFloat
    var currentStdev: CGFloat

    static let zero = AutoCaptureState(recentFrames: [], meetsMinimumDuration: false, percentDone: 0, currentStdev: 1)

    mutating func add(newFrame: CapturedFrame) {
        recentFrames.append(newFrame)
        let removedCount = recentFrames.removeFirst(where: { Date.now.timeIntervalSince($0.captureDate) > recentFrameDuration })
        if removedCount > 0 { meetsMinimumDuration = true }
    }
}

extension Deque {
    @discardableResult
    mutating func removeFirst<E: Error>(where shouldBeRemoved: (Element) throws(E) -> Bool) throws(E) -> Int {
        var cursor = 0
        while cursor < self.count, try shouldBeRemoved(self[cursor]) {
            cursor += 1
        }
        self.removeFirst(cursor)
        return cursor
    }
}
