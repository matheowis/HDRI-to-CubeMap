//
//  PhotoGalleryView.swift
//  HDRIBrazilPhoto
//
//  Created by HDRI Brazil
//

import SwiftUI

/// Galeria de fotos esféricas capturadas
public struct PhotoGalleryView: View {

    @ObservedObject private var storage: PhotoStorage
    @State private var showCamera = false
    @State private var selectedPhoto: SphericalPhoto?
    @State private var showDeleteConfirmation = false
    @State private var photoToDelete: SphericalPhoto?

    private let columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]

    public init(storage: PhotoStorage) {
        self.storage = storage
    }

    public var body: some View {
        NavigationView {
            ZStack {
                if storage.photos.isEmpty {
                    emptyStateView
                } else {
                    galleryGridView
                }
            }
            .navigationTitle("HDRI Brazil")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showCamera = true
                    }) {
                        Label("Capturar", systemImage: "camera.fill")
                    }
                }

                if !storage.photos.isEmpty {
                    ToolbarItem(placement: .navigationBarLeading) {
                        EditButton()
                    }
                }
            }
            .sheet(isPresented: $showCamera) {
                CameraView(storage: storage)
            }
            .sheet(item: $selectedPhoto) { photo in
                PhotoDetailView(photo: photo, storage: storage)
            }
        }
    }

    // MARK: - Empty State
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "photo.on.rectangle.angled")
                .font(.system(size: 80))
                .foregroundColor(.gray)

            Text("Nenhuma Foto Esférica")
                .font(.title2)
                .fontWeight(.semibold)

            Text("Capture sua primeira foto esférica HDRI")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)

            Button(action: {
                showCamera = true
            }) {
                Label("Capturar Foto", systemImage: "camera.fill")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding()
                    .background(Color.blue)
                    .cornerRadius(10)
            }
            .padding(.top)
        }
        .padding()
    }

    // MARK: - Gallery Grid
    private var galleryGridView: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 16) {
                ForEach(storage.photos) { photo in
                    PhotoThumbnailView(photo: photo)
                        .onTapGesture {
                            selectedPhoto = photo
                        }
                        .contextMenu {
                            Button(role: .destructive) {
                                photoToDelete = photo
                                showDeleteConfirmation = true
                            } label: {
                                Label("Excluir", systemImage: "trash")
                            }
                        }
                }
            }
            .padding()
        }
        .alert("Confirmar Exclusão", isPresented: $showDeleteConfirmation) {
            Button("Cancelar", role: .cancel) {
                photoToDelete = nil
            }
            Button("Excluir", role: .destructive) {
                if let photo = photoToDelete {
                    storage.deletePhoto(photo)
                }
                photoToDelete = nil
            }
        } message: {
            Text("Deseja realmente excluir esta foto?")
        }
    }
}

/// Thumbnail de uma foto na galeria
struct PhotoThumbnailView: View {
    let photo: SphericalPhoto

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            if let image = photo.image {
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(height: 180)
                    .clipped()
                    .cornerRadius(12)
            } else {
                Rectangle()
                    .fill(Color.gray.opacity(0.3))
                    .frame(height: 180)
                    .cornerRadius(12)
                    .overlay(
                        Image(systemName: "photo")
                            .font(.largeTitle)
                            .foregroundColor(.gray)
                    )
            }

            // Metadata overlay
            VStack(alignment: .leading, spacing: 4) {
                if photo.metadata.isHDRI {
                    Label("HDRI", systemImage: "sun.max.fill")
                        .font(.caption2)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .padding(4)
                        .background(Color.orange.opacity(0.8))
                        .cornerRadius(4)
                }

                Text(photo.captureDate, style: .date)
                    .font(.caption2)
                    .foregroundColor(.white)
            }
            .padding(8)
        }
        .shadow(radius: 4)
    }
}

/// Visualização detalhada de uma foto
struct PhotoDetailView: View {
    let photo: SphericalPhoto
    let storage: PhotoStorage

    @Environment(\.dismiss) private var dismiss
    @State private var showShareSheet = false

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Imagem principal
                    if let image = photo.image {
                        Image(uiImage: image)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .cornerRadius(12)
                    }

                    // Informações
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Informações")
                            .font(.headline)

                        InfoRow(label: "Data", value: photo.captureDate.formatted())
                        InfoRow(label: "Resolução", value: "\(photo.metadata.width) × \(photo.metadata.height)")
                        InfoRow(label: "HDRI", value: photo.metadata.isHDRI ? "Sim" : "Não")

                        if let exposureValue = photo.metadata.exposureValue {
                            InfoRow(label: "Exposição", value: String(format: "%.2f EV", exposureValue))
                        }

                        if !photo.metadata.tags.isEmpty {
                            Text("Tags: \(photo.metadata.tags.joined(separator: ", "))")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                }
                .padding()
            }
            .navigationTitle("Detalhes")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Fechar") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button(action: {
                            showShareSheet = true
                        }) {
                            Label("Compartilhar", systemImage: "square.and.arrow.up")
                        }

                        Button(role: .destructive, action: {
                            storage.deletePhoto(photo)
                            dismiss()
                        }) {
                            Label("Excluir", systemImage: "trash")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
            }
        }
    }
}

/// Row de informação
struct InfoRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack {
            Text(label)
                .font(.subheadline)
                .foregroundColor(.secondary)
            Spacer()
            Text(value)
                .font(.subheadline)
                .fontWeight(.medium)
        }
    }
}
