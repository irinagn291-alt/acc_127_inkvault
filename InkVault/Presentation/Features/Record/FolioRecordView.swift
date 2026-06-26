import SwiftData
import SwiftUI

struct FolioRecordView: View {
    let brief: FolioBrief
    @Environment(\.modelContext) private var ctx
    @State private var volume: ArchiveVolume?
    @State private var merit: Double = 0
    @State private var annotation = ""
    @State private var marginalia = ""
    @State private var commenced = Date()
    @State private var concluded = Date()
    @State private var toast: String?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                heroBlock
                if volume != nil {
                    Label("Accessioned", systemImage: "checkmark.seal")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(VaultPalette.gilt)
                }
                if let toast {
                    Text(toast).font(.footnote).foregroundStyle(VaultPalette.gilt)
                        .padding(10).background(VaultPalette.folio)
                        .overlay(Rectangle().stroke(VaultPalette.gilt.opacity(0.3), lineWidth: 1))
                }
                actionRow
                if let vol = volume {
                    progressSelector(vol)
                    VaultPanel(title: "Merit Score") {
                        Slider(value: $merit, in: 0...5, step: 1).tint(VaultPalette.gilt)
                        Text("\(Int(merit)) of 5").font(.caption).foregroundStyle(VaultPalette.slate)
                    }
                    .onChange(of: merit) { _, v in vol.meritScore = Int(v); vol.revisedAt = .now; try? ctx.save() }
                    VaultPanel(title: "Annotation") {
                        TextEditor(text: $annotation).frame(minHeight: 100)
                            .onChange(of: annotation) { _, t in vol.annotation = t; vol.revisedAt = .now; try? ctx.save() }
                    }
                    VaultPanel(title: "Marginalia") {
                        TextEditor(text: $marginalia).frame(minHeight: 100)
                            .onChange(of: marginalia) { _, t in vol.marginalia = t; vol.revisedAt = .now; try? ctx.save() }
                    }
                    VaultPanel(title: "Dates") {
                        DatePicker("Commenced", selection: $commenced, displayedComponents: .date)
                            .onChange(of: commenced) { _, d in vol.commencedOn = d; vol.revisedAt = .now; try? ctx.save() }
                        DatePicker("Concluded", selection: $concluded, displayedComponents: .date)
                            .onChange(of: concluded) { _, d in vol.concludedOn = d; vol.revisedAt = .now; try? ctx.save() }
                    }
                }
            }
            .padding(18)
        }
        .background(VaultPalette.parchment)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear(perform: bindVolume)
    }

    private var heroBlock: some View {
        HStack(alignment: .top, spacing: 16) {
            JacketThumbnail(url: brief.jacketURL(dim: "L")).frame(width: 110, height: 165)
            VStack(alignment: .leading, spacing: 8) {
                Text(brief.headline).font(VaultTypography.masthead(.title2)).foregroundStyle(VaultPalette.ink)
                Text(brief.scribes.joined(separator: ", "))
                    .font(VaultTypography.ledger(.subheadline)).foregroundStyle(VaultPalette.slate)
                if let y = brief.inauguralYear {
                    Text("First edition \(y)").font(.caption).foregroundStyle(VaultPalette.gilt)
                }
                if let isbn = brief.barcodeDigits {
                    Text("ISBN \(isbn)").font(.caption2).foregroundStyle(VaultPalette.slate)
                }
            }
        }
        .padding(14)
        .background(VaultPalette.folio)
        .overlay(Rectangle().stroke(VaultPalette.midnight.opacity(0.12), lineWidth: 1))
    }

    @ViewBuilder
    private var actionRow: some View {
        if volume == nil {
            HStack(spacing: 10) {
                VaultPrimaryButton(caption: "Accession") { save(chronicle: false) }
                VaultSecondaryButton(caption: "Chronicle") { save(chronicle: true) }
            }
        } else if let vol = volume, !vol.flaggedForChronicle {
            VaultSecondaryButton(caption: "Add to Chronicle") { save(chronicle: true) }
        }
    }

    private func progressSelector(_ vol: ArchiveVolume) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("STATUS").font(VaultTypography.label(.caption)).tracking(1).foregroundStyle(VaultPalette.slate)
            HStack {
                ForEach(VolumeProgress.allCases) { st in
                    Button(st.label) {
                        vol.progress = st; vol.revisedAt = .now; try? ctx.save()
                    }
                    .font(.caption2.weight(.semibold))
                    .padding(.horizontal, 8).padding(.vertical, 6)
                    .background(vol.progress == st ? VaultPalette.midnight : VaultPalette.folio)
                    .foregroundStyle(vol.progress == st ? VaultPalette.parchment : VaultPalette.ink)
                    .overlay(Rectangle().stroke(VaultPalette.midnight.opacity(0.15), lineWidth: 1))
                }
            }
        }
    }

    private func bindVolume() {
        volume = try? VolumeArchiveStore.locate(fingerprint: brief.fingerprint(), ctx: ctx)
        if let v = volume {
            merit = Double(v.meritScore)
            annotation = v.annotation
            marginalia = v.marginalia
            commenced = v.commencedOn ?? .now
            concluded = v.concludedOn ?? .now
        }
    }

    private func save(chronicle: Bool) {
        do {
            let v: ArchiveVolume
            if chronicle { v = try VolumeArchiveStore.enqueueChronicle(brief: brief, ctx: ctx) }
            else { v = try VolumeArchiveStore.accession(brief: brief, ctx: ctx) }
            try ctx.save()
            volume = v
            toast = chronicle ? "Added to chronicle." : "Accessioned to collection."
            bindVolume()
        } catch { toast = error.localizedDescription }
    }
}
