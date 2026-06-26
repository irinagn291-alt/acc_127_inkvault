import SwiftData
import SwiftUI

struct ChronicleLedgerView: View {
    @Environment(\.modelContext) private var ctx
    @Query(filter: #Predicate<ArchiveVolume> { $0.flaggedForChronicle == true },
           sort: \ArchiveVolume.chronicleRank) private var scheduled: [ArchiveVolume]
    @State private var reordering = EditMode.inactive

    var body: some View {
        NavigationStack {
            Group {
                if scheduled.isEmpty {
                    VStack(spacing: 14) {
                        Image(systemName: "calendar.badge.clock")
                            .font(.largeTitle).foregroundStyle(VaultPalette.slate)
                        Text("Chronicle Vacant")
                            .font(VaultTypography.masthead(.title2))
                        Text("Flag volumes for chronicle from their record page.")
                            .font(.footnote).foregroundStyle(VaultPalette.slate)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List {
                        ForEach(scheduled) { vol in
                            HStack(alignment: .top, spacing: 12) {
                                JacketThumbnail(url: vol.jacketURL(dim: "S"))
                                    .frame(width: 48, height: 72)
                                VStack(alignment: .leading, spacing: 8) {
                                    Text(vol.headline).font(VaultTypography.masthead(.headline))
                                    Text(vol.scribeLine.replacingOccurrences(of: "\n", with: ", "))
                                        .font(.caption).foregroundStyle(VaultPalette.slate)
                                    DatePicker("Scheduled", selection: Binding(
                                        get: { vol.scheduledOn ?? .now },
                                        set: { vol.scheduledOn = $0; vol.revisedAt = .now; try? ctx.save() }
                                    ), displayedComponents: .date)
                                    .font(.caption)
                                    HStack(spacing: 8) {
                                        Button("Begin Study") {
                                            vol.progress = .inProgress; vol.revisedAt = .now; try? ctx.save()
                                        }.buttonStyle(.bordered).font(.caption)
                                        Button("Complete") {
                                            vol.progress = .completed; vol.concludedOn = .now; vol.revisedAt = .now; try? ctx.save()
                                        }.buttonStyle(.borderedProminent).tint(VaultPalette.midnight).font(.caption)
                                        Button(role: .destructive) {
                                            VolumeArchiveStore.dequeueChronicle(vol, ctx: ctx); try? ctx.save()
                                        } label: { Image(systemName: "trash") }
                                        .buttonStyle(.borderless).font(.caption)
                                    }
                                }
                            }
                            .listRowBackground(VaultPalette.folio)
                        }
                        .onMove(perform: shift)
                    }
                    .listStyle(.plain)
                }
            }
            .background(VaultPalette.parchment)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(reordering == .active ? "Done" : "Reorder") {
                        reordering = reordering == .active ? .inactive : .active
                    }
                }
            }
            .environment(\.editMode, $reordering)
        }
    }

    private func shift(from: IndexSet, to: Int) {
        var copy = scheduled
        copy.move(fromOffsets: from, toOffset: to)
        for (i, vol) in copy.enumerated() { vol.chronicleRank = i }
        try? ctx.save()
    }
}
