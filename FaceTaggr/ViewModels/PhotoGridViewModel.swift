//
//  PhotoGridViewModel.swift
//  FaceTaggr
//
//  Created by Prathamesh Salvi on 03/04/26.
//

import SwiftUI
import Photos
import Combine

@MainActor
class PhotoGridViewModel: ObservableObject {
    
    // MARK: - Published Properties
    
    @Published var photoAssets: [PhotoAsset] = []
    @Published var permissionStatus: PHAuthorizationStatus = .notDetermined
    @Published var isScanning: Bool = false
    @Published var isFetchingMore: Bool = false
    @Published var scanProgress: Double = 0.0
    
    // MARK: - Private Properties
    
    private let minimumPhotosBeforeWaiting = 90
    private var hasInitialScanStarted: Bool = false
    private var isScanNextPageRunning: Bool = false  // Prevents duplicate page fetches
    
    var hasMoreToScan: Bool {
        scanService.hasMoreToScan
    }
    
    // MARK: - Services
    
    private let photoLibraryService = PhotoLibraryService()
    private let scanService = PhotoScanService()
    
    // MARK: - Initialization
    
    init() {
        scanService.delegate = self
    }
    
    // MARK: - Permission Handling
    
    func requestPermissionAndScan() async {
        guard !hasInitialScanStarted else {
            print("Info: Scan already started, skipping")
            return
        }
        
        hasInitialScanStarted = true
        permissionStatus = await photoLibraryService.requestPhotoLibraryAccess()
        
        guard permissionStatus == .authorized || permissionStatus == .limited else {
            hasInitialScanStarted = false
            return
        }
        
        await initialScan()
    }
    
    // MARK: - Scanning Operations
    
    func initialScan() async {
        guard !isScanning else { return }
        
        photoAssets = []
        scanProgress = 0.0
        isScanning = true
        isScanNextPageRunning = false
        
        scanService.prepare()
        await scanNextPageInternal()
    }
    
    private func scanNextPageInternal() async {
        guard hasMoreToScan else {
            isScanning = false
            isFetchingMore = false
            isScanNextPageRunning = false
            return
        }
        
        await scanService.scanNextPage()
        
        if !hasMoreToScan {
            isScanning = false
            isFetchingMore = false
            isScanNextPageRunning = false
            return
        }
        
        if photoAssets.count < minimumPhotosBeforeWaiting {
            print("Info: \(photoAssets.count)/\(minimumPhotosBeforeWaiting) photos loaded, auto scanning next page")
            await scanNextPageInternal()
        } else {
            print("Info: \(photoAssets.count) photos ready, waiting for user scroll")
            isScanning = false
            isFetchingMore = false
            isScanNextPageRunning = false
        }
    }
    
    func scanNextPage() async {
        // Prevents duplicate calls when user scrolls quickly
        guard !isScanning,
              !isFetchingMore,
              !isScanNextPageRunning,
              hasMoreToScan else {
            print("Info: Scan blocked - isScanning: \(isScanning), isFetching: \(isFetchingMore), isRunning: \(isScanNextPageRunning)")
            return
        }
        
        isScanNextPageRunning = true
        isFetchingMore = true
        await scanNextPageInternal()
    }
    
    func cancelScan() {
        scanService.cancelScan()
        isScanning = false
        isFetchingMore = false
        isScanNextPageRunning = false
    }
    
    func rescan() async {
        hasInitialScanStarted = false
        cancelScan()
        await initialScan()
    }
}

// MARK: - PhotoScanDelegate

extension PhotoGridViewModel: PhotoScanDelegate {
    
    func didFind(photoAsset: PhotoAsset) {
        guard !photoAssets.contains(where: { $0.id == photoAsset.id }) else {
            print("Warning: Duplicate photo skipped - \(photoAsset.id)")
            return
        }
        photoAssets.append(photoAsset)
    }
    
    func didUpdateProgress(_ progress: Double) {
        scanProgress = progress
    }
    
    func didFinishPage() {
        // Continuation handled by scanNextPageInternal
    }
    
    func didFinishAllScanning() {
        isScanning = false
        isFetchingMore = false
        isScanNextPageRunning = false
        print("Success: Scan complete - \(photoAssets.count) photos with faces found")
    }
}
