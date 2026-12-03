//
//  CameraManager.swift
//  Challenge 1
//
//  Created by Agnetta Indira Revata on 29/03/26.
//

import AVFoundation
import Combine

class CameraManager: ObservableObject {
    let session = AVCaptureSession()

    func start() {
        guard AVCaptureDevice.authorizationStatus(for: .video) == .authorized ||
              AVCaptureDevice.authorizationStatus(for: .video) == .notDetermined
        else { return }

        AVCaptureDevice.requestAccess(for: .video) { granted in
            guard granted else { return }
            DispatchQueue.global(qos: .userInitiated).async {
                self.session.beginConfiguration()

                guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .front),
                      let input = try? AVCaptureDeviceInput(device: device)
                else { return }

                if self.session.canAddInput(input) {
                    self.session.addInput(input)
                }

                self.session.commitConfiguration()
                self.session.startRunning()
            }
        }
    }

    func stop() {
        session.stopRunning()
    }
}
