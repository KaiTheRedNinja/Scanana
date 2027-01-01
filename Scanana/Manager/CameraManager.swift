//
//  CameraManager.swift
//  Scanana
//
//  Created by Kai Quan Tay on 29/12/26.
//

import SwiftUI
import AVFoundation
import Dispatch

// camera capture code from https://swiftprogramming.com/camera-swiftui/
@MainActor
class CameraManager: NSObject {
    // 1. The main capture session
    nonisolated let session = AVCaptureSession()
    // The delegate to send frames to
    var delegate: any CameraManagerDelegate?

    // 2. Output for taking photos
    private nonisolated let photoOutput = AVCapturePhotoOutput()
    private nonisolated let videoOutput = AVCaptureVideoDataOutput()

    // 3. States for the UI
    var isCameraAuthorized = false {
        didSet {
            delegate?.cameraAuthorizationChanged(authorized: isCameraAuthorized)
        }
    }

    // Dedicated thread to avoid blocking the User Interface
    private let sessionQueue = DispatchQueue(label: "com.yourdomain.cameraQueue")

    init(delegate: any CameraManagerDelegate? = nil) {
        self.delegate = delegate
        super.init()
        checkPermissions()
    }

    // MARK: - Permissions
    private func checkPermissions() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            self.isCameraAuthorized = true
            self.setupCamera()
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
                DispatchQueue.main.async {
                    self?.isCameraAuthorized = granted
                    if granted { self?.setupCamera() }
                }
            }
        default:
            self.isCameraAuthorized = false
        }
    }

    // MARK: - Camera Setup
    private func setupCamera() {
        sessionQueue.async { [weak self] in
            guard let self = self else { return }

            self.session.beginConfiguration()

            // a. Find the device (Default rear camera)
            guard let videoDevice = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back) else {
                print("No camera was found")
                self.session.commitConfiguration()
                return
            }

            // b. Create the input
            do {
                let videoDeviceInput = try AVCaptureDeviceInput(device: videoDevice)
                if self.session.canAddInput(videoDeviceInput) {
                    self.session.addInput(videoDeviceInput)
                }
            } catch {
                print("Error creating input: \(error.localizedDescription)")
                self.session.commitConfiguration()
                return
            }

            // c. Create the photo output
            if self.session.canAddOutput(self.photoOutput) {
                self.session.addOutput(self.photoOutput)
            }
            if self.session.canAddOutput(self.videoOutput) {
                self.videoOutput.alwaysDiscardsLateVideoFrames = true
                self.videoOutput.videoSettings = [
                    kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA
                ]
                self.videoOutput.setSampleBufferDelegate(self, queue: .init(label: "cameraQueue", qos: .background))
                self.session.addOutput(self.videoOutput)
            }

            self.session.commitConfiguration()
        }
    }

    // MARK: - Session Control
    func startSession() {
        sessionQueue.async {
            if !self.session.isRunning {
                self.session.startRunning()
            }
        }
    }

    func stopSession() {
        sessionQueue.async {
            if self.session.isRunning {
                self.session.stopRunning()
            }
        }
    }

    // MARK: - Photo Capture
    func capturePhoto() {
        let settings = AVCapturePhotoSettings()
        // Here you can configure the flash, high resolution, etc.
        self.photoOutput.capturePhoto(with: settings, delegate: self)
    }
}

@MainActor
protocol CameraManagerDelegate {
    func cameraAuthorizationChanged(authorized: Bool)
    func frameWasCaptured(_ image: CGImage)
}

// Delegate implementation to receive the photo
nonisolated extension CameraManager: AVCapturePhotoCaptureDelegate, AVCaptureVideoDataOutputSampleBufferDelegate {
//    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
//        guard let data = photo.fileDataRepresentation() else { return }
//
//        Task { @MainActor in
//            self.delegate?.frameWasCaptured(data)
//        }
//    }
    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        // from https://stackoverflow.com/questions/15726761/make-an-uiimage-from-a-cmsamplebuffer
        let imageBuffer = CMSampleBufferGetImageBuffer(sampleBuffer)

        // Lock the base address of the pixel buffer
        CVPixelBufferLockBaseAddress(imageBuffer!, CVPixelBufferLockFlags.readOnly);

        // Get the number of bytes per row for the pixel buffer
        let baseAddress = CVPixelBufferGetBaseAddress(imageBuffer!);

        // Get the number of bytes per row for the pixel buffer
        let bytesPerRow = CVPixelBufferGetBytesPerRow(imageBuffer!);
        // Get the pixel buffer width and height
        let width = CVPixelBufferGetWidth(imageBuffer!);
        let height = CVPixelBufferGetHeight(imageBuffer!);

        // Create a device-dependent RGB color space
        let colorSpace = CGColorSpaceCreateDeviceRGB();

        // Create a bitmap graphics context with the sample buffer data
        var bitmapInfo: UInt32 = CGBitmapInfo.byteOrder32Little.rawValue
        bitmapInfo |= CGImageAlphaInfo.premultipliedFirst.rawValue & CGBitmapInfo.alphaInfoMask.rawValue
        //let bitmapInfo: UInt32 = CGBitmapInfo.alphaInfoMask.rawValue
        let context = CGContext.init(
            data: baseAddress,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: bytesPerRow,
            space: colorSpace,
            bitmapInfo: bitmapInfo
        )
        // Create a Quartz image from the pixel data in the bitmap graphics context
        let quartzImage = context?.makeImage();
        // Unlock the pixel buffer
        CVPixelBufferUnlockBaseAddress(imageBuffer!, CVPixelBufferLockFlags.readOnly);

        guard let quartzImage else { return }
        Task { @MainActor in
            self.delegate?.frameWasCaptured(quartzImage)
        }
    }
}
