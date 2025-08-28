//
//  PhotoManager.swift
//  3D World
//
//  Created by Assistant on 28/08/25.
//

import SwiftUI
import Photos

class PhotoManager: ObservableObject {
    @Published var savedProjects: [PhotoProject] = []
    
    struct PhotoProject: Identifiable, Codable {
        let id = UUID()
        let name: String
        let createdDate: Date
        let photos: [String: Data] // Direction -> Image Data
        
        var photoImages: [String: UIImage] {
            var images: [String: UIImage] = [:]
            for (direction, data) in photos {
                if let image = UIImage(data: data) {
                    images[direction] = image
                }
            }
            return images
        }
    }
    
    init() {
        loadProjects()
    }
    
    func saveProject(name: String, photos: [String: UIImage]) {
        var photoData: [String: Data] = [:]
        
        for (direction, image) in photos {
            if let data = image.jpegData(compressionQuality: 0.8) {
                photoData[direction] = data
            }
        }
        
        let project = PhotoProject(
            name: name,
            createdDate: Date(),
            photos: photoData
        )
        
        savedProjects.append(project)
        saveProjects()
    }
    
    func deleteProject(_ project: PhotoProject) {
        savedProjects.removeAll { $0.id == project.id }
        saveProjects()
    }
    
    private func saveProjects() {
        if let data = try? JSONEncoder().encode(savedProjects) {
            UserDefaults.standard.set(data, forKey: "SavedPhotoProjects")
        }
    }
    
    private func loadProjects() {
        if let data = UserDefaults.standard.data(forKey: "SavedPhotoProjects"),
           let projects = try? JSONDecoder().decode([PhotoProject].self, from: data) {
            savedProjects = projects
        }
    }
    
    // Create sample project for testing
    func createSampleProject() -> [String: UIImage] {
        var samplePhotos: [String: UIImage] = [:]
        
        let directions = ["North", "South", "East", "West", "Up", "Down"]
        let colors: [UIColor] = [.blue, .green, .red, .orange, .yellow, .purple]
        
        for (index, direction) in directions.enumerated() {
            samplePhotos[direction] = createSampleImage(color: colors[index], text: direction)
        }
        
        return samplePhotos
    }
    
    private func createSampleImage(color: UIColor, text: String) -> UIImage {
        let size = CGSize(width: 1024, height: 1024)
        let renderer = UIGraphicsImageRenderer(size: size)
        
        return renderer.image { context in
            // Fill background
            color.setFill()
            context.fill(CGRect(origin: .zero, size: size))
            
            // Add text
            let attributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.boldSystemFont(ofSize: 120),
                .foregroundColor: UIColor.white,
                .strokeColor: UIColor.black,
                .strokeWidth: -3
            ]
            
            let textSize = text.size(withAttributes: attributes)
            let textRect = CGRect(
                x: (size.width - textSize.width) / 2,
                y: (size.height - textSize.height) / 2,
                width: textSize.width,
                height: textSize.height
            )
            
            text.draw(in: textRect, withAttributes: attributes)
            
            // Add some pattern for visual interest
            UIColor.white.withAlphaComponent(0.2).setFill()
            for i in stride(from: 0, to: Int(size.width), by: 100) {
                for j in stride(from: 0, to: Int(size.height), by: 100) {
                    if (i + j) % 200 == 0 {
                        context.fill(CGRect(x: i, y: j, width: 50, height: 50))
                    }
                }
            }
        }
    }
}
