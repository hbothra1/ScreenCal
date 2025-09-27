import XCTest
@testable import ScreenCal3

final class AppRouterTests: XCTestCase {
    
    func testWhatsAppDetection() throws {
        // Test WhatsApp desktop app
        let whatsappDesktop = CaptureContext(
            bundleId: "net.whatsapp.WhatsApp",
            windowTitle: "WhatsApp",
            appName: "WhatsApp"
        )
        XCTAssertEqual(AppRouter.detect(whatsappDesktop), .whatsapp)
        
        // Test WhatsApp web
        let whatsappWeb = CaptureContext(
            bundleId: "com.apple.Safari",
            windowTitle: "WhatsApp Web",
            appName: "Safari"
        )
        XCTAssertEqual(AppRouter.detect(whatsappWeb), .whatsapp)
        
        // Test WhatsApp in title
        let whatsappInTitle = CaptureContext(
            bundleId: "com.apple.Safari",
            windowTitle: "WhatsApp - Chat with John",
            appName: "Safari"
        )
        XCTAssertEqual(AppRouter.detect(whatsappInTitle), .whatsapp)
    }
    
    func testNonWhatsAppDetection() throws {
        // Test Safari
        let safari = CaptureContext(
            bundleId: "com.apple.Safari",
            windowTitle: "Apple - Safari",
            appName: "Safari"
        )
        XCTAssertEqual(AppRouter.detect(safari), .unknown)
        
        // Test Finder
        let finder = CaptureContext(
            bundleId: "com.apple.finder",
            windowTitle: "Finder",
            appName: "Finder"
        )
        XCTAssertEqual(AppRouter.detect(finder), .unknown)
        
        // Test Terminal
        let terminal = CaptureContext(
            bundleId: "com.apple.Terminal",
            windowTitle: "Terminal",
            appName: "Terminal"
        )
        XCTAssertEqual(AppRouter.detect(terminal), .unknown)
    }
    
    func testCaseInsensitiveDetection() throws {
        // Test lowercase
        let lowercase = CaptureContext(
            bundleId: "net.whatsapp.whatsapp",
            windowTitle: "whatsapp",
            appName: "whatsapp"
        )
        XCTAssertEqual(AppRouter.detect(lowercase), .whatsapp)
        
        // Test mixed case
        let mixedCase = CaptureContext(
            bundleId: "net.WhatsApp.WhatsApp",
            windowTitle: "WhatsApp Web",
            appName: "Safari"
        )
        XCTAssertEqual(AppRouter.detect(mixedCase), .whatsapp)
    }
}
