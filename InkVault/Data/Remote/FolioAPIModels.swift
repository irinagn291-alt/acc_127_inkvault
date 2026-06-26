import Foundation

struct FolioSearchEnvelope: Decodable, Sendable {
    let numFound: Int?
    let docs: [FolioSearchRow]?
}

struct FolioSearchRow: Decodable, Sendable {
    let key: String?
    let title: String?
    let authorName: [String]?
    let coverI: Int?
    let firstPublishYear: Int?
    let isbn: [String]?
    let subject: [String]?

    enum CodingKeys: String, CodingKey {
        case key, title, isbn, subject
        case authorName = "author_name"
        case coverI = "cover_i"
        case firstPublishYear = "first_publish_year"
    }

    func toBrief() -> FolioBrief? {
        guard let title, !title.isEmpty else { return nil }
        return FolioBrief(
            headline: title,
            scribes: authorName ?? [],
            barcodeDigits: isbn?.first,
            jacketArtId: coverI,
            opusRef: key,
            inauguralYear: firstPublishYear,
            themes: subject
        )
    }
}

struct ThemeWorksEnvelope: Decodable, Sendable {
    let works: [ThemeWorkRow]?
}

struct ThemeWorkRow: Decodable, Sendable {
    let key: String?
    let title: String?
    let coverId: Int?
    let authors: [ThemeScribeRow]?

    enum CodingKeys: String, CodingKey {
        case key, title, authors
        case coverId = "cover_id"
    }

    func toBrief() -> FolioBrief? {
        guard let title, !title.isEmpty else { return nil }
        return FolioBrief(
            headline: title,
            scribes: authors?.compactMap(\.name) ?? [],
            jacketArtId: coverId,
            opusRef: key
        )
    }
}

struct ThemeScribeRow: Decodable, Sendable { let name: String? }

struct BarcodeEditionEnvelope: Decodable, Sendable {
    let title: String?
    let fullTitle: String?
    let covers: [Int]?
    let authors: [EditionScribeRef]?
    let works: [EditionOpusRef]?
    let key: String?
    let isbn10: [String]?
    let isbn13: [String]?
    let byStatement: String?

    enum CodingKeys: String, CodingKey {
        case title, covers, authors, works, key
        case fullTitle = "full_title"
        case isbn10 = "isbn_10"
        case isbn13 = "isbn_13"
        case byStatement = "by_statement"
    }

    func toBrief(fallbackBarcode: String) -> FolioBrief {
        let t = title ?? fullTitle ?? "Untitled volume"
        let parsed: [String] = {
            if let bs = byStatement?.lowercased(), bs.hasPrefix("by ") {
                return String(byStatement!.dropFirst(3))
                    .split(separator: ";")
                    .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                    .filter { !$0.isEmpty }
            }
            return []
        }()
        return FolioBrief(
            headline: t,
            scribes: parsed,
            barcodeDigits: isbn13?.first ?? isbn10?.first ?? fallbackBarcode,
            jacketArtId: covers?.first,
            opusRef: works?.first?.key,
            imprintRef: key
        )
    }
}

struct EditionScribeRef: Decodable, Sendable { let key: String? }
struct EditionOpusRef: Decodable, Sendable { let key: String? }
