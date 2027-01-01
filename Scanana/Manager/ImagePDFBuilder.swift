//
//  ImagePDFBuilder.swift
//  Scanana
//
//  Created by Kai Quan Tay on 1/1/27.
//

import UIKit

enum PDFRendererError: Error {
    case emptyImages
    case invalidPageSize
}

enum ImagePDFBuilder {
    static func makePDFData(
        from images: [UIImage],
        pageSize: CGSize = CGSize(width: 595, height: 842), // US Letter in points
        margin: CGFloat = 24
    ) throws -> Data {
        guard !images.isEmpty else {
            throw PDFRendererError.emptyImages
        }
        guard pageSize.width > 0, pageSize.height > 0 else {
            throw PDFRendererError.invalidPageSize
        }

        let format = UIGraphicsPDFRendererFormat()
        let bounds = CGRect(origin: .zero, size: pageSize)
        let renderer = UIGraphicsPDFRenderer(bounds: bounds, format: format)

        return renderer.pdfData { context in
            let contentRect = bounds.insetBy(dx: margin, dy: margin)

            for image in images {
                context.beginPage()

                let normalizedImage = uprightImage(from: image)
                let targetRect = aspectFitRect(for: normalizedImage.size, inside: contentRect)
                normalizedImage.draw(in: targetRect)
            }
        }
    }

    private static func uprightImage(from image: UIImage) -> UIImage {
        guard image.imageOrientation != .up else {
            return image
        }

        let format = UIGraphicsImageRendererFormat.default()
        format.scale = image.scale
        format.opaque = false

        let renderer = UIGraphicsImageRenderer(size: image.size, format: format)
        return renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: image.size))
        }
    }

    private static func aspectFitRect(for imageSize: CGSize, inside container: CGRect) -> CGRect {
        guard imageSize.width > 0, imageSize.height > 0 else {
            return container
        }

        let widthRatio = container.width / imageSize.width
        let heightRatio = container.height / imageSize.height
        let scale = min(widthRatio, heightRatio)

        let scaledSize = CGSize(
            width: imageSize.width * scale,
            height: imageSize.height * scale
        )
        let origin = CGPoint(
            x: container.midX - scaledSize.width / 2,
            y: container.midY - scaledSize.height / 2
        )

        return CGRect(origin: origin, size: scaledSize)
    }
}
