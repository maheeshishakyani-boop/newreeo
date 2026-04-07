//
//  AssetCategory.swift
//  CAFMField
//
//  Created by maheeshi on 18/01/1405 AP.
//

//
//  AssetCategory.swift
//  CAFMField
//
//  Location: Models/AssetCategory.swift
//

import Foundation
import FirebaseFirestore

struct AssetCategory: Identifiable, Codable {
    @DocumentID var id: String?
    var name: String
    var icon: String          // SF Symbol name
    var colorHex: String      // hex color for display
    var description: String?
    var createdBy: String
    var isActive: Bool
    @ServerTimestamp var createdAt: Timestamp?

    init(name: String, icon: String = "wrench.and.screwdriver",
         colorHex: String = "007AFF", description: String? = nil,
         createdBy: String, isActive: Bool = true) {
        self.name = name
        self.icon = icon
        self.colorHex = colorHex
        self.description = description
        self.createdBy = createdBy
        self.isActive = isActive
    }
}
