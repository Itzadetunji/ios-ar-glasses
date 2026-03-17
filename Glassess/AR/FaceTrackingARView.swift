import ARKit
import SceneKit
import SwiftUI

struct FaceTrackingARView: UIViewRepresentable {
    func makeCoordinator() -> FaceTrackingCoordinator {
        FaceTrackingCoordinator()
    }

    func makeUIView(context: Context) -> ARSCNView {
        let arView = ARSCNView(frame: .zero)
        arView.delegate = context.coordinator
        arView.automaticallyUpdatesLighting = true
        arView.scene = SCNScene()

        // This starts the front-camera face tracking session.
        // We keep setup here so CameraView stays purely UI-focused.
        let configuration = ARFaceTrackingConfiguration()
        configuration.isLightEstimationEnabled = true
        arView.session.run(configuration, options: [.resetTracking, .removeExistingAnchors])

        return arView
    }

    func updateUIView(_ uiView: ARSCNView, context: Context) {}

    static func dismantleUIView(_ uiView: ARSCNView, coordinator: FaceTrackingCoordinator) {
        uiView.session.pause()
    }
}
