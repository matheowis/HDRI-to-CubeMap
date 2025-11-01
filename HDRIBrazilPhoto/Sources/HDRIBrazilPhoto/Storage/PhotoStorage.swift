//
//  PhotoStorage.swift
//  HDRIBrazilPhoto
//
//  Created by HDRI Brazil
//

import Foundation
import Combine

/// Gerencia o armazenamento persistente de fotos esféricas
public class PhotoStorage: ObservableObject {

    @Published public private(set) var photos: [SphericalPhoto] = []

    private let storageKey = "hdri_brazil_photos"
    private let fileManager = FileManager.default

    public init() {
        loadPhotos()
    }

    /// Salva uma nova foto
    public func savePhoto(_ photo: SphericalPhoto) {
        photos.append(photo)
        persistPhotos()
    }

    /// Remove uma foto
    public func deletePhoto(_ photo: SphericalPhoto) {
        photos.removeAll { $0.id == photo.id }
        persistPhotos()
    }

    /// Remove uma foto no índice específico
    public func deletePhoto(at index: Int) {
        guard index < photos.count else { return }
        photos.remove(at: index)
        persistPhotos()
    }

    /// Limpa todas as fotos
    public func clearAll() {
        photos.removeAll()
        persistPhotos()
    }

    /// Exporta uma foto para a biblioteca de fotos
    public func exportPhoto(_ photo: SphericalPhoto) throws {
        guard let image = photo.image else {
            throw StorageError.invalidImageData
        }

        // Salvar na biblioteca de fotos (requer UIKit)
        // Implementação depende de UIImageWriteToSavedPhotosAlbum
    }

    // MARK: - Private Methods

    private func persistPhotos() {
        guard let documentsDirectory = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first else {
            return
        }

        let fileURL = documentsDirectory.appendingPathComponent("spherical_photos.json")

        do {
            let encoder = JSONEncoder()
            let data = try encoder.encode(photos)
            try data.write(to: fileURL)
        } catch {
            print("Erro ao salvar fotos: \(error)")
        }
    }

    private func loadPhotos() {
        guard let documentsDirectory = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first else {
            return
        }

        let fileURL = documentsDirectory.appendingPathComponent("spherical_photos.json")

        guard fileManager.fileExists(atPath: fileURL.path) else {
            return
        }

        do {
            let data = try Data(contentsOf: fileURL)
            let decoder = JSONDecoder()
            photos = try decoder.decode([SphericalPhoto].self, from: data)
        } catch {
            print("Erro ao carregar fotos: \(error)")
        }
    }
}

// MARK: - Storage Errors
public enum StorageError: LocalizedError {
    case invalidImageData
    case saveFailed
    case loadFailed

    public var errorDescription: String? {
        switch self {
        case .invalidImageData:
            return "Dados de imagem inválidos"
        case .saveFailed:
            return "Falha ao salvar foto"
        case .loadFailed:
            return "Falha ao carregar fotos"
        }
    }
}
