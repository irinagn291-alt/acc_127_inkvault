import Foundation

enum IdentityFingerprint: Sendable {
    static func key(for brief: FolioBrief) -> String {
        if let isbn = brief.barcodeDigits, !isbn.isEmpty {
            let digits = isbn.filter(\.isNumber)
            if digits.count >= 10 { return "isbn:\(digits)" }
        }
        if let opusRef = brief.opusRef, !opusRef.isEmpty { return "work:\(opusRef)" }
        let scribeKey = brief.scribes.map { $0.lowercased() }.sorted().joined(separator: "|")
        return "title:\(brief.headline.lowercased())|scribes:\(scribeKey)"
    }
}
