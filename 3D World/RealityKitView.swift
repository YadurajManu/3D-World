//
//  RealityKitView.swift
//  3D World
//
//  Created by Assistant on 28/08/25.
//

import SwiftUI
import RealityKit
import ARKit

struct RealityKitView: UIViewRepresentable {
    let photos: [String: UIImage]
    
    func makeUIView(context: Context) -> PhotoSphere3DView {
        let view = PhotoSphere3DView()
        view.setupWith(photos: photos)
        return view
    }
    
    func updateUIView(_ uiView: PhotoSphere3DView, context: Context) {}
}

class PhotoSphere3DView: UIView {
    private var arView: ARView!
    private var cubeEntity: ModelEntity!
    private var rotationX: Float = 0
    private var rotationY: Float = 0
    private var lastPanPoint: CGPoint = .zero
    private var cameraAnchor: AnchorEntity!
    
    func setupWith(photos: [String: UIImage]) {
        setupARView()
        createCubeEnvironment(with: photos)
        setupGestures()
    }
    
    private func setupARView() {
        arView = ARView(frame: bounds)
        arView.automaticallyConfigureSession = false
        
        // Create a basic configuration without world tracking
        let configuration = ARWorldTrackingConfiguration()
        configuration.worldAlignment = .gravity
        arView.session.run(configuration)
        
        addSubview(arView)
        arView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            arView.topAnchor.constraint(equalTo: topAnchor),
            arView.leadingAnchor.constraint(equalTo: leadingAnchor),
            arView.trailingAnchor.constraint(equalTo: trailingAnchor),
            arView.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }
    
    private func createCubeEnvironment(with photos: [String: UIImage]) {
        // Create anchor at origin
        cameraAnchor = AnchorEntity(world: SIMD3<Float>(0, 0, 0))
        
        // Create cube mesh - large enough to surround the user
        let cubeSize: Float = 20.0
        let cubeMesh = MeshResource.generateBox(size: cubeSize)
        
        // Map photos to cube faces in correct order
        let faceOrder = ["East", "West", "Up", "Down", "North", "South"] // RealityKit cube face order
        var materials: [SimpleMaterial] = []
        
        for direction in faceOrder {
            if let image = photos[direction] {
                var material = createMaterialFromImage(image)
                materials.append(material)
            } else {
                // Create a colored material as placeholder
                let color = getPlaceholderColor(for: direction)
                materials.append(SimpleMaterial(color: color, isMetallic: false))
            }
        }
        
        // Create the cube entity
        cubeEntity = ModelEntity(mesh: cubeMesh, materials: materials)
        
        // Position at center and flip to see inside faces
        cubeEntity.position = SIMD3<Float>(0, 0, 0)
        cubeEntity.scale = SIMD3<Float>(-1, 1, 1) // Negative X to flip inside-out
        
        // Add to anchor and scene
        cameraAnchor.addChild(cubeEntity)
        arView.scene.addAnchor(cameraAnchor)
    }
    
    private func createMaterialFromImage(_ image: UIImage) -> SimpleMaterial {
        var material = SimpleMaterial()
        
        if let cgImage = image.cgImage {
            do {
                let texture = try TextureResource.generate(from: cgImage, options: .init(semantic: .color))
                material.color = .init(texture: .init(texture))
                material.roughness = 0.0
                material.metallic = 0.0
            } catch {
                print("Failed to create texture: \(error)")
                material.color = .init(tint: .white)
            }
        } else {
            material.color = .init(tint: .white)
        }
        
        return material
    }
    
    private func getPlaceholderColor(for direction: String) -> UIColor {
        switch direction {
        case "North": return .blue
        case "South": return .green
        case "East": return .red
        case "West": return .orange
        case "Up": return .yellow
        case "Down": return .purple
        default: return .gray
        }
    }
    
    private func setupGestures() {
        let panGesture = UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
        addGestureRecognizer(panGesture)
        
        let pinchGesture = UIPinchGestureRecognizer(target: self, action: #selector(handlePinch(_:)))
        addGestureRecognizer(pinchGesture)
    }
    
    @objc private func handlePan(_ gesture: UIPanGestureRecognizer) {
        let translation = gesture.translation(in: self)
        
        switch gesture.state {
        case .began:
            lastPanPoint = gesture.location(in: self)
        case .changed:
            let deltaX = Float(translation.x) * 0.005
            let deltaY = Float(translation.y) * 0.005
            
            rotationY -= deltaX // Horizontal rotation (yaw)
            rotationX -= deltaY // Vertical rotation (pitch)
            
            // Clamp vertical rotation to prevent flipping
            rotationX = max(-Float.pi/2 + 0.1, min(Float.pi/2 - 0.1, rotationX))
            
            updateCameraRotation()
            gesture.setTranslation(.zero, in: self)
        default:
            break
        }
    }
    
    @objc private func handlePinch(_ gesture: UIPinchGestureRecognizer) {
        // Optional: Implement field of view changes for zoom effect
        gesture.scale = 1.0
    }
    
    private func updateCameraRotation() {
        // Create rotation transform
        let rotationTransform = simd_float4x4(
            rotationAroundY: rotationY
        ) * simd_float4x4(
            rotationAroundX: rotationX
        )
        
        // Apply rotation to the cube (inverse of camera rotation)
        cubeEntity.transform.matrix = rotationTransform
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        arView?.frame = bounds
    }
}

// Helper extension for rotation matrices
extension simd_float4x4 {
    init(rotationAroundX angle: Float) {
        let cos = cosf(angle)
        let sin = sinf(angle)
        self.init(columns: (
            SIMD4<Float>(1, 0, 0, 0),
            SIMD4<Float>(0, cos, sin, 0),
            SIMD4<Float>(0, -sin, cos, 0),
            SIMD4<Float>(0, 0, 0, 1)
        ))
    }
    
    init(rotationAroundY angle: Float) {
        let cos = cosf(angle)
        let sin = sinf(angle)
        self.init(columns: (
            SIMD4<Float>(cos, 0, -sin, 0),
            SIMD4<Float>(0, 1, 0, 0),
            SIMD4<Float>(sin, 0, cos, 0),
            SIMD4<Float>(0, 0, 0, 1)
        ))
    }
    
    init(rotationAroundZ angle: Float) {
        let cos = cosf(angle)
        let sin = sinf(angle)
        self.init(columns: (
            SIMD4<Float>(cos, sin, 0, 0),
            SIMD4<Float>(-sin, cos, 0, 0),
            SIMD4<Float>(0, 0, 1, 0),
            SIMD4<Float>(0, 0, 0, 1)
        ))
    }
}
