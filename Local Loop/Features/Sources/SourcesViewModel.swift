import Foundation
import Observation
import SwiftUI

@MainActor
@Observable
final class SourcesViewModel {
    @ObservationIgnored private let backendService: any LLBackendService
    @ObservationIgnored private let preferencesStore: SourcePreferencesStore
    @ObservationIgnored private let analytics: any AnalyticsClient

    var isLoading = false
    var errorMessage: String?
    var sections: [SourceSection] = []

    init() {
        self.backendService = LLBackendServiceFactory.makeDefault()
        self.preferencesStore = SourcePreferencesStore()
        self.analytics = LLAnalyticsFactory.makeDefault()
    }

    init(
        backendService: (any LLBackendService)? = nil,
        preferencesStore: SourcePreferencesStore,
        analytics: (any AnalyticsClient)? = nil
    ) {
        self.backendService = backendService ?? LLBackendServiceFactory.makeDefault()
        self.preferencesStore = preferencesStore
        self.analytics = analytics ?? LLAnalyticsFactory.makeDefault()
    }

    func loadIfNeeded(marketID: String) async {
        if sections.isEmpty {
            await loadSources(force: true, marketID: marketID)
        }
    }

    func refresh(marketID: String) async {
        await loadSources(force: true, marketID: marketID)
    }

    func bindingForToggle(sourceID: String) -> Binding<Bool> {
        Binding(
            get: {
                self.isSourceEnabled(sourceID: sourceID)
            },
            set: { isEnabled in
                self.setSourceEnabled(sourceID: sourceID, isEnabled: isEnabled)
            }
        )
    }

    private func loadSources(force: Bool, marketID: String) async {
        if isLoading {
            return
        }

        if !force, !sections.isEmpty {
            return
        }

        isLoading = true
        defer { isLoading = false }

        do {
            let response = try await backendService.fetchSources(market: marketID)
            sections = SourceSectionBuilder.buildSections(from: response.sources)
            errorMessage = nil
        } catch {
            errorMessage = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
        }
    }

    private func isSourceEnabled(sourceID: String) -> Bool {
        preferencesStore.isEnabled(sourceID: sourceID)
    }

    private func setSourceEnabled(sourceID: String, isEnabled: Bool) {
        preferencesStore.setEnabled(sourceID: sourceID, isEnabled: isEnabled)
        analytics.track(.sourceToggled(sourceID: sourceID, enabled: isEnabled))
    }
}

struct SourceSection: Identifiable {
    let id: String
    let title: String
    let sources: [SourceItem]
}

struct SourceItem: Identifiable {
    let id: String
    let name: String
    let kindDisplayName: String
}

private enum SourceKindSectionOrder {
    static let orderedKinds = ["newspaper", "digital", "tv", "wire", "alt-weekly"]

    static func title(for kind: String) -> String {
        switch kind {
        case "tv":
            return "Television"
        case "newspaper":
            return "Newspapers"
        case "digital":
            return "Digital"
        case "wire":
            return "Wire"
        case "alt-weekly":
            return "Alternative Weekly"
        default:
            return kind.capitalized
        }
    }

    static func rowLabel(for kind: String) -> String {
        switch kind {
        case "tv":
            return "TV"
        case "newspaper":
            return "Newspaper"
        case "digital":
            return "Digital"
        case "wire":
            return "Wire"
        case "alt-weekly":
            return "Alt Weekly"
        default:
            return kind.capitalized
        }
    }
}

private enum SourceSectionBuilder {
    static func buildSections(from sources: [LLSourceDTO]) -> [SourceSection] {
        let grouped = Dictionary(grouping: sources, by: \.kind)

        let orderedKinds = SourceKindSectionOrder.orderedKinds.filter { grouped[$0] != nil } +
            grouped.keys.filter { SourceKindSectionOrder.orderedKinds.contains($0) == false }.sorted()

        return orderedKinds.compactMap { kind in
            guard let kindSources = grouped[kind], !kindSources.isEmpty else {
                return nil
            }

            let rows = kindSources
                .sorted(by: { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending })
                .map {
                    SourceItem(
                        id: $0.id,
                        name: $0.name,
                        kindDisplayName: SourceKindSectionOrder.rowLabel(for: kind)
                    )
                }

            return SourceSection(
                id: kind,
                title: SourceKindSectionOrder.title(for: kind),
                sources: rows
            )
        }
    }
}

struct SourcePreferencesStore {
    static let changeVersionKey = "sources.enabled.version"

    private let defaults: UserDefaults
    private let keyPrefix = "sources.enabled."

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func isEnabled(sourceID: String) -> Bool {
        let key = keyPrefix + sourceID
        if defaults.object(forKey: key) == nil {
            return true
        }

        return defaults.bool(forKey: key)
    }

    func setEnabled(sourceID: String, isEnabled: Bool) {
        let key = keyPrefix + sourceID
        defaults.set(isEnabled, forKey: key)

        let nextVersion = defaults.integer(forKey: Self.changeVersionKey) + 1
        defaults.set(nextVersion, forKey: Self.changeVersionKey)
    }
}
