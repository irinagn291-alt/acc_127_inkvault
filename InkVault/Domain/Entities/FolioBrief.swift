import Foundation

struct FolioBrief: Identifiable, Hashable, Sendable {
    var id: String { opusRef ?? "ed:\(imprintRef ?? "")-\(headline)-\(scribes.prefix(1).joined())" }
    var headline: String
    var scribes: [String]
    var barcodeDigits: String?
    var jacketArtId: Int?
    var opusRef: String?
    var imprintRef: String?
    var inauguralYear: Int?
    var themes: [String]?

    func jacketURL(dim: String = "M") -> URL? {
        guard let jacketArtId else { return nil }
        return URL(string: "https://covers.openlibrary.org/b/id/\(jacketArtId)-\(dim).jpg")
    }

    func fingerprint() -> String {
        IdentityFingerprint.key(for: self)
    }
}

enum InquiryAxis: String, CaseIterable, Identifiable, Sendable {
    case omnibus, headline, scribe, theme, barcode
    var id: String { rawValue }
    var caption: String {
        switch self {
        case .omnibus: "All Fields"
        case .headline: "Title"
        case .scribe: "Author"
        case .theme: "Subject"
        case .barcode: "ISBN"
        }
    }
}

struct NotableScribe: Identifiable, Hashable, Sendable {
    var id: String { displayName }
    let displayName: String
    let lookupPhrase: String
    let shelfTag: String
}

enum NotableScribes {
    static let roster: [NotableScribe] = [
        NotableScribe(displayName: "Virginia Woolf", lookupPhrase: "Virginia Woolf", shelfTag: "Modernist"),
        NotableScribe(displayName: "Jorge Luis Borges", lookupPhrase: "Jorge Luis Borges", shelfTag: "Labyrinth"),
        NotableScribe(displayName: "Umberto Eco", lookupPhrase: "Umberto Eco", shelfTag: "Semiotics"),
        NotableScribe(displayName: "Italo Calvino", lookupPhrase: "Italo Calvino", shelfTag: "Fable"),
        NotableScribe(displayName: "W.G. Sebald", lookupPhrase: "W.G. Sebald", shelfTag: "Memory"),
        NotableScribe(displayName: "Susan Sontag", lookupPhrase: "Susan Sontag", shelfTag: "Essay"),
        NotableScribe(displayName: "Albert Camus", lookupPhrase: "Albert Camus", shelfTag: "Existential"),
        NotableScribe(displayName: "Margaret Atwood", lookupPhrase: "Margaret Atwood", shelfTag: "Speculative")
    ]
}
