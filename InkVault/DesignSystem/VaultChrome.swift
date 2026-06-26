import SwiftUI

struct VaultRule: View {
    var body: some View {
        Rectangle()
            .fill(VaultPalette.slate.opacity(0.25))
            .frame(height: VaultPalette.ruleWeight)
    }
}

struct VaultPanel<Content: View>: View {
    let title: String?
    @ViewBuilder var content: Content

    init(title: String? = nil, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let title {
                Text(title.uppercased())
                    .font(VaultTypography.label(.caption2))
                    .tracking(1.2)
                    .foregroundStyle(VaultPalette.slate)
            }
            content
        }
        .padding(14)
        .background(VaultPalette.folio)
        .overlay(Rectangle().stroke(VaultPalette.midnight.opacity(0.12), lineWidth: VaultPalette.ruleWeight))
    }
}

struct VaultPrimaryButton: View {
    let caption: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(caption.uppercased())
                .font(VaultTypography.label(.subheadline))
                .tracking(1)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(VaultPalette.midnight)
                .foregroundStyle(VaultPalette.parchment)
        }
        .buttonStyle(.plain)
    }
}

struct VaultSecondaryButton: View {
    let caption: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(caption.uppercased())
                .font(VaultTypography.label(.subheadline))
                .tracking(0.8)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .overlay(Rectangle().stroke(VaultPalette.midnight, lineWidth: 1.5))
                .foregroundStyle(VaultPalette.midnight)
        }
        .buttonStyle(.plain)
    }
}

struct JacketThumbnail: View {
    let url: URL?
    var edge: CGFloat = VaultPalette.cornerSharp

    var body: some View {
        Group {
            if let url {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let img): img.resizable().scaledToFill()
                    case .empty: ProgressView().tint(VaultPalette.gilt)
                    default: placeholder
                    }
                }
            } else { placeholder }
        }
        .frame(minWidth: 0, maxWidth: .infinity, minHeight: 0, maxHeight: .infinity)
        .clipped()
        .overlay(Rectangle().stroke(VaultPalette.midnight.opacity(0.15), lineWidth: 1))
    }

    private var placeholder: some View {
        ZStack {
            VaultPalette.slate.opacity(0.12)
            Image(systemName: "book.closed")
                .font(.title3)
                .foregroundStyle(VaultPalette.slate.opacity(0.5))
        }
    }
}

struct FolioTile: View {
    let brief: FolioBrief
    let tap: () -> Void

    var body: some View {
        Button(action: tap) {
            HStack(alignment: .top, spacing: 12) {
                JacketThumbnail(url: brief.jacketURL(dim: "S"))
                    .frame(width: 48, height: 72)
                VStack(alignment: .leading, spacing: 4) {
                    Text(brief.headline)
                        .font(VaultTypography.masthead(.subheadline))
                        .foregroundStyle(VaultPalette.ink)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                    Text(brief.scribes.joined(separator: ", "))
                        .font(VaultTypography.ledger(.caption))
                        .foregroundStyle(VaultPalette.slate)
                        .lineLimit(1)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(VaultPalette.gilt)
            }
            .padding(12)
            .background(VaultPalette.folio)
            .overlay(Rectangle().stroke(VaultPalette.midnight.opacity(0.1), lineWidth: 1))
        }
        .buttonStyle(.plain)
    }
}

struct CatalogStrip: View {
    let total: Int
    let filled: Int

    var body: some View {
        HStack(spacing: 3) {
            ForEach(0..<total, id: \.self) { i in
                Rectangle()
                    .fill(i < filled ? VaultPalette.gilt : VaultPalette.slate.opacity(0.2))
                    .frame(height: 4)
            }
        }
    }
}
