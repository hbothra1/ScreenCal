import AppKit
import Foundation
import ScreenCaptureKit

/// Context information about the captured window
public struct CaptureContext {
    public let bundleId: String
    public let windowTitle: String
    public let appName: String
    
    public init(bundleId: String, windowTitle: String, appName: String) {
        self.bundleId = bundleId
        self.windowTitle = windowTitle
        self.appName = appName
    }
}

/// Result of window capture operation
public struct CaptureResult {
    public let image: NSImage?
    public let context: CaptureContext?
    public let error: Error?
    
    public init(image: NSImage?, context: CaptureContext?, error: Error?) {
        self.image = image
        self.context = context
        self.error = error
    }
}

/// Handles capturing the frontmost window
public struct FrontmostCapture {
    /// Captures the frontmost window
    /// - Returns: CaptureResult containing the image, context, and any error
    public static func capture() -> CaptureResult {
        Log.section("Frontmost Capture")
        
        // Get the frontmost application
        guard let frontmostApp = NSWorkspace.shared.frontmostApplication else {
            let error = NSError(domain: "FrontmostCapture", code: 1, userInfo: [NSLocalizedDescriptionKey: "No frontmost application"])
            Log.error("No frontmost application found")
            Log.kv(["stage": "capture", "error": "no_frontmost_app"])
            return CaptureResult(image: nil, context: nil, error: error)
        }
        
        let bundleId = frontmostApp.bundleIdentifier ?? "unknown"
        let appName = frontmostApp.localizedName ?? "Unknown App"
        
        Log.info("Frontmost app: \(appName) (\(bundleId))")
        
        // Get the frontmost window title
        let windowTitle = getFrontmostWindowTitle()
        Log.info("Window title: \(windowTitle)")
        
        let context = CaptureContext(
            bundleId: bundleId,
            windowTitle: windowTitle,
            appName: appName
        )
        
        Log.kv(["stage": "capture", "app": appName, "bundle_id": bundleId, "title": windowTitle])
        
        // Capture the window using ScreenCaptureKit
        let semaphore = DispatchSemaphore(value: 0)
        var capturedImage: NSImage?
        var captureError: Error?
        
        Task {
            do {
                capturedImage = try await captureWindow()
                if capturedImage != nil {
                    Log.info("Window captured successfully")
                    // Save screenshot to project folder for debugging
                    saveScreenshot(capturedImage!)
                } else {
                    Log.warn("Window capture returned nil image")
                }
            } catch {
                Log.error("Window capture failed: \(error.localizedDescription)")
                captureError = error
            }
            
            semaphore.signal()
        }
        
        // Wait for capture to complete
        let result = semaphore.wait(timeout: .now() + 10.0)
        
        if result == .timedOut {
            let timeoutError = NSError(domain: "FrontmostCapture", code: 2, userInfo: [NSLocalizedDescriptionKey: "Capture timeout"])
            Log.error("Window capture timed out")
            Log.kv(["stage": "capture", "error": "timeout"])
            return CaptureResult(image: nil, context: context, error: timeoutError)
        }
        
        if let error = captureError {
            Log.kv(["stage": "capture", "error": "capture_failed"])
            return CaptureResult(image: nil, context: context, error: error)
        }
        
        Log.kv(["stage": "capture", "result": "success"])
        return CaptureResult(image: capturedImage, context: context, error: nil)
    }
    
    /// Captures the frontmost window using ScreenCaptureKit
    /// - Returns: NSImage of the captured window
    private static func captureWindow() async throws -> NSImage? {
        Log.info("Starting window capture using SCScreenshotManager")
        
        // Get available content
        let availableContent = try await SCShareableContent.excludingDesktopWindows(false, onScreenWindowsOnly: true)
        
        Log.info("Found \(availableContent.windows.count) available windows")
        
        // Get the frontmost application to match against
        guard let frontmostApp = NSWorkspace.shared.frontmostApplication else {
            throw NSError(domain: "FrontmostCapture", code: 3, userInfo: [NSLocalizedDescriptionKey: "No frontmost application"])
        }
        
        let frontmostBundleId = frontmostApp.bundleIdentifier ?? ""
        Log.info("Looking for windows from frontmost app: \(frontmostApp.localizedName ?? "Unknown") (\(frontmostBundleId))")
        
        // Find the window that belongs to the frontmost application
        // Filter out tiny UI elements and prefer the largest window
        let appWindows = availableContent.windows.filter { window in
            window.owningApplication?.bundleIdentifier == frontmostBundleId
        }
        
        Log.info("Found \(appWindows.count) windows from frontmost app")
        
        // Log all windows for debugging
        for (index, window) in appWindows.enumerated() {
            let frame = window.frame
            Log.info("Window \(index): '\(window.title ?? "Unknown")' - \(Int(frame.width))x\(Int(frame.height)) at (\(Int(frame.origin.x)), \(Int(frame.origin.y)))")
        }
        
        // Filter out tiny windows (less than 100x100 pixels) and find the largest
        let significantWindows = appWindows.filter { window in
            let frame = window.frame
            return frame.width >= 100 && frame.height >= 100
        }
        
        let frontmostWindow = significantWindows.max { window1, window2 in
            let area1 = window1.frame.width * window1.frame.height
            let area2 = window2.frame.width * window2.frame.height
            return area1 < area2
        }
        
        guard let targetWindow = frontmostWindow else {
            Log.warn("No window found for frontmost app, using first available window")
            guard let fallbackWindow = availableContent.windows.first else {
                throw NSError(domain: "FrontmostCapture", code: 3, userInfo: [NSLocalizedDescriptionKey: "No windows available for capture"])
            }
            return try await captureSpecificWindow(fallbackWindow)
        }
        
        return try await captureSpecificWindow(targetWindow)
    }
    
    /// Captures a specific window
    /// - Parameter window: The window to capture
    /// - Returns: NSImage of the captured window
    private static func captureSpecificWindow(_ window: SCWindow) async throws -> NSImage? {
        Log.info("Capturing window: \(window.title ?? "Unknown") - \(window.owningApplication?.applicationName ?? "Unknown App")")
        Log.kv(["window_title": window.title ?? "Unknown", "window_app": window.owningApplication?.applicationName ?? "Unknown"])
        
        // Use SCScreenshotManager for simpler single-shot capture
        let filter = SCContentFilter(desktopIndependentWindow: window)
        let configuration = SCStreamConfiguration()
        
        // Set reasonable dimensions based on actual window size
        let windowFrame = window.frame
        configuration.width = max(100, Int(windowFrame.width))
        configuration.height = max(100, Int(windowFrame.height))
        configuration.scalesToFit = true
        configuration.showsCursor = false
        
        Log.kv(["capture_width": configuration.width, "capture_height": configuration.height, "window_frame": "\(windowFrame)"])
        
        do {
            Log.info("Taking screenshot...")
            let cgImage = try await SCScreenshotManager.captureImage(contentFilter: filter, configuration: configuration)
            let nsImage = NSImage(cgImage: cgImage, size: NSSize(width: cgImage.width, height: cgImage.height))
            Log.info("Screenshot captured successfully")
            return nsImage
        } catch {
            Log.error("Screenshot capture failed: \(error.localizedDescription)")
            throw error
        }
    }
    
    /// Gets the title of the frontmost window
    /// - Returns: Window title string
    private static func getFrontmostWindowTitle() -> String {
        // Use Accessibility API to get window title
        let systemWideElement = AXUIElementCreateSystemWide()
        var frontmostApp: CFTypeRef?
        let result = AXUIElementCopyAttributeValue(systemWideElement, kAXFocusedApplicationAttribute as CFString, &frontmostApp)
        
        if result == .success, let app = frontmostApp {
            var frontmostWindow: CFTypeRef?
            let windowResult = AXUIElementCopyAttributeValue(app as! AXUIElement, kAXFocusedWindowAttribute as CFString, &frontmostWindow)
            
            if windowResult == .success, let window = frontmostWindow {
                var title: CFTypeRef?
                let titleResult = AXUIElementCopyAttributeValue(window as! AXUIElement, kAXTitleAttribute as CFString, &title)
                
                if titleResult == .success, let titleString = title as? String {
                    return titleString
                }
            }
        }
        
        return "Unknown Window"
    }
    
    /// Saves screenshot to project folder for debugging
    /// - Parameter image: The captured image
    private static func saveScreenshot(_ image: NSImage) {
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        let projectPath = documentsPath.appendingPathComponent("Screencal3")
        
        // Create project directory if it doesn't exist
        try? FileManager.default.createDirectory(at: projectPath, withIntermediateDirectories: true)
        
        // Save with timestamp
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd_HH-mm-ss"
        let timestamp = formatter.string(from: Date())
        let filename = "screenshot_\(timestamp).png"
        let fileURL = projectPath.appendingPathComponent(filename)
        
        if let tiffData = image.tiffRepresentation,
           let bitmapRep = NSBitmapImageRep(data: tiffData),
           let pngData = bitmapRep.representation(using: .png, properties: [:]) {
            try? pngData.write(to: fileURL)
            Log.info("Screenshot saved: \(fileURL.path)")
            Log.kv(["stage": "capture", "screenshot_path": fileURL.path])
        }
    }
}

