import ARKit
import Combine
import Foundation

@MainActor
final class CameraViewModel: ObservableObject {
    let isFaceTrackingSupported = ARFaceTrackingConfiguration.isSupported

    let checklist = [
        "Use a real iPhone device (Simulator does not support face tracking).",
        "Use the front camera.",
        "Keep your face in good lighting."
    ]

    var unsupportedMessage: String {
        "Face tracking is not available on this device. Please use an iPhone with a TrueDepth front camera."
    }
}
