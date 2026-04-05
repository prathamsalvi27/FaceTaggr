//
//  PhotoDetailView.swift
//  FaceTaggr
//
//  Created by Prathamesh Salvi on 03/04/26.
//

import SwiftUI
internal import Vision

struct PhotoDetailView: View {

    // MARK: - Properties
    
    let photoAsset: PhotoAsset
    @StateObject private var viewModel = PhotoDetailViewModel()
    @State private var selectedFaceID: String? = nil
    @State private var showTagInput = false
    @State private var tagInputName: String = ""

    // MARK: - Body
    
    var body: some View {
        ScrollView {
            VStack {
                if let image = viewModel.fullImage {
                    GeometryReader { geo in
                        ZStack(alignment: .topLeading) {
                            Image(uiImage: image)
                                .resizable()
                                .scaledToFit()
                                .frame(width: geo.size.width)

                            ForEach(
                                Array(photoAsset.faceObservations.enumerated()),
                                id: \.offset
                            ) { index, face in
                                let faceID = "\(photoAsset.id)_\(index)"
                                let box = convertBoundingBox(
                                    face.boundingBox,
                                    imageSize: geo.size
                                )

                                FaceBoundingView(
                                    rect: box,
                                    tag: viewModel.tags[faceID],
                                    onTap: {
                                        selectedFaceID = faceID
                                        tagInputName = viewModel.tags[faceID] ?? ""
                                        showTagInput = true
                                        print("Info: Tapped face \(faceID)")
                                    }
                                )
                            }
                        }
                        .contentShape(Rectangle())
                        .frame(
                            height: UIScreen.main.bounds.width * (image.size.height / image.size.width)
                        )
                    }
                    .aspectRatio(
                        CGSize(width: image.size.width, height: image.size.height),
                        contentMode: .fit
                    )
                } else {
                    ProgressView("Loading image...")
                        .frame(height: 300)
                }
            }
        }
        .navigationTitle("Detected Faces")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await viewModel.loadImage(for: photoAsset)
        }
        .sheet(isPresented: $showTagInput) {
            TagInputView(
                existingName: tagInputName,
                onSave: { name in
                    if let faceID = selectedFaceID {
                        viewModel.saveTag(name: name, faceID: faceID)
                    }
                    showTagInput = false
                },
                onCancel: {
                    showTagInput = false
                }
            )
            .presentationDetents([.height(220)])
            .presentationCornerRadius(16)
        }
    }

    // MARK: - Helper Methods
    
    private func convertBoundingBox(_ box: CGRect, imageSize: CGSize) -> CGRect {
        let x = box.origin.x * imageSize.width
        let y = (1 - box.origin.y - box.height) * imageSize.height
        let width = box.width * imageSize.width
        let height = box.height * imageSize.height
        return CGRect(x: x, y: y, width: width, height: height)
    }
}
