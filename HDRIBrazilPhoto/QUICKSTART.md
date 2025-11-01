# 🚀 Quick Start Guide - HDRIBrazilPhoto SDK

## Guia Rápido em Português

### 1️⃣ Instalação

No seu projeto Xcode:

1. Vá em **File → Add Package Dependencies...**
2. Cole a URL: `https://github.com/seu-usuario/HDRI-to-CubeMap`
3. Clique em **Add Package**

### 2️⃣ Configurar Permissões

Adicione no seu `Info.plist`:

```xml
<key>NSCameraUsageDescription</key>
<string>Precisamos da câmera para capturar fotos esféricas</string>
```

### 3️⃣ Uso Básico (3 linhas de código!)

```swift
import SwiftUI
import HDRIBrazilPhoto

@main
struct MeuApp: App {
    var body: some Scene {
        WindowGroup {
            // Pronto! A galeria já funciona 🎉
            HDRIBrazilPhoto.galleryView()
        }
    }
}
```

### 4️⃣ Uso Customizado

```swift
import SwiftUI
import HDRIBrazilPhoto

struct MinhaView: View {
    @StateObject private var storage = PhotoStorage()
    @State private var mostrarCamera = false

    var body: some View {
        VStack {
            Text("Minhas Fotos HDRI: \(storage.photos.count)")

            Button("📸 Tirar Foto") {
                mostrarCamera = true
            }
            .sheet(isPresented: $mostrarCamera) {
                CameraView(storage: storage)
            }

            // Mostrar fotos
            ForEach(storage.photos) { foto in
                if let imagem = foto.image {
                    Image(uiImage: imagem)
                        .resizable()
                        .frame(height: 200)
                }
            }
        }
    }
}
```

### 5️⃣ Processar Fotos HDRI

```swift
let processor = HDRIProcessor()

// Ajustar exposição
if let foto = storage.photos.first,
   let imagem = foto.image {
    let processada = processor.adjustExposure(imagem, exposure: 1.5)
}

// Gerar CubeMap (para usar em 3D)
if let foto = storage.photos.first,
   let imagem = foto.image {
    let cubeMap = processor.generateCubeMap(from: imagem, faceSize: 1024)

    // Agora você tem 6 faces:
    // cubeMap.positiveX (Direita)
    // cubeMap.negativeX (Esquerda)
    // cubeMap.positiveY (Cima)
    // cubeMap.negativeY (Baixo)
    // cubeMap.positiveZ (Frente)
    // cubeMap.negativeZ (Trás)
}
```

## 🎯 Exemplos Práticos

### Exemplo 1: App Simples de Galeria

```swift
import SwiftUI
import HDRIBrazilPhoto

@main
struct GaleriaApp: App {
    var body: some Scene {
        WindowGroup {
            HDRIBrazilPhoto.galleryView()
        }
    }
}
```

### Exemplo 2: Contador de Fotos

```swift
import SwiftUI
import HDRIBrazilPhoto

struct ContadorView: View {
    @StateObject private var storage = PhotoStorage()

    var body: some View {
        VStack(spacing: 20) {
            Text("📸 Total de Fotos")
                .font(.headline)

            Text("\(storage.photos.count)")
                .font(.system(size: 60, weight: .bold))

            Text("🎨 Fotos HDRI")
                .font(.headline)

            Text("\(storage.photos.filter { $0.metadata.isHDRI }.count)")
                .font(.system(size: 60, weight: .bold))
                .foregroundColor(.orange)
        }
    }
}
```

### Exemplo 3: Lista de Fotos com Detalhes

```swift
import SwiftUI
import HDRIBrazilPhoto

struct ListaFotosView: View {
    @StateObject private var storage = PhotoStorage()

    var body: some View {
        List(storage.photos) { foto in
            HStack {
                if let imagem = foto.image {
                    Image(uiImage: imagem)
                        .resizable()
                        .frame(width: 60, height: 60)
                        .cornerRadius(8)
                }

                VStack(alignment: .leading) {
                    Text(foto.captureDate, style: .date)
                        .font(.headline)
                    Text("\(foto.metadata.width) × \(foto.metadata.height)")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
            }
        }
    }
}
```

## 🛠️ Funcionalidades Avançadas

### Salvar Foto Manualmente

```swift
let storage = PhotoStorage()
let metadata = PhotoMetadata(
    width: 4096,
    height: 2048,
    isHDRI: true,
    tags: ["natureza", "brasil"]
)

if let imagemData = minhaImagem.jpegData(compressionQuality: 0.9) {
    let foto = SphericalPhoto(
        imageData: imagemData,
        metadata: metadata
    )
    storage.savePhoto(foto)
}
```

### Processar Múltiplas Exposições

```swift
let processor = HDRIProcessor()
let imagens = [imagem1, imagem2, imagem3] // Diferentes exposições

if let hdrImage = processor.mergeExposures(imagens) {
    print("✅ Imagem HDR criada!")
}
```

## 📱 Testando

Execute o projeto de exemplo:

```bash
cd HDRIBrazilPhoto/Examples/HDRIBrazilPhotoDemo
open DemoApp.swift
```

## ⚡ Dicas Rápidas

1. **Performance**: Para melhor performance, use fotos com resolução até 4096px
2. **Memória**: O SDK gerencia memória automaticamente, mas fique atento com muitas fotos grandes
3. **HDRI Real**: Para HDRI verdadeiro, capture múltiplas exposições e use `mergeExposures()`
4. **CubeMap**: O tamanho ideal das faces do cubo é 1024px ou 2048px

## 🆘 Problemas Comuns

### Câmera não funciona
- Verifique se adicionou `NSCameraUsageDescription` no Info.plist
- Teste em dispositivo físico (não funciona no simulador)

### Fotos não aparecem
- Verifique se está usando o mesmo objeto `PhotoStorage`
- Use `@StateObject` ou `@ObservedObject` corretamente

### App trava ao processar
- Reduza a resolução das imagens
- Processe imagens em background thread

## 🎓 Próximos Passos

1. ✅ Teste o exemplo básico
2. ✅ Adicione a galeria no seu app
3. ✅ Experimente o processamento HDRI
4. ✅ Gere seu primeiro CubeMap
5. ✅ Integre com sua engine 3D favorita

## 📚 Mais Recursos

- [README completo](README.md)
- [Documentação da API](Sources/HDRIBrazilPhoto/)
- [App de exemplo](Examples/HDRIBrazilPhotoDemo/)
- [Website HDRI Brazil](https://hdribrazil.com.br)

---

**Pronto para começar! 🚀**

Se tiver dúvidas, abra uma issue no GitHub ou visite [hdribrazil.com.br](https://hdribrazil.com.br)
