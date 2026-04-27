import SwiftUI

extension View {
    @MainActor
    func withPreviewAppState() -> some View {
        environment(AppState())
    }

    @MainActor
    func withPreviewAppState(_ appState: AppState) -> some View {
        environment(appState)
    }
}
