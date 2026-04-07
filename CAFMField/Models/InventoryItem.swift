//
//  InventoryItem.swift
//  CAFMField
//
//  Created by maheeshi on 18/01/1405 AP.
//

//
//  InventoryItem.swift
//  CAFMField
//
//  Location: Models/InventoryItem.swift
//

import Foundation
import FirebaseFirestore

struct InventoryItem: Identifiable, Codable {
    @DocumentID var id: String?
    var name: String
    var sku: String
    var quantity: Int
    var unit: String           // "pcs", "kg", "liters", "meters", "sets"
    var minimumStock: Int
    var category: String
    var location: String       // storage location
    var notes: String?
    var createdBy: String
    var isActive: Bool
    @ServerTimestamp var createdAt: Timestamp?
    var updatedAt: Date?

    var isLowStock: Bool { quantity <= minimumStock }

    init(name: String, sku: String, quantity: Int, unit: String = "pcs",
         minimumStock: Int = 5, category: String, location: String,
         notes: String? = nil, createdBy: String, isActive: Bool = true) {
        self.name = name
        self.sku = sku
        self.quantity = quantity
        self.unit = unit
        self.minimumStock = minimumStock
        self.category = category
        self.location = location
        self.notes = notes
        self.createdBy = createdBy
        self.isActive = isActive
    }
}
