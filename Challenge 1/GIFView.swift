//
//  GIFView.swift
//  Challenge 1
//
//  Created by Agnetta Indira Revata on 27/03/26.
//

import SwiftUI
import UIKit
import ImageIO

struct GIFView: UIViewRepresentable {
    let name: String

    func makeUIView(context: Context) -> UIImageView {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.clipsToBounds = true

        if let gif = loadGIF(name: name) {
            imageView.image = gif
        }

        return imageView
    }

    func updateUIView(_ uiView: UIImageView, context: Context) {}

    private func loadGIF(name: String) -> UIImage? {
        guard let url = Bundle.main.url(forResource: name, withExtension: "gif"),
              let data = try? Data(contentsOf: url),
              let source = CGImageSourceCreateWithData(data as CFData, nil)
        else {
            print("Could not find GIF: \(name).gif")
            return nil
        }

        var frames: [UIImage] = []
        var duration: Double = 0

        let count = CGImageSourceGetCount(source)
        for i in 0..<count {
            guard let cgImage = CGImageSourceCreateImageAtIndex(source, i, nil) else { continue }

            let frameDuration = getFrameDuration(source: source, index: i)
            duration += frameDuration

            let frameCount = Int(frameDuration / (1.0 / 60.0))
            for _ in 0..<max(1, frameCount) {
                frames.append(UIImage(cgImage: cgImage))
            }
        }

        return UIImage.animatedImage(with: frames, duration: duration)
    }

    private func getFrameDuration(source: CGImageSource, index: Int) -> Double {
        guard let properties = CGImageSourceCopyPropertiesAtIndex(source, index, nil) as? [String: Any],
              let gifProps = properties[kCGImagePropertyGIFDictionary as String] as? [String: Any]
        else { return 0.1 }

        return gifProps[kCGImagePropertyGIFDelayTime as String] as? Double ?? 0.1
    }
}
