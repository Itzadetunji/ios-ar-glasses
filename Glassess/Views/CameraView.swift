import SwiftUI

struct CameraView: View {
    @StateObject private var viewModel = CameraViewModel()

    var body: some View {
        VStack(spacing: 12) {
            if viewModel.isFaceTrackingSupported {
                FaceTrackingARView()
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay(alignment: .topLeading) {
                        Text("Face tracking is running")
                            .font(.caption.weight(.semibold))
                            .padding(8)
                            .background(.ultraThinMaterial)
                            .clipShape(Capsule())
                            .padding(12)
                    }
            } else {
                ContentUnavailableView(
                    "Unsupported Device",
                    systemImage: "exclamationmark.triangle.fill",
                    description: Text(viewModel.unsupportedMessage)
                )
            }

            VStack(alignment: .leading, spacing: 6) {
                Text("Checklist")
                    .font(.headline)

                ForEach(viewModel.checklist, id: \.self) { item in
                    Label(item, systemImage: "checkmark.circle")
                        .font(.footnote)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 4)
        }
        .padding()
        .navigationTitle("Camera")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        CameraView()
    }
}
