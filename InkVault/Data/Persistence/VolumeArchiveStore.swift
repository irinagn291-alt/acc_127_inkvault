import Foundation
import SwiftData

enum VolumeArchiveStore: Sendable {
    static func locate(fingerprint: String, ctx: ModelContext) throws -> ArchiveVolume? {
        var d = FetchDescriptor<ArchiveVolume>(predicate: #Predicate { $0.fingerprint == fingerprint })
        d.fetchLimit = 1
        return try ctx.fetch(d).first
    }

    static func nextChronicleRank(ctx: ModelContext) throws -> Int {
        var d = FetchDescriptor<ArchiveVolume>(
            predicate: #Predicate { $0.flaggedForChronicle == true },
            sortBy: [SortDescriptor(\.chronicleRank, order: .reverse)]
        )
        d.fetchLimit = 1
        return (try ctx.fetch(d).first?.chronicleRank ?? -1) + 1
    }

    static func accession(brief: FolioBrief, ctx: ModelContext) throws -> ArchiveVolume {
        let fp = brief.fingerprint()
        if let existing = try locate(fingerprint: fp, ctx: ctx) {
            existing.absorb(brief: brief)
            return existing
        }
        let vol = ArchiveVolume(
            fingerprint: fp,
            headline: brief.headline,
            scribeLine: brief.scribes.joined(separator: "\n"),
            barcodeDigits: brief.barcodeDigits,
            opusRef: brief.opusRef,
            imprintRef: brief.imprintRef,
            jacketArtId: brief.jacketArtId,
            inauguralYear: brief.inauguralYear
        )
        ctx.insert(vol)
        return vol
    }

    static func enqueueChronicle(brief: FolioBrief, ctx: ModelContext) throws -> ArchiveVolume {
        let vol = try accession(brief: brief, ctx: ctx)
        if !vol.flaggedForChronicle {
            vol.flaggedForChronicle = true
            vol.chronicleRank = try nextChronicleRank(ctx: ctx)
        }
        vol.revisedAt = .now
        return vol
    }

    static func dequeueChronicle(_ vol: ArchiveVolume, ctx: ModelContext) {
        vol.flaggedForChronicle = false
        vol.scheduledOn = nil
        vol.revisedAt = .now
    }

    static func purgeAll(ctx: ModelContext) throws {
        try ctx.fetch(FetchDescriptor<ArchiveVolume>()).forEach { ctx.delete($0) }
    }
}
