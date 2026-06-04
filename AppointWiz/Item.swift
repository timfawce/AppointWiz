//
//  Item.swift
//  AppointWiz
//
//  Created by TJF on 4/6/2026.
//

import Foundation
import SwiftData

@Model
final class Item {
    var timestamp: Date
    
    init(timestamp: Date) {
        self.timestamp = timestamp
    }
}
