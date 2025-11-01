//
//  HDRIBrazilPhotoTests.swift
//  HDRIBrazilPhotoTests
//
//  Created by HDRI Brazil
//

import XCTest
@testable import HDRIBrazilPhoto

final class HDRIBrazilPhotoTests: XCTestCase {

    func testSphericalPhotoCreation() {
        // Given
        let testImageData = Data()
        let metadata = PhotoMetadata(width: 1920, height: 1080, isHDRI: true)

        // When
        let photo = SphericalPhoto(
            imageData: testImageData,
            captureDate: Date(),
            location: nil,
            metadata: metadata
        )

        // Then
        XCTAssertNotNil(photo.id)
        XCTAssertEqual(photo.metadata.width, 1920)
        XCTAssertEqual(photo.metadata.height, 1080)
        XCTAssertTrue(photo.metadata.isHDRI)
    }

    func testPhotoMetadata() {
        // Given
        let metadata = PhotoMetadata(
            width: 4096,
            height: 2048,
            isHDRI: true,
            exposureValue: 2.5,
            focalLength: 24.0,
            tags: ["panoramic", "hdri", "spherical"]
        )

        // Then
        XCTAssertEqual(metadata.width, 4096)
        XCTAssertEqual(metadata.height, 2048)
        XCTAssertTrue(metadata.isHDRI)
        XCTAssertEqual(metadata.exposureValue, 2.5)
        XCTAssertEqual(metadata.focalLength, 24.0)
        XCTAssertEqual(metadata.tags.count, 3)
    }

    func testPhotoStorageSaveAndLoad() {
        // Given
        let storage = PhotoStorage()
        let testImageData = Data()
        let photo = SphericalPhoto(
            imageData: testImageData,
            metadata: PhotoMetadata(width: 1920, height: 1080)
        )

        // When
        storage.savePhoto(photo)

        // Then
        XCTAssertEqual(storage.photos.count, 1)
        XCTAssertEqual(storage.photos.first?.id, photo.id)
    }

    func testPhotoStorageDelete() {
        // Given
        let storage = PhotoStorage()
        let photo1 = SphericalPhoto(imageData: Data(), metadata: PhotoMetadata())
        let photo2 = SphericalPhoto(imageData: Data(), metadata: PhotoMetadata())

        storage.savePhoto(photo1)
        storage.savePhoto(photo2)

        // When
        storage.deletePhoto(photo1)

        // Then
        XCTAssertEqual(storage.photos.count, 1)
        XCTAssertEqual(storage.photos.first?.id, photo2.id)
    }

    func testPhotoStorageClearAll() {
        // Given
        let storage = PhotoStorage()
        storage.savePhoto(SphericalPhoto(imageData: Data(), metadata: PhotoMetadata()))
        storage.savePhoto(SphericalPhoto(imageData: Data(), metadata: PhotoMetadata()))

        // When
        storage.clearAll()

        // Then
        XCTAssertEqual(storage.photos.count, 0)
    }

    func testHDRIProcessorCreation() {
        // Given & When
        let processor = HDRIProcessor()

        // Then
        XCTAssertNotNil(processor)
    }

    func testCameraErrorDescriptions() {
        // Given
        let errors: [CameraError] = [
            .unauthorized,
            .setupFailed,
            .captureFailed("Test error"),
            .invalidData
        ]

        // Then
        for error in errors {
            XCTAssertNotNil(error.errorDescription)
            XCTAssertFalse(error.errorDescription!.isEmpty)
        }
    }

    func testStorageErrorDescriptions() {
        // Given
        let errors: [StorageError] = [
            .invalidImageData,
            .saveFailed,
            .loadFailed
        ]

        // Then
        for error in errors {
            XCTAssertNotNil(error.errorDescription)
            XCTAssertFalse(error.errorDescription!.isEmpty)
        }
    }

    func testSphericalPhotoCodable() throws {
        // Given
        let originalPhoto = SphericalPhoto(
            imageData: Data([0x01, 0x02, 0x03]),
            captureDate: Date(),
            location: nil,
            metadata: PhotoMetadata(width: 1920, height: 1080, isHDRI: true)
        )

        // When
        let encoder = JSONEncoder()
        let data = try encoder.encode(originalPhoto)

        let decoder = JSONDecoder()
        let decodedPhoto = try decoder.decode(SphericalPhoto.self, from: data)

        // Then
        XCTAssertEqual(originalPhoto.id, decodedPhoto.id)
        XCTAssertEqual(originalPhoto.imageData, decodedPhoto.imageData)
        XCTAssertEqual(originalPhoto.metadata.width, decodedPhoto.metadata.width)
        XCTAssertEqual(originalPhoto.metadata.height, decodedPhoto.metadata.height)
    }
}
