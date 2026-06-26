import Foundation
import SwiftUI

enum InquiryPhase: Equatable {
    case dormant, fetching, vacant, populated, fault(String)
}

@MainActor
final class InquiryViewModel: ObservableObject {
    @Published var phrase = ""
    @Published var axis: InquiryAxis = .omnibus
    @Published var findings: [FolioBrief] = []
    @Published var phase: InquiryPhase = .dormant
    private var debounce: Task<Void, Never>?

    func queueInquiry() {
        debounce?.cancel()
        let q = phrase
        let a = axis
        if q.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            findings = []; phase = .dormant; return
        }
        phase = .fetching
        debounce = Task {
            try? await Task.sleep(nanoseconds: 450_000_000)
            guard !Task.isCancelled else { return }
            await execute(phrase: q, axis: a)
        }
    }

    func executeNow() async {
        debounce?.cancel()
        let q = phrase
        let a = axis
        if q.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            findings = []; phase = .dormant; return
        }
        phase = .fetching
        await execute(phrase: q, axis: a)
    }

    private func execute(phrase: String, axis: InquiryAxis) async {
        do {
            let list = try await OpenArchiveGateway.shared.inquire(axis: axis, phrase: phrase)
            findings = list
            phase = list.isEmpty ? .vacant : .populated
        } catch {
            phase = .fault(error.localizedDescription)
        }
    }
}
