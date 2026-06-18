import SwiftUI
import AVFoundation

struct ARCameraView: UIViewControllerRepresentable {
    @ObservedObject var viewModel: ARViewModel

    func makeUIViewController(context: Context) -> ARCameraViewController {
        ARCameraViewController(viewModel: viewModel)
    }

    func updateUIViewController(_ uiViewController: ARCameraViewController, context: Context) {}
}

final class ARCameraViewController: UIViewController {
    private let viewModel: ARViewModel
    private var captureSession: AVCaptureSession?
    private var previewLayer: AVCaptureVideoPreviewLayer?

    init(viewModel: ARViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupCamera()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        previewLayer?.frame = view.bounds
    }

    private func setupCamera() {
        let session = AVCaptureSession()
        session.sessionPreset = .high

        guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
              let input = try? AVCaptureDeviceInput(device: device) else { return }

        session.addInput(input)

        let preview = AVCaptureVideoPreviewLayer(session: session)
        preview.videoGravity = .resizeAspectFill
        preview.frame = view.bounds
        view.layer.addSublayer(preview)
        previewLayer = preview

        DispatchQueue.global(qos: .background).async { session.startRunning() }
        captureSession = session
    }

    func captureCurrentFrame() -> UIImage? {
        // Capture still from session output
        return nil
    }
}
