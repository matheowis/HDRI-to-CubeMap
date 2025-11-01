//
//  SphericalPhoto.swift
//  HDRIBrazilPhoto
//
//  Created by HDRI Brazil
//

import Foundation
import UIKit
import CoreLocation

/// Representa uma foto esférica/panorâmica capturada
public struct SphericalPhoto: Identifiable, Codable {
    public let id: UUID
    public let imageData: Data
    public let captureDate: Date
    public let location: CLLocationCoordinate2D?
    public let metadata: PhotoMetadata

    public init(
        id: UUID = UUID(),
        imageData: Data,
        captureDate: Date = Date(),
        location: CLLocationCoordinate2D? = nil,
        metadata: PhotoMetadata = PhotoMetadata()
    ) {
        self.id = id
        self.imageData = imageData
        self.captureDate = captureDate
        self.location = location
        self.metadata = metadata
    }

    /// Converte os dados da imagem para UIImage
    public var image: UIImage? {
        UIImage(data: imageData)
    }

    enum CodingKeys: String, CodingKey {
        case id, imageData, captureDate, metadata
        case latitude, longitude
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(imageData, forKey: .imageData)
        try container.encode(captureDate, forKey: .captureDate)
        try container.encode(metadata, forKey: .metadata)

        if let location = location {
            try container.encode(location.latitude, forKey: .latitude)
            try container.encode(location.longitude, forKey: .longitude)
        }
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        imageData = try container.decode(Data.self, forKey: .imageData)
        captureDate = try container.decode(Date.self, forKey: .captureDate)
        metadata = try container.decode(PhotoMetadata.self, forKey: .metadata)

        if let latitude = try? container.decode(Double.self, forKey: .latitude),
           let longitude = try? container.decode(Double.self, forKey: .longitude) {
            location = CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
        } else {
            location = nil
        }
    }
}

/// Metadados da foto esférica
public struct PhotoMetadata: Codable {
    public var width: Int
    public var height: Int
    public var isHDRI: Bool
    public var exposureValue: Float?
    public var focalLength: Float?
    public var tags: [String]

    public init(
        width: Int = 0,
        height: Int = 0,
        isHDRI: Bool = false,
        exposureValue: Float? = nil,
        focalLength: Float? = nil,
        tags: [String] = []
    ) {
        self.width = width
        self.height = height
        self.isHDRI = isHDRI
        self.exposureValue = exposureValue
        self.focalLength = focalLength
        self.tags = tags
    }
}
