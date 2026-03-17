import SwiftUI

struct HomeView: View {
    @StateObject private var viewModel = HomeViewModel()

    var body: some View {
        NavigationStack(path: $viewModel.path) {
            VStack(spacing: 16) {
                Spacer()

                Text("Virtual Glasses")
                    .font(.largeTitle.bold())

                Text("Try glasses frames on your face in real time.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)

                PrimaryActionButton(
                    title: "Use picture from gallery",
                    systemImage: "photo.on.rectangle.angled"
                ) {
                    viewModel.onGalleryTapped()
                }

                PrimaryActionButton(
                    title: "Use your camera",
                    systemImage: "camera.fill"
                ) {
                    viewModel.onCameraTapped()
                }

                Spacer()
            }
            .padding()
            .navigationTitle("Home")
            .navigationBarTitleDisplayMode(.inline)
            .navigationDestination(for: AppRoute.self) { route in
                switch route {
                case .camera:
                    CameraView()
                }
            }
            .alert("Coming soon", isPresented: $viewModel.showComingSoonAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Gallery support will be added in the next version.")
            }
        }
    }
}

#Preview {
    HomeView()
}
