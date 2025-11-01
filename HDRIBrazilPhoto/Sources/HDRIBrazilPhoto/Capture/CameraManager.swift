//
//  CameraManager.swift
//  HDRIBrazilPhoto
//
//  Created by HDRI Brazil
//

import AVFoundation
import UIKit
import Combine

/// Gerencia a captura de fotos panorâmicas/esféricas
@MainActor
public class CameraManager: NSObject, ObservableObject {

    @Published public var isAuthorized = false
    @Published public var isSessionRunning = false
    @Published public var capturedPhoto: SphericalPhoto?
    @Published public var error: CameraError?
    @Published public var isCapturing = false

    private let session = AVCaptureSession()
    private var photoOutput = AVCapturePhotoOutput()
    private var videoDeviceInput: AVCaptureDeviceInput?

    public override init() {
        super.init()
    }

    /// Solicita permissão de acesso à câmera
    public func requestAuthorization() async {
        let status = AVCaptureDevice.authorizationStatus(for: .video)

        switch status {
        case .authorized:
            isAuthorized = true
        case .notDetermined:
            isAuthorized = await AVCaptureDevice.requestAccess(for: .video)
        default:
            isAuthorized = false
            error = .unauthorized
        }
    }

    /// Configura a sessão de captura
    public func setupSession() {
        guard isAuthorized else {
            error = .unauthorized
            return
        }

        session.beginConfiguration()

        // Configurar preset de alta qualidade
        if session.canSetSessionPreset(.photo) {
            session.sessionPreset = .photo
        }

        // Adicionar entrada de vídeo
        guard let camera = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
              let input = try? AVCaptureDeviceInput(device: camera) else {
            error = .setupFailed
            session.commitConfiguration()
            return
        }

        if session.canAddInput(input) {
            session.addInput(input)
            videoDeviceInput = input
        }

        // Adicionar saída de foto
        if session.canAddOutput(photoOutput) {
            session.addOutput(photoOutput)

            // Configurar para máxima qualidade
            photoOutput.maxPhotoQualityPrioritization = .quality

            // Habilitar captura HDR se disponível
            if photoOutput.isHighResolutionCaptureEnabled {
                photoOutput.isHighResolutionCaptureEnabled = true
            }
        }

        session.commitConfiguration()
    }

    /// Inicia a sessão de captura
    public func startSession() {
        guard !isSessionRunning else { return }

        Task {
            session.startRunning()
            isSessionRunning = session.isRunning
        }
    }

    /// Para a sessão de captura
    public func stopSession() {
        guard isSessionRunning else { return }

        Task {
            session.stopRunning()
            isSessionRunning = session.isRunning
        }
    }

    /// Captura uma foto esférica
    public func capturePhoto() {
        guard !isCapturing else { return }

        isCapturing = true

        let settings = AVCapturePhotoSettings()

        // Configurar para máxima qualidade
        if let photoCodec = settings.availablePhotoCodecTypes.first {
            settings.photoQualityPrioritization = .quality
        }

        // Habilitar HDR se disponível
        if photoOutput.isDepthDataDeliverySupported {
            settings.isDepthDataDeliveryEnabled = true
        }

        photoOutput.capturePhoto(with: settings, delegate: self)
    }

    /// Retorna a camada de preview da câmera
    public func getPreviewLayer() -> AVCaptureVideoPreviewLayer {
        let previewLayer = AVCaptureVideoPreviewLayer(session: session)
        previewLayer.videoGravity = .resizeAspectFill
        return previewLayer
    }
}

// MARK: - AVCapturePhotoCaptureDelegate
extension CameraManager: AVCapturePhotoCaptureDelegate {

    public func photoOutput(
        _ output: AVCapturePhotoOutput,
        didFinishProcessingPhoto photo: AVCapturePhoto,
        error: Error?
    ) {
        isCapturing = false

        if let error = error {
            self.error = .captureFailed(error.localizedDescription)
            return
        }

        guard let imageData = photo.fileDataRepresentation(),
              let image = UIImage(data: imageData) else {
            self.error = .invalidData
            return
        }

        // Criar metadata
        let metadata = PhotoMetadata(
            width: Int(image.size.width),
            height: Int(image.size.height),
            isHDRI: photo.isRawPhoto,
            exposureValue: nil,
            focalLength: nil,
            tags: ["panoramic", "spherical"]
        )

        // Criar SphericalPhoto
        let sphericalPhoto = SphericalPhoto(
            imageData: imageData,
            captureDate: Date(),
            location: nil,
            metadata: metadata
        )

        capturedPhoto = sphericalPhoto
    }
}

// MARK: - Camera Errors
public enum CameraError: LocalizedError {
    case unauthorized
    case setupFailed
    case captureFailed(String)
    case invalidData

    public var errorDescription: String? {
        switch self {
        case .unauthorized:
            return "Acesso à câmera não autorizado. Por favor, habilite nas configurações."
        case .setupFailed:
            return "Falha ao configurar a câmera."
        case .captureFailed(let message):
            return "Falha na captura: \(message)"
        case .invalidData:
            return "Dados da foto inválidos."
        }
    }
}
