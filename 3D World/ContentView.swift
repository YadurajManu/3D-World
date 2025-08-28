//
//  ContentView.swift
//  3D World
//
//  Created by Yaduraj Singh on 28/08/25.
//

import SwiftUI
import RealityKit
import ARKit

struct ContentView: View {
    @StateObject private var photoManager = PhotoManager()
    @State private var capturedPhotos: [String: UIImage] = [:]
    @State private var currentMode: AppMode = .capture
    @State private var currentDirection: PhotoDirection = .north
    @State private var showingCamera = false
    @State private var showingSaveDialog = false
    @State private var showingProjectList = false
    @State private var projectName = ""
    
    enum AppMode {
        case capture, view
    }
    
    enum PhotoDirection: String, CaseIterable {
        case north = "North"
        case south = "South"
        case east = "East"
        case west = "West"
        case up = "Up"
        case down = "Down"
        
        var systemIcon: String {
            switch self {
            case .north: return "arrow.up"
            case .south: return "arrow.down"
            case .east: return "arrow.right"
            case .west: return "arrow.left"
            case .up: return "arrow.up.circle"
            case .down: return "arrow.down.circle"
            }
        }
    }
    
    var body: some View {
        NavigationView {
            VStack {
                if currentMode == .capture {
                    captureView
                } else {
                    realityView
                }
            }
            .navigationTitle("3D World")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Menu {
                        Button("Load Sample Project") {
                            capturedPhotos = photoManager.createSampleProject()
                            currentMode = .view
                        }
                        
                        Button("My Projects") {
                            showingProjectList = true
                        }
                        
                        if !capturedPhotos.isEmpty {
                            Button("Save Project") {
                                showingSaveDialog = true
                            }
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(currentMode == .capture ? "View 3D" : "Capture") {
                        withAnimation {
                            currentMode = currentMode == .capture ? .view : .capture
                        }
                    }
                    .disabled(currentMode == .view && capturedPhotos.count < 6)
                }
            }
        }
    }
    
    var captureView: some View {
        VStack(spacing: 20) {
            Text("Capture Photos for 3D Environment")
                .font(.title2)
                .fontWeight(.semibold)
                .multilineTextAlignment(.center)
            
            Text("Take photos in all 6 directions to create your 3D world")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            // Progress indicator
            HStack {
                ForEach(PhotoDirection.allCases, id: \.self) { direction in
                    VStack {
                        Image(systemName: direction.systemIcon)
                            .foregroundColor(capturedPhotos[direction.rawValue] != nil ? .green : .gray)
                            .font(.title2)
                        Text(direction.rawValue)
                            .font(.caption)
                            .foregroundColor(capturedPhotos[direction.rawValue] != nil ? .green : .gray)
                    }
                }
            }
            .padding()
            
            Spacer()
            
            // Current direction to capture
            VStack(spacing: 15) {
                Text("Next: Capture \(currentDirection.rawValue)")
                    .font(.headline)
                
                Image(systemName: currentDirection.systemIcon)
                    .font(.system(size: 60))
                    .foregroundColor(.blue)
                
                Button("Take Photo") {
                    showingCamera = true
                }
                .buttonStyle(.borderedProminent)
                .font(.title2)
                .disabled(capturedPhotos[currentDirection.rawValue] != nil)
            }
            
            Spacer()
            
            // Reset button
            if !capturedPhotos.isEmpty {
                Button("Reset All Photos") {
                    capturedPhotos.removeAll()
                    currentDirection = .north
                }
                .foregroundColor(.red)
            }
        }
        .padding()
        .sheet(isPresented: $showingCamera) {
            CameraView(direction: currentDirection) { image in
                capturedPhotos[currentDirection.rawValue] = image
                moveToNextDirection()
            }
        }
    }
    
    var realityView: some View {
        VStack {
            if capturedPhotos.count == 6 {
                ZStack {
                    RealityKitView(photos: capturedPhotos)
                        .ignoresSafeArea()
                    
                    // Instructions overlay
                    VStack {
                        HStack {
                            Spacer()
                            VStack(alignment: .trailing) {
                                Text("👆 Drag to look around")
                                    .font(.caption)
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(Color.black.opacity(0.6))
                                    .cornerRadius(8)
                            }
                            .padding()
                        }
                        Spacer()
                    }
                }
            } else {
                VStack(spacing: 20) {
                    Image(systemName: "cube")
                        .font(.system(size: 80))
                        .foregroundColor(.gray)
                    
                    Text("Capture all 6 photos first")
                        .font(.headline)
                        .foregroundColor(.secondary)
                    
                    Text("Or try the sample project from the menu")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
            }
        }
        .sheet(isPresented: $showingSaveDialog) {
            SaveProjectView(projectName: $projectName) { name in
                photoManager.saveProject(name: name, photos: capturedPhotos)
                showingSaveDialog = false
                projectName = ""
            }
        }
        .sheet(isPresented: $showingProjectList) {
            ProjectListView(photoManager: photoManager) { project in
                capturedPhotos = project.photoImages
                currentMode = .view
                showingProjectList = false
            }
        }
    }
    
    private func moveToNextDirection() {
        let directions = PhotoDirection.allCases
        if let currentIndex = directions.firstIndex(of: currentDirection),
           currentIndex < directions.count - 1 {
            currentDirection = directions[currentIndex + 1]
        }
    }
}

#Preview {
    ContentView()
}
