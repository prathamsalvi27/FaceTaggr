//
//  PhotoScanService.swift
//  FaceTaggr
//
//  Created by Prathamesh Salvi on 04/04/26.
//

import Photos
import UIKit

protocol PhotoScanDelegate: AnyObject {
    func didFind(photoAsset: PhotoAsset)
    func didUpdateProgress(_ progress: Double)
    func didFinishPage()
    func didFinishAllScanning()
}

class PhotoScanService {
    
    // MARK: - Properties
    
    weak var delegate: PhotoScanDelegate?
    
    private let photoLibraryService = PhotoLibraryService()
    private let faceDetectionService = FaceDetectionService()
    
    private var allAssets: [PHAsset] = []
    private var cursor: String? = nil
    private var scannedCount: Int = 0
    private let pageSize: Int = 50
    private var scanTask: Task<Void, Never>?
    
    // MARK: - Computed Properties
    
    var hasMoreToScan: Bool {
        scannedCount < allAssets.count
    }
    
    var totalAssets: Int {
        allAssets.count
    }
    
    var currentCursor: String? {
        cursor
    }
    
    // MARK: - Setup
    
    func prepare() {
        allAssets = photoLibraryService.fetchAllPhotos()
        cursor = nil
        scannedCount = 0
        print("Info: Total assets to scan - \(allAssets.count)")
    }
    
    func reset() {
        cancelScan()
        allAssets = []
        cursor = nil
        scannedCount = 0
    }
    
    // MARK: - Scanning
    
    func scanNextPage() async {
        guard hasMoreToScan else {
            delegate?.didFinishAllScanning()
            return
        }
        
        let startIndex = scannedCount
        let endIndex = min(startIndex + pageSize, allAssets.count)
        
        guard startIndex < allAssets.count else {
            print("Warning: Start index out of bounds, finishing scan")
            delegate?.didFinishAllScanning()
            return
        }
        
        let batch = Array(allAssets[startIndex..<endIndex])
        let total = Double(allAssets.count)
        
        print("Info: Scanning batch from \(startIndex) to \(endIndex) of \(allAssets.count)")
        
        scanTask = Task {
            for asset in batch {
                if Task.isCancelled {
                    print("Info: Scan cancelled at position \(self.scannedCount)")
                    break
                }
                
                if let fullImage = await self.photoLibraryService.loadImage(
                    for: asset,
                    targetSize: CGSize(width: 1080, height: 1080)
                ) {
                    let faces = await self.faceDetectionService.detectFaces(fullImage)
                    
                    if !faces.isEmpty {
                        let photoAsset = PhotoAsset(
                            id: asset.localIdentifier,
                            asset: asset,
                            faceObservations: faces
                        )
                        await MainActor.run {
                            self.delegate?.didFind(photoAsset: photoAsset)
                        }
                        print("Success: Face found in asset \(asset.localIdentifier)")
                    }
                } else {
                    print("Warning: Failed to load asset \(asset.localIdentifier), skipping")
                }
                
                // Always advance cursor regardless of success or failure
                await advanceCursor(to: asset, total: total)
            }
        }
        
        await scanTask?.value
        
        if !hasMoreToScan {
            print("Success: All \(allAssets.count) assets scanned")
            delegate?.didFinishAllScanning()
        } else {
            print("Info: Page complete - \(scannedCount)/\(allAssets.count) scanned")
            delegate?.didFinishPage()
        }
    }
    
    // MARK: - Helper Methods
    
    private func advanceCursor(to asset: PHAsset, total: Double) async {
        cursor = asset.localIdentifier
        scannedCount += 1
        
        let progress = Double(scannedCount) / total
        await MainActor.run {
            self.delegate?.didUpdateProgress(progress)
        }
    }
    
    func cancelScan() {
        scanTask?.cancel()
    }
}
