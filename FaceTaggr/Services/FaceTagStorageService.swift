//
//  FaceTagStorageService.swift
//  FaceTaggr
//
//  Created by Prathamesh Salvi on 03/04/26.
//

import Foundation

class FaceTagStorageService {
 
    // MARK: - Properties
    
    private let clusterService = FaceClusterService()
 
    // MARK: - Face Registration
    
    /// Registers a face with its embedding data for clustering
    func registerFace(faceID: String, embeddingData: Data) {
        _ = clusterService.registerFace(faceID: faceID, embeddingData: embeddingData)
    }
 
    // MARK: - Tag Management
    
    /// Saves tag and applies it to entire cluster
    /// When you tag one face as "John", all matched faces get tagged as "John"
    func saveTag(_ tag: FaceTag) {
        if let clusterID = clusterService.getClusterID(for: tag.id) {
            clusterService.saveTag(name: tag.name, for: clusterID)
        }
    }
 
    /// Gets tag for a face through its cluster
    func getTag(for faceID: String) -> FaceTag? {
        guard let name = clusterService.getTag(for: faceID) else { return nil }
        return FaceTag(id: faceID, name: name)
    }
}
 
