//
//  HDRIProcessor.swift
//  HDRIBrazilPhoto
//
//  Created by HDRI Brazil
//

import UIKit
import CoreImage
import Accelerate

/// Processador de imagens HDRI e conversões esféricas
public class HDRIProcessor {

    public init() {}

    /// Converte uma imagem para formato equirectangular (projeção esférica)
    public func convertToEquirectangular(_ image: UIImage) -> UIImage? {
        guard let cgImage = image.cgImage else { return nil }

        let context = CIContext()
        let ciImage = CIImage(cgImage: cgImage)

        // Aplicar filtro de transformação esférica
        guard let filter = CIFilter(name: "CISphereRefraction") else {
            return image
        }

        filter.setValue(ciImage, forKey: kCIInputImageKey)
        filter.setValue(CIVector(x: ciImage.extent.width/2, y: ciImage.extent.height/2), forKey: kCIInputCenterKey)
        filter.setValue(1.0, forKey: "inputRefraction")

        guard let outputImage = filter.outputImage,
              let outputCGImage = context.createCGImage(outputImage, from: outputImage.extent) else {
            return nil
        }

        return UIImage(cgImage: outputCGImage)
    }

    /// Gera um mapa de cubos a partir de uma imagem esférica
    public func generateCubeMap(from sphericalImage: UIImage, faceSize: Int = 1024) -> CubeMapFaces? {
        guard let cgImage = sphericalImage.cgImage else { return nil }

        let width = cgImage.width
        let height = cgImage.height

        // Criar as 6 faces do cubo
        let faces = CubeMapFaces(
            positiveX: extractCubeFace(from: cgImage, face: .positiveX, size: faceSize, sourceWidth: width, sourceHeight: height),
            negativeX: extractCubeFace(from: cgImage, face: .negativeX, size: faceSize, sourceWidth: width, sourceHeight: height),
            positiveY: extractCubeFace(from: cgImage, face: .positiveY, size: faceSize, sourceWidth: width, sourceHeight: height),
            negativeY: extractCubeFace(from: cgImage, face: .negativeY, size: faceSize, sourceWidth: width, sourceHeight: height),
            positiveZ: extractCubeFace(from: cgImage, face: .positiveZ, size: faceSize, sourceWidth: width, sourceHeight: height),
            negativeZ: extractCubeFace(from: cgImage, face: .negativeZ, size: faceSize, sourceWidth: width, sourceHeight: height)
        )

        return faces
    }

    /// Ajusta a exposição para criar efeito HDRI
    public func adjustExposure(_ image: UIImage, exposure: Float) -> UIImage? {
        guard let cgImage = image.cgImage else { return nil }

        let context = CIContext()
        let ciImage = CIImage(cgImage: cgImage)

        guard let filter = CIFilter(name: "CIExposureAdjust") else { return nil }
        filter.setValue(ciImage, forKey: kCIInputImageKey)
        filter.setValue(exposure, forKey: kCIInputEVKey)

        guard let outputImage = filter.outputImage,
              let outputCGImage = context.createCGImage(outputImage, from: outputImage.extent) else {
            return nil
        }

        return UIImage(cgImage: outputCGImage)
    }

    /// Combina múltiplas exposições para criar imagem HDR
    public func mergeExposures(_ images: [UIImage]) -> UIImage? {
        guard !images.isEmpty else { return nil }
        guard images.count > 1 else { return images.first }

        // Implementação básica de tone mapping
        // Para uma implementação completa, seria necessário usar algoritmos mais avançados
        return images.first // Placeholder
    }

    // MARK: - Private Methods

    private func extractCubeFace(
        from sourceImage: CGImage,
        face: CubeFace,
        size: Int,
        sourceWidth: Int,
        sourceHeight: Int
    ) -> UIImage? {
        // Algoritmo de mapeamento equirectangular para cubo
        // Esta é uma implementação simplificada

        let colorSpace = CGColorSpaceCreateDeviceRGB()
        let bitmapInfo = CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue)

        guard let context = CGContext(
            data: nil,
            width: size,
            height: size,
            bitsPerComponent: 8,
            bytesPerRow: size * 4,
            space: colorSpace,
            bitmapInfo: bitmapInfo.rawValue
        ) else {
            return nil
        }

        // Desenhar a face do cubo
        // Esta é uma simplificação - a implementação real requer mapeamento pixel a pixel
        context.draw(sourceImage, in: CGRect(x: 0, y: 0, width: size, height: size))

        guard let cgImage = context.makeImage() else { return nil }
        return UIImage(cgImage: cgImage)
    }
}

// MARK: - Supporting Types

public struct CubeMapFaces {
    public let positiveX: UIImage? // Direita
    public let negativeX: UIImage? // Esquerda
    public let positiveY: UIImage? // Cima
    public let negativeY: UIImage? // Baixo
    public let positiveZ: UIImage? // Frente
    public let negativeZ: UIImage? // Trás

    public init(
        positiveX: UIImage?,
        negativeX: UIImage?,
        positiveY: UIImage?,
        negativeY: UIImage?,
        positiveZ: UIImage?,
        negativeZ: UIImage?
    ) {
        self.positiveX = positiveX
        self.negativeX = negativeX
        self.positiveY = positiveY
        self.negativeY = negativeY
        self.positiveZ = positiveZ
        self.negativeZ = negativeZ
    }
}

enum CubeFace {
    case positiveX, negativeX
    case positiveY, negativeY
    case positiveZ, negativeZ
}
