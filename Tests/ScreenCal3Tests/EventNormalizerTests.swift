import XCTest
@testable import ScreenCal3

final class EventNormalizerTests: XCTestCase {
    
    func testSuccessfulNormalization() throws {
        let visionEvent = VisionEvent(
            summary: "Team Meeting",
            startIso: "2024-01-15T14:00:00Z",
            endIso: "2024-01-15T15:00:00Z",
            location: "Conference Room A",
            confidence: 0.85
        )
        
        let normalized = EventNormalizer.normalize(visionEvent)
        XCTAssertNotNil(normalized)
        
        let result = try XCTUnwrap(normalized)
        XCTAssertEqual(result.summary, "Team Meeting")
        XCTAssertEqual(result.location, "Conference Room A")
        XCTAssertEqual(result.confidence, 0.85)
        
        // Check that dates are properly parsed
        let formatter = ISO8601DateFormatter()
        let expectedStart = formatter.date(from: "2024-01-15T14:00:00Z")!
        let expectedEnd = formatter.date(from: "2024-01-15T15:00:00Z")!
        
        XCTAssertEqual(result.startDate, expectedStart)
        XCTAssertEqual(result.endDate, expectedEnd)
    }
    
    func testNormalizationWithDefaultEndTime() throws {
        let visionEvent = VisionEvent(
            summary: "Quick Call",
            startIso: "2024-01-15T14:00:00Z",
            endIso: nil,
            location: nil,
            confidence: 0.7
        )
        
        let normalized = EventNormalizer.normalize(visionEvent)
        XCTAssertNotNil(normalized)
        
        let result = try XCTUnwrap(normalized)
        XCTAssertEqual(result.summary, "Quick Call")
        XCTAssertNil(result.location)
        
        // Check that end time is start + 1 hour
        let formatter = ISO8601DateFormatter()
        let expectedStart = formatter.date(from: "2024-01-15T14:00:00Z")!
        let expectedEnd = expectedStart.addingTimeInterval(3600) // +1 hour
        
        XCTAssertEqual(result.startDate, expectedStart)
        XCTAssertEqual(result.endDate, expectedEnd)
    }
    
    func testInvalidStartDate() throws {
        let visionEvent = VisionEvent(
            summary: "Invalid Event",
            startIso: "invalid-date",
            endIso: nil,
            location: nil,
            confidence: 0.5
        )
        
        let normalized = EventNormalizer.normalize(visionEvent)
        XCTAssertNil(normalized)
    }
    
    func testInvalidEndDate() throws {
        let visionEvent = VisionEvent(
            summary: "Invalid End Date",
            startIso: "2024-01-15T14:00:00Z",
            endIso: "invalid-end-date",
            location: nil,
            confidence: 0.5
        )
        
        let normalized = EventNormalizer.normalize(visionEvent)
        XCTAssertNotNil(normalized) // Should fall back to default end time
        
        let result = try XCTUnwrap(normalized)
        let formatter = ISO8601DateFormatter()
        let expectedStart = formatter.date(from: "2024-01-15T14:00:00Z")!
        let expectedEnd = expectedStart.addingTimeInterval(3600)
        
        XCTAssertEqual(result.startDate, expectedStart)
        XCTAssertEqual(result.endDate, expectedEnd)
    }
    
    func testEndDateBeforeStartDate() throws {
        let visionEvent = VisionEvent(
            summary: "Invalid Order",
            startIso: "2024-01-15T15:00:00Z",
            endIso: "2024-01-15T14:00:00Z",
            location: nil,
            confidence: 0.5
        )
        
        let normalized = EventNormalizer.normalize(visionEvent)
        XCTAssertNil(normalized)
    }
}
