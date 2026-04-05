//
//  FaceDetectionService.swift
//  FaceTaggr
//
//  Created by Prathamesh Salvi on 03/04/26.
//

import Foundation
import UIKit
internal import Vision

class FaceDetectionService {
    
    // MARK: - Face Detection
    
    func detectFaces(_ image: UIImage) async -> [VNFaceObservation] {
        guard let cgImage = image.cgImage else {
            print("Error: cgImage conversion failed")
            return []
        }
        
        print("Info: Starting face detection, image size: \(image.size)")
        
        return await Task.detached(priority: .userInitiated) {
            var observations: [VNFaceObservation] = []
            
            let request = VNDetectFaceRectanglesRequest()
            
            // Use appropriate revision based on environment
            // Revision 2 works on Simulator, Revision 3 needs Neural Engine on real device
            #if targetEnvironment(simulator)
            request.revision = VNDetectFaceRectanglesRequestRevision2
            print("Info: Running on Simulator, using Revision 2")
            #else
            request.revision = VNDetectFaceRectanglesRequestRevision3
            print("Info: Running on Device, using Revision 3")
            #endif
            
            let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
            
            do {
                try handler.perform([request])
                observations = request.results ?? []
                print("Success: Detection complete, faces found: \(observations.count)")
                
                for (index, face) in observations.enumerated() {
                    print("Info: Face \(index) - boundingBox: \(face.boundingBox), confidence: \(face.confidence)")
                }
                
            } catch {
                print("Error: Detection failed - \(error.localizedDescription)")
                print("Error: Full error details - \(error)")
            }
            
            return observations
        }.value
    }
    
}
