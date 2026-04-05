//
//  FaceBoundingView.swift
//  FaceTaggr
//
//  Created by Prathamesh Salvi on 03/04/26.
//

import SwiftUI

struct FaceBoundingView: View {

    // MARK: - Properties
    
    let rect: CGRect
    let tag: String?
    let onTap: () -> Void

    // MARK: - Body
    
    var body: some View {
        ZStack(alignment: .bottom) {
            Rectangle()
                .stroke(Color.yellow, lineWidth: 2)
                .frame(width: rect.width, height: rect.height)
                .contentShape(Rectangle())
            
            if let tag = tag, !tag.isEmpty {
                Text(tag)
                    .font(.caption2.bold())
                    .padding(3)
                    .background(.black.opacity(0.7))
                    .foregroundStyle(.yellow)
                    .cornerRadius(4)
                    .offset(y: 16)
            }
        }
        .position(x: rect.midX, y: rect.midY)
        .onTapGesture {
            print("Info: Face tapped at position \(rect)")
            onTap()
        }
    }
}
