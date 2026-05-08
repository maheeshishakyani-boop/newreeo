//
//  GeofenceHelperTests.swift
//  CAFMField
//
//  Created by maheeshi on 2026-05-07.
//

import XCTest
import CoreLocation
@testable import CAFMField

final class GeofenceHelperTests: XCTestCase {

    // A simple square polygon around lat 6.9271, lng 79.8612
    private let squarePolygon: [CLLocationCoordinate2D] = [
        CLLocationCoordinate2D(latitude: 6.9260, longitude: 79.8600),
        CLLocationCoordinate2D(latitude: 6.9280, longitude: 79.8600),
        CLLocationCoordinate2D(latitude: 6.9280, longitude: 79.8624),
        CLLocationCoordinate2D(latitude: 6.9260, longitude: 79.8624)
    ]

    // MARK: - Point inside polygon

    func test_pointInsideSquare_returnsTrue() {
        let center = CLLocationCoordinate2D(latitude: 6.9271, longitude: 79.8612)
        XCTAssertTrue(GeofenceHelper.isPointInside(center, polygon: squarePolygon))
    }

    // MARK: - Point outside polygon

    func test_pointOutsideSquare_returnsFalse() {
        let outside = CLLocationCoordinate2D(latitude: 6.9300, longitude: 79.8700)
        XCTAssertFalse(GeofenceHelper.isPointInside(outside, polygon: squarePolygon))
    }

    // MARK: - Edge cases

    func test_emptyPolygon_returnsFalse() {
        let point = CLLocationCoordinate2D(latitude: 6.9271, longitude: 79.8612)
        XCTAssertFalse(GeofenceHelper.isPointInside(point, polygon: []))
    }

    func test_twoPointPolygon_returnsFalse() {
        let twoPoints = [
            CLLocationCoordinate2D(latitude: 6.9260, longitude: 79.8600),
            CLLocationCoordinate2D(latitude: 6.9280, longitude: 79.8600)
        ]
        let point = CLLocationCoordinate2D(latitude: 6.9271, longitude: 79.8610)
        XCTAssertFalse(GeofenceHelper.isPointInside(point, polygon: twoPoints))
    }

    func test_pointFarOutside_returnsFalse() {
        let veryFar = CLLocationCoordinate2D(latitude: 0.0, longitude: 0.0)
        XCTAssertFalse(GeofenceHelper.isPointInside(veryFar, polygon: squarePolygon))
    }

    // MARK: - Circle boundary detection

    func test_detectCircle_returnsRadiusForCirclePoints() {
        let center = CLLocationCoordinate2D(latitude: 6.9271, longitude: 79.8612)
        let radius = 50.0
        let points = BoundaryEditorView.generateCirclePoints(
            center: center,
            radiusMeters: radius,
            segments: 64
        )
        let detected = BoundaryEditorView.detectCircle(points: points, assetCenter: center)
        XCTAssertNotNil(detected)
        XCTAssertEqual(detected!, radius, accuracy: 5.0)  // ±5m tolerance
    }

    func test_detectCircle_returnsNilForPolygon() {
        let assetCenter = CLLocationCoordinate2D(latitude: 6.9271, longitude: 79.8612)
        let detected = BoundaryEditorView.detectCircle(points: squarePolygon, assetCenter: assetCenter)
        XCTAssertNil(detected)
    }

    func test_detectCircle_returnsNilForFewerThan20Points() {
        let center = CLLocationCoordinate2D(latitude: 6.9271, longitude: 79.8612)
        let fewPoints = BoundaryEditorView.generateCirclePoints(
            center: center,
            radiusMeters: 30,
            segments: 10  // less than 20
        )
        let detected = BoundaryEditorView.detectCircle(points: fewPoints, assetCenter: center)
        XCTAssertNil(detected)
    }
}
