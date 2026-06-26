import SwiftUI

struct InquiryDeskView: View {
    @StateObject private var vm = InquiryViewModel()

    var body: some View {
        NavigationStack {
            InquiryResultsPane(vm: vm, lockedAxis: nil, seedPhrase: nil)
                .navigationTitle("Inquiry Desk")
                .navigationDestination(for: FolioBrief.self) { FolioRecordView(brief: $0) }
        }
    }
}

struct InquiryResultsPane: View {
    @ObservedObject var vm: InquiryViewModel
    let lockedAxis: InquiryAxis?
    let seedPhrase: String?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if lockedAxis == nil {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(InquiryAxis.allCases) { axis in
                                Button { vm.axis = axis } label: {
                                    Text(axis.caption.uppercased())
                                        .font(VaultTypography.label(.caption2))
                                        .tracking(0.5)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 8)
                                        .background(vm.axis == axis ? VaultPalette.midnight : VaultPalette.folio)
                                        .foregroundStyle(vm.axis == axis ? VaultPalette.parchment : VaultPalette.ink)
                                        .overlay(Rectangle().stroke(VaultPalette.midnight.opacity(0.2), lineWidth: 1))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }

                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(VaultPalette.gilt)
                    TextField(placeholder, text: $vm.phrase)
                        .font(VaultTypography.ledger(.body))
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .onSubmit { Task { await vm.executeNow() } }
                }
                .padding(12)
                .background(VaultPalette.folio)
                .overlay(Rectangle().stroke(VaultPalette.midnight.opacity(0.15), lineWidth: 1))

                phaseContent
            }
            .padding(18)
        }
        .background(VaultPalette.parchment)
        .onAppear {
            if let lockedAxis { vm.axis = lockedAxis }
            if let seedPhrase { vm.phrase = seedPhrase; Task { await vm.executeNow() } }
        }
        .onChange(of: vm.phrase) { _, _ in vm.queueInquiry() }
        .onChange(of: vm.axis) { _, _ in if lockedAxis == nil { vm.queueInquiry() } }
    }

    private var placeholder: String {
        switch vm.axis {
        case .omnibus: "Search the entire catalog…"
        case .headline: "Volume title…"
        case .scribe: "Author name…"
        case .theme: "Subject heading…"
        case .barcode: "ISBN digits…"
        }
    }

    @ViewBuilder
    private var phaseContent: some View {
        switch vm.phase {
        case .dormant:
            Text("Submit a query to search the Open Library archive.")
                .font(VaultTypography.ledger(.footnote))
                .foregroundStyle(VaultPalette.slate)
                .padding(.top, 20)
        case .fetching:
            ProgressView("Consulting registers…").frame(maxWidth: .infinity).padding(.top, 30)
        case .vacant:
            VStack(spacing: 8) {
                Image(systemName: "doc.text.magnifyingglass").font(.largeTitle).foregroundStyle(VaultPalette.slate)
                Text("No matching volumes").font(VaultTypography.masthead(.headline))
                Text("Refine your inquiry or try another axis.").font(.footnote).foregroundStyle(VaultPalette.slate)
            }
            .frame(maxWidth: .infinity).padding(.top, 24)
        case .fault(let msg):
            Text(msg).foregroundStyle(VaultPalette.gilt).padding()
        case .populated:
            LazyVStack(spacing: 10) {
                ForEach(vm.findings) { brief in
                    NavigationLink(value: brief) { FolioTile(brief: brief) {} }
                        .buttonStyle(.plain)
                }
            }
        }
    }
}
