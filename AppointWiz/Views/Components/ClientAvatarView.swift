//
//  ClientAvatarView.swift
//  AppointWiz
//

import SwiftUI

struct ClientAvatarView: View {
    let client: Client
    var size: CGFloat = 44
    var backgroundColor: Color = Color(hex: "#E8956D")

    var body: some View {
        Group {
            if client.photoData != nil {
                StoredImageView(data: client.photoData)
            } else {
                Text(client.initials)
                    .font(size >= 60 ? .title.bold() : .subheadline.bold())
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(backgroundColor)
            }
        }
        .frame(width: size, height: size)
        .clipShape(Circle())
    }
}
