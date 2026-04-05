//
//  PhotoThumbnailView.swift
//  FaceTaggr
//
//  Created by Prathamesh Salvi on 03/04/26.
//

import SwiftUI

struct PhotoThumbnailView: View {
    
    // MARK: - Properties
    
    let photoAsset: PhotoAsset
    @State private var thumbnail: UIImage?
    
    // MARK: - Body
    
    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            Group {
                if let thumbnail {
                    Image(uiImage: thumbnail)
                        .resizable()
                        .scaledToFill()
                } else {
                    Rectangle()
                        .fill(Color.gray.opacity(0.2))
                }
            }
            .frame(
                width: (UIScreen.main.bounds.width / 3) - 6,
                height: (UIScreen.main.bounds.width / 3) - 6
            )
            .clipped()
            
            // Face count badge
            Text("\(photoAsset.faceObservations.count) faces")
                .font(.caption2.bold())
                .padding(4)
                .background(.black.opacity(0.6))
                .foregroundStyle(.white)
                .cornerRadius(6)
                .padding(4)
        }
        .task {
            thumbnail = await PhotoLibraryService().loadThumbnail(
                for: photoAsset.asset,
                size: CGSize(width: 200, height: 200)
            )
        }
    }
}

