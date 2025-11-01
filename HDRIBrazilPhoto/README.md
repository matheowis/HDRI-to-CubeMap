# HDRIBrazilPhoto SDK

<div align="center">

![iOS](https://img.shields.io/badge/iOS-16.0+-blue.svg)
![Swift](https://img.shields.io/badge/Swift-5.9+-orange.svg)
![SPM](https://img.shields.io/badge/SPM-Compatible-brightgreen.svg)
![License](https://img.shields.io/badge/License-MIT-yellow.svg)

**SDK iOS para captura e processamento de fotos esféricas/panorâmicas com suporte HDRI**

[English](#english) | [Português](#português)

</div>

---

## Português

### 🎯 Sobre

O **HDRIBrazilPhoto** é um SDK iOS desenvolvido em Swift que permite capturar fotos esféricas/panorâmicas de alta qualidade com suporte para HDRI (High Dynamic Range Imaging) e conversão para CubeMap para uso em aplicações 3D.

Desenvolvido para substituir funcionalidades descontinuadas do Google Street View, este SDK oferece uma solução nativa e moderna para iOS.

### ✨ Funcionalidades

- 📸 **Captura de Fotos Esféricas**: Capture fotos panorâmicas com a câmera do dispositivo
- 🎨 **Suporte HDRI**: Processamento de imagens com alto alcance dinâmico
- 🖼️ **Galeria Integrada**: Interface SwiftUI para visualizar e gerenciar fotos
- 🔄 **Conversão CubeMap**: Converta fotos esféricas para formato CubeMap (6 faces)
- 💾 **Armazenamento Persistente**: Salve e carregue fotos localmente
- 🎭 **Metadados Ricos**: Armazene informações como localização, data, resolução
- 🛠️ **Processamento de Imagem**: Ajuste de exposição e outras ferramentas HDRI

### 📋 Requisitos

- iOS 16.0+
- Xcode 15.0+
- Swift 5.9+
- Swift Package Manager

### 📦 Instalação

#### Swift Package Manager

Adicione a seguinte dependência ao seu `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/seu-usuario/HDRIBrazilPhoto.git", from: "1.0.0")
]
```

Ou no Xcode:
1. File → Add Package Dependencies...
2. Cole a URL do repositório
3. Selecione a versão desejada

### 🚀 Uso Rápido

#### Configuração Básica

```swift
import SwiftUI
import HDRIBrazilPhoto

@main
struct MyApp: App {
    var body: some Scene {
        WindowGroup {
            HDRIBrazilPhoto.galleryView()
        }
    }
}
```

#### Uso Customizado

```swift
import SwiftUI
import HDRIBrazilPhoto

struct ContentView: View {
    @StateObject private var storage = PhotoStorage()
    @State private var showCamera = false

    var body: some View {
        VStack {
            // Mostrar fotos
            ForEach(storage.photos) { photo in
                if let image = photo.image {
                    Image(uiImage: image)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                }
            }

            // Botão para capturar
            Button("Capturar Foto") {
                showCamera = true
            }
            .sheet(isPresented: $showCamera) {
                CameraView(storage: storage)
            }
        }
    }
}
```

#### Processamento HDRI

```swift
import HDRIBrazilPhoto

let processor = HDRIProcessor()
let storage = PhotoStorage()

// Ajustar exposição
if let photo = storage.photos.first,
   let image = photo.image {
    let adjusted = processor.adjustExposure(image, exposure: 1.5)
}

// Gerar CubeMap
if let photo = storage.photos.first,
   let image = photo.image,
   let cubeMap = processor.generateCubeMap(from: image, faceSize: 1024) {
    // Use as 6 faces: cubeMap.positiveX, cubeMap.negativeX, etc.
}
```

### 📱 Permissões Necessárias

Adicione ao seu `Info.plist`:

```xml
<key>NSCameraUsageDescription</key>
<string>O app precisa acessar a câmera para capturar fotos esféricas HDRI</string>

<key>NSPhotoLibraryUsageDescription</key>
<string>O app precisa acessar a biblioteca de fotos</string>

<key>NSPhotoLibraryAddUsageDescription</key>
<string>O app deseja salvar fotos esféricas na sua biblioteca</string>
```

### 🏗️ Arquitetura

```
HDRIBrazilPhoto/
├── Models/
│   └── SphericalPhoto.swift      # Modelo de dados da foto
├── Capture/
│   └── CameraManager.swift       # Gerenciador de câmera (AVFoundation)
├── Storage/
│   └── PhotoStorage.swift        # Armazenamento persistente
├── Processing/
│   └── HDRIProcessor.swift       # Processamento de imagens HDRI
└── Views/
    ├── CameraView.swift          # Interface de captura
    ├── PhotoGalleryView.swift    # Galeria de fotos
    └── PhotoDetailView.swift     # Detalhes da foto
```

### 🎓 Exemplos

Veja a pasta `Examples/HDRIBrazilPhotoDemo` para um aplicativo completo de demonstração.

### 🤝 Contribuindo

Contribuições são bem-vindas! Por favor:

1. Faça um fork do projeto
2. Crie uma branch para sua feature (`git checkout -b feature/AmazingFeature`)
3. Commit suas mudanças (`git commit -m 'Add some AmazingFeature'`)
4. Push para a branch (`git push origin feature/AmazingFeature`)
5. Abra um Pull Request

### 📄 Licença

Este projeto está sob a licença MIT. Veja o arquivo `LICENSE` para mais detalhes.

### 🌐 Links

- Website: [https://hdribrazil.com.br](https://hdribrazil.com.br)
- GitHub: [https://github.com/seu-usuario/HDRIBrazilPhoto](https://github.com/seu-usuario/HDRIBrazilPhoto)

---

## English

### 🎯 About

**HDRIBrazilPhoto** is an iOS SDK developed in Swift that allows capturing high-quality spherical/panoramic photos with HDRI (High Dynamic Range Imaging) support and CubeMap conversion for use in 3D applications.

Developed to replace discontinued Google Street View features, this SDK offers a native and modern solution for iOS.

### ✨ Features

- 📸 **Spherical Photo Capture**: Capture panoramic photos with device camera
- 🎨 **HDRI Support**: High dynamic range image processing
- 🖼️ **Integrated Gallery**: SwiftUI interface to view and manage photos
- 🔄 **CubeMap Conversion**: Convert spherical photos to CubeMap format (6 faces)
- 💾 **Persistent Storage**: Save and load photos locally
- 🎭 **Rich Metadata**: Store information like location, date, resolution
- 🛠️ **Image Processing**: Exposure adjustment and other HDRI tools

### 📋 Requirements

- iOS 16.0+
- Xcode 15.0+
- Swift 5.9+
- Swift Package Manager

### 📦 Installation

#### Swift Package Manager

Add the following dependency to your `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/your-username/HDRIBrazilPhoto.git", from: "1.0.0")
]
```

Or in Xcode:
1. File → Add Package Dependencies...
2. Paste the repository URL
3. Select the desired version

### 🚀 Quick Start

#### Basic Setup

```swift
import SwiftUI
import HDRIBrazilPhoto

@main
struct MyApp: App {
    var body: some Scene {
        WindowGroup {
            HDRIBrazilPhoto.galleryView()
        }
    }
}
```

#### Custom Usage

```swift
import SwiftUI
import HDRIBrazilPhoto

struct ContentView: View {
    @StateObject private var storage = PhotoStorage()
    @State private var showCamera = false

    var body: some View {
        VStack {
            // Display photos
            ForEach(storage.photos) { photo in
                if let image = photo.image {
                    Image(uiImage: image)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                }
            }

            // Capture button
            Button("Capture Photo") {
                showCamera = true
            }
            .sheet(isPresented: $showCamera) {
                CameraView(storage: storage)
            }
        }
    }
}
```

### 📄 License

This project is licensed under the MIT License. See the `LICENSE` file for more details.

### 🌐 Links

- Website: [https://hdribrazil.com.br](https://hdribrazil.com.br)
- GitHub: [https://github.com/your-username/HDRIBrazilPhoto](https://github.com/your-username/HDRIBrazilPhoto)

---

<div align="center">

Made with ❤️ by HDRI Brazil Team

</div>
