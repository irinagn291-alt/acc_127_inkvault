import Foundation

enum TrendingCadence: String, Sendable { case daily, weekly }

actor OpenArchiveGateway {
    static let shared = OpenArchiveGateway()

    private let session: URLSession
    private let agent: String

    init(agent: String = "InkVault/1.0 (iOS; +https://openlibrary.org/developers/api)") {
        self.agent = agent
        let cfg = URLSessionConfiguration.default
        cfg.timeoutIntervalForRequest = 25
        cfg.timeoutIntervalForResource = 45
        cfg.waitsForConnectivity = true
        session = URLSession(configuration: cfg)
    }

    private func payload(from url: URL, retry429: Bool = true) async throws -> Data {
        var req = URLRequest(url: url)
        req.cachePolicy = .reloadIgnoringLocalCacheData
        req.setValue("application/json", forHTTPHeaderField: "Accept")
        req.setValue(agent, forHTTPHeaderField: "User-Agent")
        let (data, resp) = try await session.data(for: req)
        guard let http = resp as? HTTPURLResponse else { throw URLError(.badServerResponse) }
        if http.statusCode == 429, retry429 {
            try await Task.sleep(nanoseconds: 1_200_000_000)
            return try await payload(from: url, retry429: false)
        }
        guard (200...299).contains(http.statusCode) else {
            throw NSError(domain: NSURLErrorDomain, code: URLError.badServerResponse.rawValue,
                          userInfo: [NSLocalizedDescriptionKey: "Archive returned HTTP \(http.statusCode)."])
        }
        return data
    }

    func inquire(axis: InquiryAxis, phrase: String, cap: Int = 30) async throws -> [FolioBrief] {
        let trimmed = phrase.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return [] }
        if axis == .barcode { return try await resolveBarcode(trimmed) }
        var parts = URLComponents(string: "https://openlibrary.org/search.json")!
        let field: URLQueryItem = switch axis {
        case .omnibus: URLQueryItem(name: "q", value: trimmed)
        case .headline: URLQueryItem(name: "title", value: trimmed)
        case .scribe: URLQueryItem(name: "author", value: trimmed)
        case .theme: URLQueryItem(name: "subject", value: trimmed)
        case .barcode: URLQueryItem(name: "isbn", value: trimmed)
        }
        parts.queryItems = [field, URLQueryItem(name: "limit", value: String(cap))]
        guard let url = parts.url else { return [] }
        let raw = try await payload(from: url)
        let env = try JSONDecoder().decode(FolioSearchEnvelope.self, from: raw)
        return (env.docs ?? []).compactMap { $0.toBrief() }
    }

    func resolveBarcode(_ raw: String) async throws -> [FolioBrief] {
        let digits = raw.filter(\.isNumber)
        guard digits.count >= 10 else { return [] }
        let url = URL(string: "https://openlibrary.org/isbn/\(digits).json")!
        let raw = try await payload(from: url)
        let edition = try JSONDecoder().decode(BarcodeEditionEnvelope.self, from: raw)
        var brief = edition.toBrief(fallbackBarcode: digits)
        if brief.scribes.isEmpty {
            let names = await resolveScribeNames(refs: edition.authors ?? [])
            if !names.isEmpty {
                brief = FolioBrief(
                    headline: brief.headline, scribes: names,
                    barcodeDigits: brief.barcodeDigits, jacketArtId: brief.jacketArtId,
                    opusRef: brief.opusRef, imprintRef: brief.imprintRef,
                    inauguralYear: brief.inauguralYear, themes: brief.themes
                )
            }
        }
        return [brief]
    }

    private func resolveScribeNames(refs: [EditionScribeRef]) async -> [String] {
        var out: [String] = []
        for ref in refs.prefix(4) {
            guard let key = ref.key, key.hasPrefix("/authors/"),
                  let name = await fetchScribeName(path: key) else { continue }
            out.append(name)
        }
        return out
    }

    private func fetchScribeName(path: String) async -> String? {
        let url = URL(string: "https://openlibrary.org\(path).json")!
        do {
            struct A: Decodable { let name: String? }
            return try JSONDecoder().decode(A.self, from: await payload(from: url)).name
        } catch { return nil }
    }

    func themeVolumes(theme: String, cap: Int = 20) async throws -> [FolioBrief] {
        let enc = theme.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? theme
        let url = URL(string: "https://openlibrary.org/subjects/\(enc).json?limit=\(cap)")!
        let raw = try await payload(from: url)
        let env = try JSONDecoder().decode(ThemeWorksEnvelope.self, from: raw)
        return (env.works ?? []).compactMap { $0.toBrief() }
    }

    func trending(cadence: TrendingCadence) async throws -> [FolioBrief] {
        let url = URL(string: "https://openlibrary.org/trending/\(cadence.rawValue).json?limit=20")!
        do {
            let raw = try await payload(from: url)
            if let list = try decodeTrending(from: raw), !list.isEmpty { return list }
        } catch {}
        let subjects = ["classics", "philosophy", "biography", "poetry", "essays"]
        return try await themeVolumes(theme: subjects.randomElement() ?? "classics")
    }

    private func decodeTrending(from data: Data) throws -> [FolioBrief]? {
        guard let dict = try JSONSerialization.jsonObject(with: data) as? [String: Any] else { return nil }
        if let works = dict["works"] as? [[String: Any]] {
            return works.compactMap { w in
                guard let title = w["title"] as? String, !title.isEmpty else { return nil }
                return FolioBrief(
                    headline: title,
                    scribes: w["author_name"] as? [String] ?? [],
                    jacketArtId: (w["cover_i"] as? NSNumber)?.intValue,
                    opusRef: w["key"] as? String,
                    inauguralYear: (w["first_publish_year"] as? NSNumber)?.intValue,
                    themes: w["subject"] as? [String]
                )
            }
        }
        return nil
    }
}
