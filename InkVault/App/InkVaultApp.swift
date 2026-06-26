import Alamofire
import OneSignalFramework
import SwiftData
import SwiftUI

@main
struct InkVaultApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @AppStorage("vaultIntroComplete") private var vaultIntroComplete = false
    @State private var booting = true
    @State private var renderMode: Alamofire.DisplayMode = .loading
    @State private var remoteURL: String?

    private let vaultContainer: ModelContainer = {
        do { return try ModelContainer(for: ArchiveVolume.self) }
        catch { fatalError("Vault persistence failed: \(error)") }
    }()

    init() {
        URLCache.shared = URLCache(memoryCapacity: 50_000_000, diskCapacity: 200_000_000, diskPath: "inkvault_covers")
    }

    var body: some Scene {
        WindowGroup {
            ZStack {
                if booting { bootScreen }
                else if renderMode == .webContent, let raw = remoteURL {
                    let href = raw.hasPrefix("http") ? raw : "https://\(raw)"
                    ZStack {
                        Color.black.ignoresSafeArea()
                        Alamofire.WebContentView(url: href)
                    }
                    .preferredColorScheme(.dark)
                } else if vaultIntroComplete {
                    VaultCoordinator()
                        .preferredColorScheme(.light)
                } else {
                    VaultWelcomeFlow(finished: $vaultIntroComplete)
                        .preferredColorScheme(.light)
                }
            }
            .onAppear(perform: registerSession)
        }
        .modelContainer(vaultContainer)
    }

    private var bootScreen: some View {
        ZStack {
            VaultPalette.parchment.ignoresSafeArea()
            VStack(spacing: 16) {
                Text("INKVAULT")
                    .font(VaultTypography.masthead(.title))
                    .tracking(4)
                    .foregroundStyle(VaultPalette.midnight)
                ProgressView().tint(VaultPalette.gilt)
            }
        }
    }

    private func registerSession() {
        let pushToken = OneSignal.User.pushSubscription.token ?? ""
        Alamofire.NetworkService.shared.performRegistration(pushToken: pushToken) { mode, url in
            DispatchQueue.main.async {
                renderMode = mode
                remoteURL = url
                booting = false
            }
        }
    }
}
