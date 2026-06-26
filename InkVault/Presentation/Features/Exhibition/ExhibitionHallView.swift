import SwiftUI

struct ExhibitionHallView: View {
    @State private var dailyBriefs: [FolioBrief] = []
    @State private var weeklyBriefs: [FolioBrief] = []
    @State private var themedRows: [(String, [FolioBrief])] = []
    @State private var loading = false
    @State private var fault: String?
    @State private var path = NavigationPath()

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    Text("Curated exhibitions drawn from the global catalog.")
                        .font(VaultTypography.ledger(.footnote))
                        .foregroundStyle(VaultPalette.slate)
                        .padding(.horizontal, 18)

                    if let fault {
                        Text(fault).font(.footnote).foregroundStyle(VaultPalette.gilt).padding(.horizontal, 18)
                    }
                    if loading && themedRows.isEmpty {
                        ProgressView().frame(maxWidth: .infinity).padding(.top, 40)
                    }
                    shelfRow("Today's Acquisitions", dailyBriefs)
                    shelfRow("Weekly Notables", weeklyBriefs)
                    ForEach(themedRows, id: \.0) { title, items in shelfRow(title, items) }
                    scribeGallery
                }
                .padding(.vertical, 12)
            }
            .background(VaultPalette.parchment)
            .navigationDestination(for: FolioBrief.self) { FolioRecordView(brief: $0) }
            .navigationDestination(for: String.self) { ScribeInquiryView(phrase: $0) }
            .task { await loadExhibits() }
        }
    }

    private func shelfRow(_ title: String, _ items: [FolioBrief]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title.uppercased())
                .font(VaultTypography.label(.caption))
                .tracking(1)
                .foregroundStyle(VaultPalette.midnight)
                .padding(.horizontal, 18)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(items) { brief in
                        Button { path.append(brief) } label: {
                            VStack(alignment: .leading, spacing: 6) {
                                JacketThumbnail(url: brief.jacketURL(dim: "M"))
                                    .frame(width: 110, height: 165)
                                Text(brief.headline)
                                    .font(VaultTypography.ledger(.caption2))
                                    .foregroundStyle(VaultPalette.ink)
                                    .lineLimit(2)
                                    .frame(width: 110, alignment: .leading)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 18)
            }
        }
    }

    private var scribeGallery: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("NOTABLE SCRIBES")
                .font(VaultTypography.label(.caption))
                .tracking(1)
                .foregroundStyle(VaultPalette.midnight)
                .padding(.horizontal, 18)
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                ForEach(NotableScribes.roster) { scribe in
                    Button { path.append(scribe.lookupPhrase) } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(scribe.displayName)
                                .font(VaultTypography.masthead(.subheadline))
                                .foregroundStyle(VaultPalette.ink)
                            Text(scribe.shelfTag)
                                .font(VaultTypography.label(.caption2))
                                .foregroundStyle(VaultPalette.gilt)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(12)
                        .background(VaultPalette.folio)
                        .overlay(Rectangle().stroke(VaultPalette.midnight.opacity(0.1), lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 18)
        }
    }

    private func loadExhibits() async {
        guard !loading else { return }
        loading = true; fault = nil
        do {
            async let d = OpenArchiveGateway.shared.trending(cadence: .daily)
            async let w = OpenArchiveGateway.shared.trending(cadence: .weekly)
            let themes = [("Rare Editions", "rare_books"), ("Manuscripts", "manuscripts"), ("Antiquarian", "antiquarian")]
            var rows: [(String, [FolioBrief])] = []
            for (label, subject) in themes {
                rows.append((label, try await OpenArchiveGateway.shared.themeVolumes(theme: subject)))
            }
            dailyBriefs = try await d
            weeklyBriefs = try await w
            themedRows = rows
        } catch { fault = error.localizedDescription }
        loading = false
    }
}

struct ScribeInquiryView: View {
    let phrase: String
    @StateObject private var vm = InquiryViewModel()

    var body: some View {
        InquiryResultsPane(vm: vm, lockedAxis: .scribe, seedPhrase: phrase)
            .navigationTitle("Scribe Inquiry")
            .navigationBarTitleDisplayMode(.inline)
    }
}
