//
//  PhotoGridView.swift
//  FaceTaggr
//
//  Created by Prathamesh Salvi on 03/04/26.
//


import SwiftUI
import Photos

struct PhotoGridView: View {
    
    // MARK: - Properties
    
    @StateObject private var viewModel = PhotoGridViewModel()
    
    private let columns = [
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible())
    ]
    
    // MARK: - Body
    
    var body: some View {
        NavigationStack {
            content
                .navigationTitle("Face Tagger")
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        if viewModel.isScanning || viewModel.isFetchingMore {
                            Button("Cancel") {
                                viewModel.cancelScan()
                            }
                            .foregroundStyle(.red)
                        } else {
                            Button {
                                Task { await viewModel.rescan() }
                            } label: {
                                Image(systemName: "arrow.clockwise")
                            }
                        }
                    }
                }
                .onAppear {
                    Task {
                        await viewModel.requestPermissionAndScan()
                    }
                }
        }
    }
    
    // MARK: - Content View
    
    @ViewBuilder
    private var content: some View {
        switch viewModel.permissionStatus {
        case .notDetermined:
            ProgressView("Requesting permission...")
            
        case .denied, .restricted:
            deniedView
            
        case .authorized, .limited:
            if viewModel.isScanning && viewModel.photoAssets.isEmpty {
                scanningView
            } else if !viewModel.isScanning
                        && !viewModel.isFetchingMore
                        && viewModel.photoAssets.isEmpty {
                emptyView
            } else {
                gridView
            }
            
        @unknown default:
            EmptyView()
        }
    }
    
    // MARK: - Grid View
    
    private var gridView: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 4) {
                ForEach(viewModel.photoAssets) { photoAsset in
                    NavigationLink(destination: PhotoDetailView(photoAsset: photoAsset)) {
                        PhotoThumbnailView(photoAsset: photoAsset)
                    }
                }
            }
            .padding(4)
            
            // Detects when bottom of content is visible on screen
            GeometryReader { geo in
                Color.clear
                    .preference(
                        key: ScrollOffsetKey.self,
                        value: geo.frame(in: .global).minY
                    )
            }
            .frame(height: 50)
            
            bottomStatus
        }
        .onPreferenceChange(ScrollOffsetKey.self) { value in
            // When trigger view comes on screen, load next page
            let screenHeight = UIScreen.main.bounds.height
            if value < screenHeight {
                Task {
                    await viewModel.scanNextPage()
                }
            }
        }
    }
    
    // MARK: - Bottom Status View
    
    @ViewBuilder
    private var bottomStatus: some View {
        if viewModel.isFetchingMore {
            VStack(spacing: 8) {
                ProgressView()
                Text("Scanning more photos...")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding()
        } else if !viewModel.hasMoreToScan && !viewModel.photoAssets.isEmpty {
            Text("All photos scanned")
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding()
        }
    }
    
    // MARK: - Scanning View
    
    private var scanningView: some View {
        VStack(spacing: 16) {
            ProgressView(value: viewModel.scanProgress)
                .padding(.horizontal)
            Text("Scanning photos... \(Int(viewModel.scanProgress * 100))%")
                .foregroundStyle(.secondary)
        }
        .padding()
    }
    
    // MARK: - Empty View
    
    private var emptyView: some View {
        VStack(spacing: 16) {
            Image(systemName: "photo.on.rectangle.angled")
                .font(.system(size: 60))
                .foregroundStyle(.secondary)
            Text("No faces found in your library")
                .foregroundStyle(.secondary)
            Button {
                Task { await viewModel.rescan() }
            } label: {
                Label("Scan Again", systemImage: "arrow.clockwise")
            }
            .buttonStyle(.borderedProminent)
        }
    }
    
    // MARK: - Denied View
    
    private var deniedView: some View {
        VStack(spacing: 16) {
            Image(systemName: "lock.fill")
                .font(.system(size: 60))
                .foregroundStyle(.secondary)
            Text("Photo access is required")
                .font(.headline)
            Text("Please allow access in Settings to scan your photos.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
            Button("Open Settings") {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
    }
}

// MARK: - Scroll Offset Preference Key

struct ScrollOffsetKey: PreferenceKey {
    static var defaultValue: CGFloat = .zero
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}
