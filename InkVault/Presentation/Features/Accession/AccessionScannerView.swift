import AVFoundation
import SwiftUI

struct AccessionScannerView: View {
    @State private var path = NavigationPath()
    @State private var manualDigits = ""
    @State private var notice = ""
    @State private var camStatus = AVCaptureDevice.authorizationStatus(for: .video)

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text("Register a volume by scanning its ISBN barcode or entering digits manually.")
                        .font(VaultTypography.ledger(.footnote))
                        .foregroundStyle(VaultPalette.slate)

                    ZStack {
                        Rectangle()
                            .fill(VaultPalette.midnight)
                            .frame(height: 280)
                        BarcodeCaptureBridge(onDigits: { code in Task { await resolve(code) } },
                                             onAuthChange: { camStatus = $0 })
                            .id(camStatus)
                            .frame(height: 280)
                        scanFrame
                    }

                    camPermissionBlock

                    VaultPanel(title: "Manual Entry") {
                        TextField("ISBN", text: $manualDigits)
                            .keyboardType(.numbersAndPunctuation)
                            .font(VaultTypography.ledger(.body))
                        VaultSecondaryButton(caption: "Resolve") {
                            Task { await resolve(manualDigits) }
                        }
                        .padding(.top, 8)
                    }

                    if !notice.isEmpty {
                        Text(notice)
                            .font(.footnote)
                            .foregroundStyle(VaultPalette.parchment)
                            .padding(10)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(VaultPalette.midnight)
                    }
                }
                .padding(18)
            }
            .background(VaultPalette.parchment)
            .navigationDestination(for: FolioBrief.self) { FolioRecordView(brief: $0) }
            .onAppear { refreshCameraPermission(requestIfNeeded: true) }
        }
    }

    private var scanFrame: some View {
        GeometryReader { geo in
            let w = geo.size.width * 0.7
            let h = geo.size.height * 0.42
            Rectangle()
                .stroke(VaultPalette.gilt, lineWidth: 2)
                .frame(width: w, height: h)
                .position(x: geo.size.width / 2, y: geo.size.height / 2)
        }
        .allowsHitTesting(false)
    }

    @ViewBuilder
    private var camPermissionBlock: some View {
        switch camStatus {
        case .authorized:
            EmptyView()
        case .notDetermined:
            Text("Allow camera access when prompted to scan barcodes.")
                .font(.footnote)
                .foregroundStyle(VaultPalette.slate)
        case .denied, .restricted:
            VStack(alignment: .leading, spacing: 8) {
                Text("Camera access is off. Manual entry remains accessible.")
                    .font(.footnote)
                    .foregroundStyle(VaultPalette.slate)
                Button("Open Settings") {
                    guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
                    UIApplication.shared.open(url)
                }
                .font(.footnote.weight(.semibold))
            }
        @unknown default:
            EmptyView()
        }
    }

    private func refreshCameraPermission(requestIfNeeded: Bool) {
        let status = AVCaptureDevice.authorizationStatus(for: .video)
        camStatus = status
        guard requestIfNeeded, status == .notDetermined else { return }
        AVCaptureDevice.requestAccess(for: .video) { _ in
            DispatchQueue.main.async {
                camStatus = AVCaptureDevice.authorizationStatus(for: .video)
            }
        }
    }

    @MainActor
    private func resolve(_ raw: String) async {
        let digits = raw.filter(\.isNumber)
        guard digits.count >= 10 else { notice = "Valid ISBN requires 10–13 digits."; return }
        notice = "Cross-referencing catalog…"
        do {
            let list = try await OpenArchiveGateway.shared.resolveBarcode(digits)
            guard let first = list.first else { notice = "No edition located."; return }
            notice = ""
            path.append(first)
        } catch { notice = error.localizedDescription }
    }
}
