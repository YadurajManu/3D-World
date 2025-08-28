//
//  ProjectViews.swift
//  3D World
//
//  Created by Assistant on 28/08/25.
//

import SwiftUI

struct SaveProjectView: View {
    @Binding var projectName: String
    let onSave: (String) -> Void
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Text("Save Your 3D World")
                    .font(.title2)
                    .fontWeight(.semibold)
                
                Text("Give your project a name to save it for later")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                
                TextField("Project Name", text: $projectName)
                    .textFieldStyle(.roundedBorder)
                    .padding(.horizontal)
                
                Spacer()
                
                Button("Save Project") {
                    if !projectName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        onSave(projectName.trimmingCharacters(in: .whitespacesAndNewlines))
                    }
                }
                .buttonStyle(.borderedProminent)
                .disabled(projectName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                
                Button("Cancel") {
                    dismiss()
                }
                .foregroundColor(.secondary)
            }
            .padding()
            .navigationTitle("Save Project")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden()
        }
    }
}

struct ProjectListView: View {
    @ObservedObject var photoManager: PhotoManager
    let onProjectSelected: (PhotoManager.PhotoProject) -> Void
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            Group {
                if photoManager.savedProjects.isEmpty {
                    VStack(spacing: 20) {
                        Image(systemName: "folder")
                            .font(.system(size: 60))
                            .foregroundColor(.gray)
                        
                        Text("No Saved Projects")
                            .font(.title2)
                            .fontWeight(.semibold)
                        
                        Text("Capture photos and save them as projects to see them here")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }
                } else {
                    List {
                        ForEach(photoManager.savedProjects) { project in
                            ProjectRow(project: project) {
                                onProjectSelected(project)
                            }
                        }
                        .onDelete { indexSet in
                            for index in indexSet {
                                photoManager.deleteProject(photoManager.savedProjects[index])
                            }
                        }
                    }
                }
            }
            .navigationTitle("My Projects")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct ProjectRow: View {
    let project: PhotoManager.PhotoProject
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(project.name)
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    Text(project.createdDate, style: .date)
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Text("\(project.photos.count) photos")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                // Preview thumbnails
                HStack(spacing: 2) {
                    ForEach(Array(project.photos.keys.prefix(3)), id: \.self) { direction in
                        if let data = project.photos[direction],
                           let image = UIImage(data: data) {
                            Image(uiImage: image)
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(width: 30, height: 30)
                                .clipped()
                                .cornerRadius(4)
                        }
                    }
                    
                    if project.photos.count > 3 {
                        Text("+\(project.photos.count - 3)")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                            .frame(width: 30, height: 30)
                            .background(Color.gray.opacity(0.2))
                            .cornerRadius(4)
                    }
                }
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .buttonStyle(PlainButtonStyle())
    }
}
