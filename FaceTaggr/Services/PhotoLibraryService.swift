//
//  PhotoLibraryService.swift
//  FaceTaggr
//
//  Created by Prathamesh Salvi on 03/04/26.
//

import Foundation
import Photos
import UIKit

class PhotoLibraryService {
    
    // MARK: - Permissions
    
    func requestPhotoLibraryAccess() async -> PHAuthorizationStatus {
        await PHPhotoLibrary.requestAuthorization(for : .readWrite)
    }
    
    // MARK: - Fetch Photos
    
    func fetchAllPhotos() -> [PHAsset] {
        
        let options: PHFetchOptions = PHFetchOptions()
        options.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: false)]
        options.predicate = NSPredicate(format: "mediaType == %d", PHAssetMediaType.image.rawValue)
        
        let result = PHAsset.fetchAssets(with: options)
        var assets: [PHAsset] = []
        result.enumerateObjects { asset, _, _ in
            assets.append(asset)
        }
        
        return assets
    }
    
    // MARK: - Image Loading
    
    func loadImage(for asset: PHAsset, targetSize: CGSize = PHImageManagerMaximumSize) async -> UIImage? {
           await withCheckedContinuation { continuation in
               let options = PHImageRequestOptions()
               options.deliveryMode = .highQualityFormat
               options.isNetworkAccessAllowed = true
               options.isSynchronous = false

               PHImageManager.default().requestImage(
                   for: asset,
                   targetSize: targetSize,
                   contentMode: .aspectFit,
                   options: options
               ) { image, _ in
                   continuation.resume(returning: image)
               }
           }
       }
        
    func loadThumbnail(for asset: PHAsset, size: CGSize = CGSize(width: 200, height: 200)) async -> UIImage? {
        await loadImage(for: asset, targetSize: size)
    }
    
}
