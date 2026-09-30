import SwiftUI

extension View {
    @MainActor
    func withPreviewAppState() -> some View {
        environment(AppState.preview())
    }

    @MainActor
    func withPreviewAppState(_ appState: AppState) -> some View {
        environment(appState)
    }
}
