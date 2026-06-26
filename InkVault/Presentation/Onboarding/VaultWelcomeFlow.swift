import SwiftUI

struct VaultWelcomeFlow: View {
    @Binding var finished: Bool
    @State private var step = 0

    private let chapters: [(String, String, String)] = [
        ("A Private Archive", "Catalog every volume you own with museum-grade precision.", "archivebox"),
        ("Cross-Reference", "Query the Open Library corpus by title, author, subject, or ISBN.", "text.book.closed"),
        ("Accession Protocol", "Register new acquisitions via barcode scan or manual entry.", "barcode"),
        ("Reading Chronicle", "Schedule volumes and track your scholarly progress.", "list.bullet.rectangle"),
        ("Open Library", "Metadata and jacket art courtesy of the Internet Archive.", "globe")
    ]

    var body: some View {
        ZStack {
            VaultPalette.parchment.ignoresSafeArea()
            VStack(spacing: 0) {
                HStack {
                    Text("VOL. \(step + 1)")
                        .font(VaultTypography.label(.caption))
                        .tracking(1.5)
                        .foregroundStyle(VaultPalette.slate)
                    Spacer()
                    Button("Dismiss") { finished = true }
                        .font(VaultTypography.label(.subheadline))
                        .foregroundStyle(VaultPalette.gilt)
                }
                .padding(.horizontal, 22)
                .padding(.top, 16)

                CatalogStrip(total: chapters.count, filled: step + 1)
                    .padding(.horizontal, 22)
                    .padding(.top, 12)

                Spacer()

                VStack(spacing: 28) {
                    Image(systemName: chapters[step].2)
                        .font(.system(size: 56, weight: .thin))
                        .foregroundStyle(VaultPalette.midnight)
                        .frame(width: 100, height: 100)
                        .overlay(Rectangle().stroke(VaultPalette.midnight.opacity(0.2), lineWidth: 1))

                    VStack(alignment: .leading, spacing: 12) {
                        Text(chapters[step].0)
                            .font(VaultTypography.masthead(.largeTitle))
                            .foregroundStyle(VaultPalette.ink)
                        VaultRule()
                        Text(chapters[step].1)
                            .font(VaultTypography.ledger(.title3))
                            .foregroundStyle(VaultPalette.slate)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(.horizontal, 28)

                Spacer()

                VaultPrimaryButton(caption: step == chapters.count - 1 ? "Enter the Vault" : "Proceed") {
                    if step < chapters.count - 1 { step += 1 } else { finished = true }
                }
                .padding(.horizontal, 22)
                .padding(.bottom, 28)
            }
        }
    }
}
