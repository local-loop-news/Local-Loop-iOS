import SwiftUI

struct RemoteArticleImage: View {
    enum LoadState: Equatable {
        case idle
        case loading
        case success
        case failure
    }

    let imageURL: URL
    let cornerRadius: CGFloat
    let onStateChange: ((LoadState) -> Void)?

    @State private var lastReportedState: LoadState = .idle

    var body: some View {
        AsyncImage(url: imageURL, transaction: Transaction(animation: .easeInOut(duration: 0.2))) { phase in
            switch phase {
            case .empty:
                placeholder
                    .task {
                        reportState(.loading)
                    }

            case let .success(image):
                image
                    .resizable()
                    .scaledToFill()
                    .transition(.opacity)
                    .onAppear {
                        reportState(.success)
                    }

            case .failure:
                placeholder
                    .overlay {
                        Image(systemName: "photo")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundStyle(LLColor.textPlaceholder)
                    }
                    .onAppear {
                        reportState(.failure)
                    }

            @unknown default:
                placeholder
                    .onAppear {
                        reportState(.failure)
                    }
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        .hotReloadable()
    }

    private var placeholder: some View {
        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            .fill(LLColor.fillSubtle)
    }

    private func reportState(_ state: LoadState) {
        guard state != lastReportedState else {
            return
        }

        lastReportedState = state
        onStateChange?(state)
    }
}
