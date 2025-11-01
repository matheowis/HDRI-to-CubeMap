//
//  DemoApp.swift
//  HDRIBrazilPhotoDemo
//
//  Aplicação de exemplo demonstrando o uso do SDK HDRIBrazilPhoto
//

import SwiftUI
import HDRIBrazilPhoto

@main
struct HDRIBrazilPhotoDemoApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

struct ContentView: View {
    @StateObject private var storage = PhotoStorage()

    var body: some View {
        // Usar a view de galeria do SDK
        HDRIBrazilPhoto.galleryView(storage: storage)
    }
}

// MARK: - Exemplo de uso customizado

struct CustomExampleView: View {
    @StateObject private var storage = PhotoStorage()
    @StateObject private var cameraManager = CameraManager()
    @State private var showCamera = false

    var body: some View {
        VStack(spacing: 20) {
            Text("HDRI Brazil Photo SDK")
                .font(.largeTitle)
                .fontWeight(.bold)

            Text("Exemplo de Integração Customizada")
                .font(.headline)
                .foregroundColor(.secondary)

            // Estatísticas
            VStack(spacing: 10) {
                StatRow(label: "Total de Fotos", value: "\(storage.photos.count)")
                StatRow(label: "Fotos HDRI", value: "\(storage.photos.filter { $0.metadata.isHDRI }.count)")
            }
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(12)

            // Botões de ação
            VStack(spacing: 15) {
                Button(action: {
                    showCamera = true
                }) {
                    Label("Capturar Nova Foto", systemImage: "camera.fill")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }

                Button(action: {
                    // Processar última foto
                    processLastPhoto()
                }) {
                    Label("Processar Última Foto", systemImage: "wand.and.stars")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.green)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
                .disabled(storage.photos.isEmpty)

                Button(action: {
                    // Ver galeria completa
                }) {
                    Label("Ver Galeria Completa", systemImage: "photo.on.rectangle.angled")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.purple)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
            }
            .padding()

            // Grid de últimas fotos
            if !storage.photos.isEmpty {
                Text("Últimas Fotos")
                    .font(.headline)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(storage.photos.prefix(5)) { photo in
                            if let image = photo.image {
                                Image(uiImage: image)
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                                    .frame(width: 120, height: 120)
                                    .cornerRadius(12)
                                    .clipped()
                            }
                        }
                    }
                    .padding(.horizontal)
                }
            }

            Spacer()
        }
        .padding()
        .sheet(isPresented: $showCamera) {
            CameraView(storage: storage)
        }
    }

    private func processLastPhoto() {
        guard let lastPhoto = storage.photos.last else { return }

        let processor = HDRIProcessor()

        // Exemplo: ajustar exposição
        if let image = lastPhoto.image,
           let processedImage = processor.adjustExposure(image, exposure: 1.0) {
            print("Foto processada com sucesso!")

            // Gerar cube map
            if let cubeMap = processor.generateCubeMap(from: processedImage) {
                print("Cube map gerado com sucesso!")
                // Aqui você pode salvar as faces do cubo ou fazer outras operações
            }
        }
    }
}

struct StatRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack {
            Text(label)
                .font(.subheadline)
            Spacer()
            Text(value)
                .font(.headline)
                .fontWeight(.bold)
        }
    }
}

// MARK: - Preview

#Preview {
    ContentView()
}

#Preview("Custom Example") {
    CustomExampleView()
}
