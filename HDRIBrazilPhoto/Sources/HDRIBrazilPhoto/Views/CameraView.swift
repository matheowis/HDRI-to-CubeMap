//
//  CameraView.swift
//  HDRIBrazilPhoto
//
//  Created by HDRI Brazil
//

import SwiftUI
import AVFoundation

/// View principal para captura de fotos esféricas
public struct CameraView: View {

    @StateObject private var cameraManager = CameraManager()
    @ObservedObject private var storage: PhotoStorage

    @State private var showPermissionAlert = false
    @Environment(\.dismiss) private var dismiss

    public init(storage: PhotoStorage) {
        self.storage = storage
    }

    public var body: some View {
        ZStack {
            // Camera Preview
            CameraPreviewView(cameraManager: cameraManager)
                .ignoresSafeArea()

            // Overlay UI
            VStack {
                // Header
                HStack {
                    Button(action: {
                        dismiss()
                    }) {
                        Image(systemName: "xmark")
                            .font(.title2)
                            .foregroundColor(.white)
                            .padding()
                            .background(Circle().fill(Color.black.opacity(0.5)))
                    }

                    Spacer()

                    if cameraManager.isCapturing {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .padding()
                            .background(Circle().fill(Color.black.opacity(0.5)))
                    }
                }
                .padding()

                Spacer()

                // Capture Controls
                VStack(spacing: 20) {
                    Text("Captura Esférica HDRI")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding(10)
                        .background(Capsule().fill(Color.black.opacity(0.7)))

                    // Capture Button
                    Button(action: {
                        cameraManager.capturePhoto()
                    }) {
                        ZStack {
                            Circle()
                                .stroke(Color.white, lineWidth: 4)
                                .frame(width: 80, height: 80)

                            Circle()
                                .fill(Color.white)
                                .frame(width: 65, height: 65)
                        }
                    }
                    .disabled(cameraManager.isCapturing)
                }
                .padding(.bottom, 40)
            }
        }
        .task {
            await cameraManager.requestAuthorization()

            if cameraManager.isAuthorized {
                cameraManager.setupSession()
                cameraManager.startSession()
            } else {
                showPermissionAlert = true
            }
        }
        .onDisappear {
            cameraManager.stopSession()
        }
        .onChange(of: cameraManager.capturedPhoto) { _, newPhoto in
            if let photo = newPhoto {
                storage.savePhoto(photo)
                dismiss()
            }
        }
        .alert("Permissão Necessária", isPresented: $showPermissionAlert) {
            Button("Configurações", action: openSettings)
            Button("Cancelar", role: .cancel) {
                dismiss()
            }
        } message: {
            Text("O acesso à câmera é necessário para capturar fotos esféricas. Por favor, habilite nas configurações.")
        }
        .alert(
            "Erro",
            isPresented: .constant(cameraManager.error != nil),
            presenting: cameraManager.error
        ) { _ in
            Button("OK") {
                cameraManager.error = nil
            }
        } message: { error in
            Text(error.localizedDescription)
        }
    }

    private func openSettings() {
        if let settingsURL = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(settingsURL)
        }
    }
}

/// UIViewRepresentable para preview da câmera
struct CameraPreviewView: UIViewRepresentable {

    let cameraManager: CameraManager

    func makeUIView(context: Context) -> UIView {
        let view = UIView(frame: .zero)
        view.backgroundColor = .black

        let previewLayer = cameraManager.getPreviewLayer()
        previewLayer.frame = view.bounds
        view.layer.addSublayer(previewLayer)

        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {
        if let previewLayer = uiView.layer.sublayers?.first as? AVCaptureVideoPreviewLayer {
            DispatchQueue.main.async {
                previewLayer.frame = uiView.bounds
            }
        }
    }
}
