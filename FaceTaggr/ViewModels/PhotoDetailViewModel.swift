//
//  PhotoDetailViewModel.swift
//  FaceTaggr
//
//  Created by Prathamesh Salvi on 03/04/26.
//

import Foundation
import SwiftUI
import Combine

@MainActor
class PhotoDetailViewModel: ObservableObject {

    // MARK: - Published Properties
    
    @Published var fullImage: UIImage? = nil
    @Published var tags: [String: String] = [:]

    // MARK: - Services
    
    private let photoService = PhotoLibraryService()
    private let tagStorage = FaceTagStorageService()
    private let embeddingService = FaceEmbeddingService()

    // MARK: - Image Loading
    
    func loadImage(for photoAsset: PhotoAsset) async {
        fullImage = await photoService.loadImage(
            for: photoAsset.asset,
            targetSize: CGSize(width: 1080, height: 1080)
        )

        if let image = fullImage {
            await registerFaceEmbeddings(for: photoAsset, image: image)
        }

        // Load tags after registration to include any matched faces
        loadTags(for: photoAsset)
    }

    // MARK: - Face Embedding Registration
    
    private func registerFaceEmbeddings(
        for photoAsset: PhotoAsset,
        image: UIImage
    ) async {
        // Use detached task to move heavy Vision processing off MainActor
        await Task.detached(priority: .userInitiated) { [weak self] in
            guard let self else { return }

            let observations = await photoAsset.faceObservations

            for (index, observation) in observations.enumerated() {
                let faceID = "\(photoAsset.id)_\(index)"

                guard let featurePrint = await self.embeddingService.generateFeaturePrint(
                    for: observation,
                    in: image
                ) else {
                    print("Warning: Could not generate feature print for \(faceID)")
                    continue
                }

                guard let embeddingData = await self.embeddingService.serialize(featurePrint) else {
                    print("Warning: Could not serialize feature print for \(faceID)")
                    continue
                }

                await self.tagStorage.registerFace(faceID: faceID, embeddingData: embeddingData)
                print("Success: Registered embedding for \(faceID)")
            }
        }.value
    }

    // MARK: - Tag Management
    
    func loadTags(for photoAsset: PhotoAsset) {
        for (index, _) in photoAsset.faceObservations.enumerated() {
            let faceID = "\(photoAsset.id)_\(index)"
            if let tag = tagStorage.getTag(for: faceID) {
                tags[faceID] = tag.name
                print("Info: Tag loaded - \(tag.name) for \(faceID)")
            }
        }
    }
    
    func saveTag(name: String, faceID: String) {
        let tag = FaceTag(id: faceID, name: name)
        tagStorage.saveTag(tag)
        tags[faceID] = name
        print("Success: Saved tag '\(name)' for \(faceID)")
    }
}
