//
//  KPIConfig.swift
//  CAFMField
//
//  Created by maheeshi on 18/01/1405 AP.
//

//
//  KPIConfig.swift
//  CAFMField
//
//  Location: Models/KPIConfig.swift
//

import Foundation
import FirebaseFirestore

/// Stores the target response and resolution times per urgency level.
/// These are set by the supervisor and used to evaluate KPI compliance.
struct KPIConfig: Identifiable, Codable {
    @DocumentID var id: String?
    var priority: String               // "EMERGENCY", "URGENT", "NORMAL"
    var responseTimeMinutes: Double     // target response time
    var resolutionTimeMinutes: Double   // target resolution time
    var createdBy: String
    @ServerTimestamp var createdAt: Timestamp?

    init(priority: String, responseTimeMinutes: Double,
         resolutionTimeMinutes: Double, createdBy: String) {
        self.priority = priority
        self.responseTimeMinutes = responseTimeMinutes
        self.resolutionTimeMinutes = resolutionTimeMinutes
        self.createdBy = createdBy
    }

    /// Default configs for initial setup
    static var defaults: [KPIConfig] {
        [
            KPIConfig(priority: "EMERGENCY", responseTimeMinutes: 15, resolutionTimeMinutes: 60, createdBy: ""),
            KPIConfig(priority: "URGENT", responseTimeMinutes: 60, resolutionTimeMinutes: 240, createdBy: ""),
            KPIConfig(priority: "NORMAL", responseTimeMinutes: 240, resolutionTimeMinutes: 1440, createdBy: ""),
        ]
    }
}

/// Result of evaluating a completed work order against KPI targets
struct KPIResult {
    let workOrder: WorkOrder
    let config: KPIConfig?
    let responseTimeMet: Bool
    let resolutionTimeMet: Bool
    let overallMet: Bool

    var responseTimeActual: Double { workOrder.responseTimeMinutes ?? 0 }
    var resolutionTimeActual: Double { workOrder.resolutionTimeMinutes ?? 0 }
    var responseTimeTarget: Double { config?.responseTimeMinutes ?? 0 }
    var resolutionTimeTarget: Double { config?.resolutionTimeMinutes ?? 0 }
}
