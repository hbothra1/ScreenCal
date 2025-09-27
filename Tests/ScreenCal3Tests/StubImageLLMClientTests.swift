import XCTest
@testable import ScreenCal3

final class StubImageLLMClientTests: XCTestCase {
    
    func testStubClientReturnsNilForNeutralTitle() async throws {
        let client = StubImageLLMClient()
        let context = CaptureContext(
            bundleId: "net.whatsapp.WhatsApp",
            windowTitle: "WhatsApp",
            appName: "WhatsApp"
        )
        
        // Create a dummy image
        let image = NSImage(size: NSSize(width: 100, height: 100))
        
        let result = try await client.extractEvent(from: image, context: context)
        XCTAssertNil(result)
    }
    
    func testStubClientReturnsEventForMeetingTitle() async throws {
        let client = StubImageLLMClient()
        let context = CaptureContext(
            bundleId: "net.whatsapp.WhatsApp",
            windowTitle: "WhatsApp - Team Meeting",
            appName: "WhatsApp"
        )
        
        // Create a dummy image
        let image = NSImage(size: NSSize(width: 100, height: 100))
        
        let result = try await client.extractEvent(from: image, context: context)
        XCTAssertNotNil(result)
        
        let event = try XCTUnwrap(result)
        XCTAssertEqual(event.summary, "Team Meeting")
        XCTAssertEqual(event.startIso, "2024-01-15T14:00:00Z")
        XCTAssertEqual(event.endIso, "2024-01-15T15:00:00Z")
        XCTAssertEqual(event.location, "Conference Room A")
        XCTAssertEqual(event.confidence, 0.85)
    }
    
    func testStubClientReturnsEventForCallTitle() async throws {
        let client = StubImageLLMClient()
        let context = CaptureContext(
            bundleId: "net.whatsapp.WhatsApp",
            windowTitle: "WhatsApp - Video Call",
            appName: "WhatsApp"
        )
        
        // Create a dummy image
        let image = NSImage(size: NSSize(width: 100, height: 100))
        
        let result = try await client.extractEvent(from: image, context: context)
        XCTAssertNotNil(result)
        
        let event = try XCTUnwrap(result)
        XCTAssertEqual(event.summary, "Team Meeting")
        XCTAssertEqual(event.confidence, 0.85)
    }
    
    func testStubClientReturnsEventForAppointmentTitle() async throws {
        let client = StubImageLLMClient()
        let context = CaptureContext(
            bundleId: "net.whatsapp.WhatsApp",
            windowTitle: "WhatsApp - Doctor Appointment",
            appName: "WhatsApp"
        )
        
        // Create a dummy image
        let image = NSImage(size: NSSize(width: 100, height: 100))
        
        let result = try await client.extractEvent(from: image, context: context)
        XCTAssertNotNil(result)
        
        let event = try XCTUnwrap(result)
        XCTAssertEqual(event.summary, "Team Meeting")
        XCTAssertEqual(event.confidence, 0.85)
    }
    
    func testStubClientReturnsNilForNonWhatsAppApp() async throws {
        let client = StubImageLLMClient()
        let context = CaptureContext(
            bundleId: "com.apple.Safari",
            windowTitle: "Safari - Team Meeting",
            appName: "Safari"
        )
        
        // Create a dummy image
        let image = NSImage(size: NSSize(width: 100, height: 100))
        
        let result = try await client.extractEvent(from: image, context: context)
        XCTAssertNil(result)
    }
}
