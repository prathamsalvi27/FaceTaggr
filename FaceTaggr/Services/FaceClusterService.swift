//
//  FaceClusterService.swift
//  FaceTaggr
//
//  Created by Prathamesh Salvi on 05/04/26.
//

internal import Vision
import Foundation

class FaceClusterService {

    // MARK: - Properties
    
    // Maps faceID to clusterID
    private var faceToCluster: [String: String] = [:]

    // Maps clusterID to tag name
    private var clusterTags: [String: String] = [:]

    // Maps faceID to serialized VNFeaturePrintObservation data
    private var faceEmbeddings: [String: Data] = [:]

    private let embeddingService = FaceEmbeddingService()
    
    // Storage key to avoid loading old format data
    private let storageKey = "face_cluster_data_v2"

    // MARK: - Initialization
    
    init() {
        loadFromStorage()
    }

    // MARK: - Face Registration
    
    func registerFace(faceID: String, embeddingData: Data) -> String {

        // Return existing cluster if already registered
        if let existingCluster = faceToCluster[faceID] {
            print("Info: Already registered \(faceID) in cluster \(existingCluster)")
            return existingCluster
        }

        // Deserialize new embedding before storing to prevent self-matching
        guard let newPrint = embeddingService.deserialize(embeddingData) else {
            print("Warning: Could not deserialize embedding for \(faceID), creating solo cluster")
            return createNewCluster(for: faceID, embeddingData: embeddingData)
        }

        // Try to match against already stored embeddings
        for (existingFaceID, existingData) in faceEmbeddings {
            guard let existingPrint = embeddingService.deserialize(existingData) else { continue }

            if embeddingService.isSamePerson(newPrint, existingPrint) {
                // Found a match, join that cluster
                if let clusterID = faceToCluster[existingFaceID] {
                    faceToCluster[faceID] = clusterID
                    faceEmbeddings[faceID] = embeddingData
                    saveToStorage()
                    print("Success: Matched \(faceID) to existing cluster \(clusterID)")
                    return clusterID
                }
            }
        }

        // No match found, create new cluster
        return createNewCluster(for: faceID, embeddingData: embeddingData)
    }

    private func createNewCluster(for faceID: String, embeddingData: Data) -> String {
        let newClusterID = UUID().uuidString
        faceToCluster[faceID] = newClusterID
        faceEmbeddings[faceID] = embeddingData
        saveToStorage()
        print("Info: Created new cluster \(newClusterID) for \(faceID)")
        return newClusterID
    }

    // MARK: - Tag Management
    
    func saveTag(name: String, for clusterID: String) {
        clusterTags[clusterID] = name
        saveToStorage()
        print("Success: Saved tag '\(name)' for cluster \(clusterID)")
    }

    func getTag(for faceID: String) -> String? {
        guard let clusterID = faceToCluster[faceID] else { return nil }
        return clusterTags[clusterID]
    }

    func getClusterID(for faceID: String) -> String? {
        faceToCluster[faceID]
    }

    // MARK: - Persistence
    
    /// Saves cluster data to UserDefaults
    /// Note: UserDefaults has soft limit of around 1MB
    /// For production apps with many photos, consider CoreData or FileManager
    private func saveToStorage() {
        let payload: [String: Any] = [
            "faceToCluster": faceToCluster,
            "clusterTags": clusterTags,
            "faceEmbeddings": faceEmbeddings
        ]
        UserDefaults.standard.set(payload, forKey: storageKey)
    }

    private func loadFromStorage() {
        guard let data = UserDefaults.standard.dictionary(forKey: storageKey) else {
            print("Info: No stored cluster data found")
            return
        }
        faceToCluster = data["faceToCluster"] as? [String: String] ?? [:]
        clusterTags = data["clusterTags"] as? [String: String] ?? [:]
        faceEmbeddings = data["faceEmbeddings"] as? [String: Data] ?? [:]
        print("Success: Loaded \(faceEmbeddings.count) embeddings and \(clusterTags.count) tags from storage")
    }

    func reset() {
        faceToCluster = [:]
        clusterTags = [:]
        faceEmbeddings = [:]
        UserDefaults.standard.removeObject(forKey: storageKey)
        print("Info: Cluster data reset")
    }
}
