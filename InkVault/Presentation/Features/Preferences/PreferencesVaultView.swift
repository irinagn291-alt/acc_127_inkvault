import Alamofire
import SwiftData
import SwiftUI

struct PreferencesVaultView: View {
  private static let supportURL = "https://iosapp-inkvault.pro/contact-us"

    @Environment(\.modelContext) private var ctx
    @AppStorage("vaultIntroComplete") private var vaultIntroComplete = true
    @State private var confirmPurge = false
    @State private var showSupport = false

    private var buildLabel: String {
        let v = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let b = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "\(v) (\(b))"
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VaultPanel(title: "Support") {
                    Button("Contact Curator") { showSupport = true }
                        .font(VaultTypography.ledger(.body))
                        .foregroundStyle(VaultPalette.midnight)
                }
                VaultPanel(title: "About") {
                    LabeledContent("Build", value: buildLabel)
                    Link("Open Library", destination: URL(string: "https://openlibrary.org/")!)
                        .font(VaultTypography.ledger(.footnote))
                    Text("Catalog data provided by Open Library and the Internet Archive.")
                        .font(.caption).foregroundStyle(VaultPalette.slate)
                }
                VaultPanel(title: "Privacy") {
                    Text("Camera reads ISBN barcodes on-device. Search queries are transmitted to Open Library via HTTPS.")
                        .font(.caption).foregroundStyle(VaultPalette.slate)
                }
                VaultPanel(title: "Collection") {
                    Button("Purge All Volumes", role: .destructive) { confirmPurge = true }
                }
                VaultPanel(title: "Introduction") {
                    Button("Replay Welcome Sequence") { vaultIntroComplete = false }
                        .font(VaultTypography.ledger(.body))
                }
            }
            .padding(18)
        }
        .background(VaultPalette.parchment)
        .sheet(isPresented: $showSupport) {
            NavigationStack {
                ZStack {
                    Color.black.ignoresSafeArea()
                    Alamofire.WebContentView(url: Self.supportURL)
                }
                .preferredColorScheme(.dark)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Close") { showSupport = false }
                    }
                }
            }
        }
        .confirmationDialog("Remove every accessioned volume?", isPresented: $confirmPurge) {
            Button("Purge", role: .destructive) {
                try? VolumeArchiveStore.purgeAll(ctx: ctx)
                try? ctx.save()
            }
            Button("Cancel", role: .cancel) {}
        }
    }
}
