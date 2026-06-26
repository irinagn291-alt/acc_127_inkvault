import AVFoundation
import SwiftUI

struct BarcodeCaptureBridge: UIViewControllerRepresentable {
    let onDigits: (String) -> Void
    let onAuthChange: (AVAuthorizationStatus) -> Void

    func makeUIViewController(context: Context) -> BarcodeHostController {
        let c = BarcodeHostController()
        c.onDigits = onDigits
        c.onAuth = onAuthChange
        return c
    }
    func updateUIViewController(_ ui: BarcodeHostController, context: Context) {}
}

final class BarcodeHostController: UIViewController, AVCaptureMetadataOutputObjectsDelegate {
    var onDigits: ((String) -> Void)?
    var onAuth: ((AVAuthorizationStatus) -> Void)?
    private let capture = AVCaptureSession()
    private var preview: AVCaptureVideoPreviewLayer?

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
#if targetEnvironment(simulator)
        onAuth?(AVCaptureDevice.authorizationStatus(for: .video))
        return
#else
        bootCapture()
#endif
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        preview?.frame = view.bounds
    }

    private func bootCapture() {
        let st = AVCaptureDevice.authorizationStatus(for: .video)
        onAuth?(st)
        guard st == .authorized else { return }
        capture.beginConfiguration()
        capture.sessionPreset = .high
        guard let dev = AVCaptureDevice.default(for: .video),
              let inp = try? AVCaptureDeviceInput(device: dev),
              capture.canAddInput(inp) else { capture.commitConfiguration(); return }
        capture.addInput(inp)
        let out = AVCaptureMetadataOutput()
        guard capture.canAddOutput(out) else { capture.commitConfiguration(); return }
        capture.addOutput(out)
        out.setMetadataObjectsDelegate(self, queue: .main)
        out.metadataObjectTypes = [.ean13, .ean8, .upce, .code128, .pdf417]
        capture.commitConfiguration()
        let layer = AVCaptureVideoPreviewLayer(session: capture)
        layer.videoGravity = .resizeAspectFill
        layer.frame = view.bounds
        view.layer.addSublayer(layer)
        preview = layer
        DispatchQueue.global(qos: .userInitiated).async { self.capture.startRunning() }
    }

    func metadataOutput(_ output: AVCaptureMetadataOutput, didOutput objects: [AVMetadataObject], from connection: AVCaptureConnection) {
        guard let obj = objects.first as? AVMetadataMachineReadableCodeObject, let val = obj.stringValue else { return }
        capture.stopRunning()
        onDigits?(val)
        DispatchQueue.global(qos: .userInitiated).asyncAfter(deadline: .now() + 1.2) {
            if !self.capture.isRunning { self.capture.startRunning() }
        }
    }
}
