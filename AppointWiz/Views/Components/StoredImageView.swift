//
//  StoredImageView.swift
//  AppointWiz
//

import SwiftUI

#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

struct StoredImageView: View {
    let data: Data?

    var body: some View {
        Group {
            if let data {
                #if canImport(UIKit)
                if let image = UIImage(data: data) {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                }
                #elseif canImport(AppKit)
                if let image = NSImage(data: data) {
                    Image(nsImage: image)
                        .resizable()
                        .scaledToFill()
                }
                #endif
            }
        }
    }
}
