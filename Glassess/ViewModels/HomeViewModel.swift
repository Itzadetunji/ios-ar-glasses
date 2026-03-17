import Combine
import Foundation

@MainActor
final class HomeViewModel: ObservableObject {
    @Published var path: [AppRoute] = []
    @Published var showComingSoonAlert = false

    func onGalleryTapped() {
        showComingSoonAlert = true
    }

    func onCameraTapped() {
        path.append(.camera)
    }
}
