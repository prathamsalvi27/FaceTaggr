//
//  Created by Prathamesh Salvi on 03/04/26.
//

import Foundation
import Photos
internal import Vision

struct PhotoAsset: Identifiable {
    
    // MARK: - Properties
    
    let id: String
    let asset: PHAsset
    var faceObservations: [VNFaceObservation] = []
    var faceEmbeddings: [[Float]] = []  // One embedding per detected face
    
    // MARK: - Computed Properties
    
    var hasFaces: Bool {
        !faceObservations.isEmpty
    }
}
