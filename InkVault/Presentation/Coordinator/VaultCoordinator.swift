import SwiftUI

enum VaultSection: String, CaseIterable, Identifiable {
    case exhibition, inquiry, accession, collection, chronicle, preferences
    var id: String { rawValue }

    var title: String {
        switch self {
        case .exhibition: "Exhibition"
        case .inquiry: "Inquiry Desk"
        case .accession: "Accession"
        case .collection: "Collection"
        case .chronicle: "Chronicle"
        case .preferences: "Preferences"
        }
    }

    var glyph: String {
        switch self {
        case .exhibition: "building.columns"
        case .inquiry: "magnifyingglass"
        case .accession: "barcode.viewfinder"
        case .collection: "books.vertical"
        case .chronicle: "calendar"
        case .preferences: "slider.horizontal.3"
        }
    }
}

struct VaultCoordinator: View {
    @State private var active: VaultSection = .exhibition
    @State private var drawerOpen = false

    var body: some View {
        ZStack(alignment: .leading) {
            VaultPalette.parchment.ignoresSafeArea()
            VStack(spacing: 0) {
                vaultHeader
                VaultRule()
                sectionHost
            }
            if drawerOpen {
                Color.black.opacity(0.35)
                    .ignoresSafeArea()
                    .onTapGesture { withAnimation(.easeOut(duration: 0.2)) { drawerOpen = false } }
                drawerPanel
                    .transition(.move(edge: .leading))
            }
        }
        .animation(.easeOut(duration: 0.22), value: drawerOpen)
    }

    private var vaultHeader: some View {
        HStack(spacing: 14) {
            Button {
                withAnimation(.easeOut(duration: 0.2)) { drawerOpen.toggle() }
            } label: {
                Image(systemName: "line.3.horizontal")
                    .font(.title3.weight(.medium))
                    .foregroundStyle(VaultPalette.midnight)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text("INKVAULT")
                    .font(VaultTypography.label(.caption2))
                    .tracking(2)
                    .foregroundStyle(VaultPalette.gilt)
                Text(active.title)
                    .font(VaultTypography.masthead(.title3))
                    .foregroundStyle(VaultPalette.ink)
            }
            Spacer()
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 14)
        .background(VaultPalette.folio)
    }

    private var drawerPanel: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("ARCHIVE")
                .font(VaultTypography.label(.caption2))
                .tracking(2)
                .foregroundStyle(VaultPalette.gilt)
                .padding(.horizontal, 20)
                .padding(.top, 56)
                .padding(.bottom, 20)
            ForEach(VaultSection.allCases) { section in
                Button {
                    active = section
                    withAnimation(.easeOut(duration: 0.2)) { drawerOpen = false }
                } label: {
                    HStack(spacing: 14) {
                        Image(systemName: section.glyph)
                            .frame(width: 22)
                        Text(section.title)
                            .font(VaultTypography.ledger(.body))
                        Spacer()
                        if active == section {
                            Rectangle()
                                .fill(VaultPalette.gilt)
                                .frame(width: 3, height: 18)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 14)
                    .foregroundStyle(active == section ? VaultPalette.parchment : VaultPalette.parchment.opacity(0.7))
                    .background(active == section ? VaultPalette.slate.opacity(0.4) : Color.clear)
                }
                .buttonStyle(.plain)
            }
            Spacer()
        }
        .frame(width: 260)
        .background(VaultPalette.midnight)
        .ignoresSafeArea()
    }

    @ViewBuilder
    private var sectionHost: some View {
        switch active {
        case .exhibition: ExhibitionHallView()
        case .inquiry: InquiryDeskView()
        case .accession: AccessionScannerView()
        case .collection: CollectionHallView()
        case .chronicle: ChronicleLedgerView()
        case .preferences: PreferencesVaultView()
        }
    }
}
