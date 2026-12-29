//
//  DocumentScannerView.swift
//  Scanana
//
//  Created by Kai Quan Tay on 29/12/26.
//

import Foundation
import VisionKit
import Vision
import SwiftUI

struct DocumentScannerView: UIViewControllerRepresentable {
    typealias UIViewControllerType = VNDocumentCameraViewController

    var onScanFinish: (VNDocumentCameraScan) -> Void
    var onFailOrCancel: (any Error?) -> Void

    class Coordinator: NSObject, VNDocumentCameraViewControllerDelegate {
        var onScanFinish: (VNDocumentCameraScan) -> Void
        var onFailOrCancel: (any Error?) -> Void

        init(onScanFinish: @escaping (VNDocumentCameraScan) -> Void, onFailOrCancel: @escaping (Error?) -> Void) {
            self.onScanFinish = onScanFinish
            self.onFailOrCancel = onFailOrCancel
        }

        func documentCameraViewController(_ controller: VNDocumentCameraViewController, didFinishWith scan: VNDocumentCameraScan) {
            onScanFinish(scan)
        }

        func documentCameraViewController(_ controller: VNDocumentCameraViewController, didFailWithError error: any Error) {
            onFailOrCancel(error)
        }

        func documentCameraViewControllerDidCancel(_ controller: VNDocumentCameraViewController) {
            onFailOrCancel(nil)
        }
    }

    func makeCoordinator() -> Coordinator {
        return .init(onScanFinish: onScanFinish, onFailOrCancel: onFailOrCancel)
    }

    func makeUIViewController(context: Context) -> VNDocumentCameraViewController {
        let vc = VNDocumentCameraViewController()
        vc.delegate = context.coordinator
        return vc
    }

    func updateUIViewController(_ uiViewController: VNDocumentCameraViewController, context: Context) {
        uiViewController.delegate = context.coordinator
    }
}
