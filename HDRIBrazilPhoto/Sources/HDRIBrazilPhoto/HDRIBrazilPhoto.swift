//
//  HDRIBrazilPhoto.swift
//  HDRIBrazilPhoto
//
//  Created by HDRI Brazil
//  SDK para captura e processamento de fotos esféricas HDRI
//

import Foundation
import SwiftUI

/// Ponto de entrada principal do SDK HDRIBrazilPhoto
public struct HDRIBrazilPhoto {

    public static let version = "1.0.0"

    /// Inicializa o SDK com configurações padrão
    public init() {}

    /// Retorna a view principal da galeria de fotos
    public static func galleryView(storage: PhotoStorage = PhotoStorage()) -> some View {
        PhotoGalleryView(storage: storage)
    }

    /// Retorna a view de captura de câmera
    public static func cameraView(storage: PhotoStorage = PhotoStorage()) -> some View {
        CameraView(storage: storage)
    }

    /// Cria uma instância do gerenciador de armazenamento
    public static func createPhotoStorage() -> PhotoStorage {
        PhotoStorage()
    }

    /// Cria uma instância do processador HDRI
    public static func createProcessor() -> HDRIProcessor {
        HDRIProcessor()
    }
}

// MARK: - Public Exports
// Exportar tipos principais para uso público

public typealias HDRIPhoto = SphericalPhoto
public typealias HDRIPhotoMetadata = PhotoMetadata
public typealias HDRICameraManager = CameraManager
public typealias HDRIPhotoStorage = PhotoStorage
public typealias HDRIPhotoProcessor = HDRIProcessor
