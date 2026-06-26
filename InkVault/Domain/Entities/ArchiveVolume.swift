import Foundation
import SwiftData

@Model
final class ArchiveVolume {
    @Attribute(.unique) var fingerprint: String
    var headline: String
    var scribeLine: String
    var barcodeDigits: String?
    var opusRef: String?
    var imprintRef: String?
    var jacketArtId: Int?
    var inauguralYear: Int?
    var progressRaw: String
    var meritScore: Int
    var annotation: String
    var marginalia: String
    var commencedOn: Date?
    var concludedOn: Date?
    var accessionedAt: Date
    var revisedAt: Date
    var flaggedForChronicle: Bool
    var scheduledOn: Date?
    var chronicleRank: Int

    init(
        fingerprint: String,
        headline: String,
        scribeLine: String,
        barcodeDigits: String? = nil,
        opusRef: String? = nil,
        imprintRef: String? = nil,
        jacketArtId: Int? = nil,
        inauguralYear: Int? = nil,
        progress: VolumeProgress = .queued,
        meritScore: Int = 0,
        annotation: String = "",
        marginalia: String = "",
        commencedOn: Date? = nil,
        concludedOn: Date? = nil,
        accessionedAt: Date = .now,
        revisedAt: Date = .now,
        flaggedForChronicle: Bool = false,
        scheduledOn: Date? = nil,
        chronicleRank: Int = 0
    ) {
        self.fingerprint = fingerprint
        self.headline = headline
        self.scribeLine = scribeLine
        self.barcodeDigits = barcodeDigits
        self.opusRef = opusRef
        self.imprintRef = imprintRef
        self.jacketArtId = jacketArtId
        self.inauguralYear = inauguralYear
        self.progressRaw = progress.rawValue
        self.meritScore = meritScore
        self.annotation = annotation
        self.marginalia = marginalia
        self.commencedOn = commencedOn
        self.concludedOn = concludedOn
        self.accessionedAt = accessionedAt
        self.revisedAt = revisedAt
        self.flaggedForChronicle = flaggedForChronicle
        self.scheduledOn = scheduledOn
        self.chronicleRank = chronicleRank
    }

    var progress: VolumeProgress {
        get { VolumeProgress(rawValue: progressRaw) ?? .queued }
        set { progressRaw = newValue.rawValue }
    }

    var scribeNames: [String] {
        scribeLine.split(separator: "\n").map(String.init)
    }

    func absorb(brief: FolioBrief) {
        headline = brief.headline
        scribeLine = brief.scribes.joined(separator: "\n")
        barcodeDigits = brief.barcodeDigits ?? barcodeDigits
        opusRef = brief.opusRef ?? opusRef
        imprintRef = brief.imprintRef ?? imprintRef
        jacketArtId = brief.jacketArtId ?? jacketArtId
        inauguralYear = brief.inauguralYear ?? inauguralYear
        revisedAt = .now
    }

    func jacketURL(dim: String = "M") -> URL? {
        guard let jacketArtId else { return nil }
        return URL(string: "https://covers.openlibrary.org/b/id/\(jacketArtId)-\(dim).jpg")
    }
}
