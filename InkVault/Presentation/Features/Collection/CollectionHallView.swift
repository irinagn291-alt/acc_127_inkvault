import SwiftData
import SwiftUI

struct CollectionHallView: View {
    @Query(sort: \ArchiveVolume.accessionedAt, order: .reverse) private var volumes: [ArchiveVolume]

    var body: some View {
        NavigationStack {
            Group {
                if volumes.isEmpty { emptyState }
                else {
                    ScrollView {
                        LazyVStack(alignment: .leading, spacing: 20) {
                            ForEach(VolumeProgress.allCases) { status in
                                let subset = volumes.filter { $0.progress == status }
                                if !subset.isEmpty { baySection(status.label, subset) }
                            }
                        }
                        .padding(18)
                    }
                }
            }
            .background(VaultPalette.parchment)
            .navigationDestination(for: FolioBrief.self) { FolioRecordView(brief: $0) }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "archivebox")
                .font(.system(size: 48, weight: .thin))
                .foregroundStyle(VaultPalette.slate)
            Text("Collection Empty")
                .font(VaultTypography.masthead(.title2))
            Text("Accession volumes from Exhibition, Inquiry, or Accession.")
                .font(VaultTypography.ledger(.footnote))
                .foregroundStyle(VaultPalette.slate)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func baySection(_ title: String, _ subset: [ArchiveVolume]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title.uppercased())
                .font(VaultTypography.label(.caption))
                .tracking(1)
                .foregroundStyle(VaultPalette.gilt)
            ForEach(subset) { vol in
                NavigationLink(value: vol.asBrief()) {
                    HStack(spacing: 12) {
                        JacketThumbnail(url: vol.jacketURL(dim: "S"))
                            .frame(width: 44, height: 66)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(vol.headline)
                                .font(VaultTypography.masthead(.subheadline))
                                .foregroundStyle(VaultPalette.ink)
                                .lineLimit(2)
                            Text(vol.scribeLine.replacingOccurrences(of: "\n", with: ", "))
                                .font(VaultTypography.ledger(.caption))
                                .foregroundStyle(VaultPalette.slate)
                                .lineLimit(1)
                        }
                        Spacer()
                    }
                    .padding(10)
                    .background(VaultPalette.folio)
                    .overlay(Rectangle().stroke(VaultPalette.midnight.opacity(0.08), lineWidth: 1))
                }
                .buttonStyle(.plain)
            }
        }
    }
}

extension ArchiveVolume {
    func asBrief() -> FolioBrief {
        FolioBrief(
            headline: headline,
            scribes: scribeNames,
            barcodeDigits: barcodeDigits,
            jacketArtId: jacketArtId,
            opusRef: opusRef,
            imprintRef: imprintRef,
            inauguralYear: inauguralYear
        )
    }
}
