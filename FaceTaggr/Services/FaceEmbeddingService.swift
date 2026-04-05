//
//  FaceEmbeddingService.swift
//  FaceTaggr
//
//  Created by Prathamesh Salvi on 05/04/26.
//

internal import Vision
import UIKit

class FaceEmbeddingService {

    // MARK: - Generate Feature Print
    
    /// Generates feature print for a detected face observation
    /// Crops face region first to improve matching accuracy
    func generateFeaturePrint(
        for observation: VNFaceObservation,
        in image: UIImage
    ) -> VNFeaturePrintObservation? {
        guard let cgImage = image.cgImage else {
            print("Error: cgImage conversion failed")
            return nil
        }

        // Crop face region first for better accuracy
        let imageWidth = cgImage.width
        let imageHeight = cgImage.height

        let faceRect = VNImageRectForNormalizedRect(
            observation.boundingBox,
            imageWidth,
            imageHeight
        )

        // Add small padding around face for better context
        let padding: CGFloat = 20
        let paddedRect = faceRect.insetBy(dx: -padding, dy: -padding)
        let clampedRect = paddedRect.intersection(
            CGRect(x: 0, y: 0, width: imageWidth, height: imageHeight)
        )

        guard let croppedFace = cgImage.cropping(to: clampedRect) else {
            print("Error: Failed to crop face region")
            return nil
        }

        let request = VNGenerateImageFeaturePrintRequest()
        let handler = VNImageRequestHandler(cgImage: croppedFace, options: [:])

        do {
            try handler.perform([request])
            let result = request.results?.first as? VNFeaturePrintObservation
            print("Success: Feature print generated for face")
            return result
        } catch {
            print("Error: Feature print generation failed - \(error)")
            return nil
        }
    }

    // MARK: - Serialization
    
    /// Converts feature print to Data for storage
    func serialize(_ featurePrint: VNFeaturePrintObservation) -> Data? {
        try? NSKeyedArchiver.archivedData(
            withRootObject: featurePrint,
            requiringSecureCoding: true
        )
    }

    /// Converts stored Data back to feature print
    func deserialize(_ data: Data) -> VNFeaturePrintObservation? {
        try? NSKeyedUnarchiver.unarchivedObject(
            ofClass: VNFeaturePrintObservation.self,
            from: data
        )
    }

    // MARK: - Comparison
    
    /// Compares two feature prints to check if they are the same person
    /// Distance close to 0.0 means same person, higher means different
    /// Default threshold is 0.6, adjust based on your accuracy needs
    func isSamePerson(
        _ print1: VNFeaturePrintObservation,
        _ print2: VNFeaturePrintObservation,
        threshold: Float = 0.6
    ) -> Bool {
        var distance: Float = 0
        do {
            try print1.computeDistance(&distance, to: print2)
            print("Face comparison distance: \(distance), match: \(distance < threshold)")
            return distance < threshold
        } catch {
            print("Error: Distance computation failed - \(error)")
            return false
        }
    }
}
