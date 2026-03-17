import ARKit
import Foundation
import SceneKit
import simd
import UIKit

final class FaceTrackingCoordinator: NSObject, ARSCNViewDelegate {
    private var glassesNode: SCNNode?
    private var baseGlassesScale = SCNVector3(1, 1, 1)
    private var modelWidthAtBaseScale: Float = 0.1
    private let faceToFrameWidthMultiplier: Float = 0.88

    func renderer(_ renderer: SCNSceneRenderer, nodeFor anchor: ARAnchor) -> SCNNode? {
        guard anchor is ARFaceAnchor else { return nil }

        // We create one face root node and attach the glasses model to it.
        // ARKit keeps this root node synced to the user's face automatically.
        let faceNode = SCNNode()
        let modelNode = loadGlassesNode()
        faceNode.addChildNode(modelNode)
        glassesNode = modelNode
        return faceNode
    }

    func renderer(
        _ renderer: SCNSceneRenderer,
        didUpdate node: SCNNode,
        for anchor: ARAnchor
    ) {
        guard let faceAnchor = anchor as? ARFaceAnchor else { return }

        // Small offset to place glasses slightly in front of the face mesh.
        // This helps avoid clipping into the face surface.
        glassesNode?.position = SCNVector3(0, 0.03, 0.03)

        // PASS 1 FIX: derive face width from the face mesh itself (not only eyes).
        // This gives a direct estimate of the user's face width in meters.
        let faceWidth = measuredFaceWidth(from: faceAnchor)

        // PASS 2 FIX: target glasses width as a percentage of face width.
        // 0.95 means glasses are slightly narrower than full face width.
        let targetFrameWidth = faceWidth * faceToFrameWidthMultiplier
        let scaleRatio = targetFrameWidth / max(modelWidthAtBaseScale, 0.0001)
        let clampedRatio = min(max(scaleRatio, 0.2), 8.0)

        glassesNode?.scale = SCNVector3(
            baseGlassesScale.x * clampedRatio,
            baseGlassesScale.y * clampedRatio,
            baseGlassesScale.z * clampedRatio
        )
    }

    private func loadGlassesNode() -> SCNNode {
        if
            let scene = SCNScene(named: "glasses.usdz"),
            let loadedNode = scene.rootNode.childNodes.first
        {
            // PASS 3 FIX: measure the model width before we apply our manual scale.
            // This avoids accidental double-scaling in calibration math.
            let rawModelWidth = nodeWidth(loadedNode)
            loadedNode.scale = SCNVector3(0.012, 0.012, 0.012)
            baseGlassesScale = loadedNode.scale
            modelWidthAtBaseScale = rawModelWidth * baseGlassesScale.x
            return loadedNode
        }

        // Fallback geometry so the app still demonstrates placement
        // even before you add your own glasses.usdz file.
        let fallbackRoot = SCNNode()

        let leftLens = SCNNode(geometry: SCNBox(width: 0.04, height: 0.025, length: 0.003, chamferRadius: 0.001))
        leftLens.position = SCNVector3(-0.035, 0, 0)

        let rightLens = SCNNode(geometry: SCNBox(width: 0.04, height: 0.025, length: 0.003, chamferRadius: 0.001))
        rightLens.position = SCNVector3(0.035, 0, 0)

        let bridge = SCNNode(geometry: SCNBox(width: 0.02, height: 0.006, length: 0.003, chamferRadius: 0.001))

        let material = SCNMaterial()
        material.diffuse.contents = UIColor.black
        leftLens.geometry?.materials = [material]
        rightLens.geometry?.materials = [material]
        bridge.geometry?.materials = [material]

        fallbackRoot.addChildNode(leftLens)
        fallbackRoot.addChildNode(rightLens)
        fallbackRoot.addChildNode(bridge)
        baseGlassesScale = fallbackRoot.scale
        modelWidthAtBaseScale = nodeWidth(fallbackRoot) * baseGlassesScale.x
        return fallbackRoot
    }

    private func measuredFaceWidth(from faceAnchor: ARFaceAnchor) -> Float {
        let vertices = faceAnchor.geometry.vertices
        guard let firstVertex = vertices.first else { return 0.14 }

        var minX = firstVertex.x
        var maxX = firstVertex.x

        for vertex in vertices {
            minX = min(minX, vertex.x)
            maxX = max(maxX, vertex.x)
        }

        return max(maxX - minX, 0.10)
    }

    private func nodeWidth(_ node: SCNNode) -> Float {
        let mergedNode = node.flattenedClone()
        let bounds = mergedNode.boundingBox
        let width = bounds.max.x - bounds.min.x
        return max(width, 0.001)
    }
}
