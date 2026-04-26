import SwiftUI

extension View {
    @MainActor
    func withPreviewAppState() -> some View {
        environment(LLAppState())
    }

    @MainActor
    func withPreviewAppState(_ appState: LLAppState) -> some View {
        environment(appState)
    }
}
