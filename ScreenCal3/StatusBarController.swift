import AppKit
import Foundation

/// Controller for the menu bar interface
public class StatusBarController: ObservableObject {
    private var statusBarItem: NSStatusItem?
    private let statusBar = NSStatusBar.system
    
    public init() {
        setupStatusBar()
    }
    
    /// Sets up the status bar item and menu
    private func setupStatusBar() {
        Log.section("Status Bar Setup")
        
        // Create status bar item
        statusBarItem = statusBar.statusItem(withLength: NSStatusItem.squareLength)
        
        guard let statusBarItem = statusBarItem else {
            Log.error("Failed to create status bar item")
            return
        }
        
        // Set icon (using system icon for now)
        if let button = statusBarItem.button {
            button.image = NSImage(systemSymbolName: "camera.fill", accessibilityDescription: "ScreenCal3")
            button.action = #selector(statusBarButtonClicked)
            button.target = self
        }
        
        // Create menu
        let menu = NSMenu()
        
        // Capture menu item
        let captureItem = NSMenuItem(title: "Capture", action: #selector(captureMenuItemClicked), keyEquivalent: "")
        captureItem.target = self
        menu.addItem(captureItem)
        
        // Separator
        menu.addItem(NSMenuItem.separator())
        
        // Quit menu item
        let quitItem = NSMenuItem(title: "Quit ScreenCal3", action: #selector(quitMenuItemClicked), keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)
        
        statusBarItem.menu = menu
        
        Log.info("Status bar setup complete")
        Log.kv(["stage": "status_bar", "result": "success"])
    }
    
    /// Handles status bar button click
    @objc
    private func statusBarButtonClicked() {
        Log.info("Status bar button clicked")
        // Toggle menu visibility
        statusBarItem?.menu?.popUp(positioning: nil, at: NSPoint(x: 0, y: 0), in: statusBarItem?.button)
    }
    
    /// Handles capture menu item click
    @objc
    private func captureMenuItemClicked() {
        Task {
            await performCapture()
        }
    }
    
    /// Performs the capture operation asynchronously
    private func performCapture() async {
        Log.section("Capture Action")
        Log.info("Capture menu item clicked")
        
        // Check all required permissions first
        guard Permissions.ensureAllPermissions() else {
            Log.error("Required permissions not granted")
            return
        }
        
        // Capture the frontmost window
        let result = FrontmostCapture.capture()
        
        if let error = result.error {
            Log.error("Capture failed: \(error.localizedDescription)")
            Log.kv(["stage": "capture_action", "result": "failed", "error": error.localizedDescription])
            return
        }
        
        guard let context = result.context else {
            Log.error("No context available from capture")
            Log.kv(["stage": "capture_action", "result": "failed", "error": "no_context"])
            return
        }
        
        Log.info("Capture completed successfully")
        Log.kv(["stage": "capture_action", "result": "success"])
        
        // Process through ScreenCalProcessor
        let processingResult = await ScreenCalProcessor.process(image: result.image, context: context)
        
        // Handle processing result
        switch processingResult {
        case .success(let event):
            Log.info("Processing successful - event extracted")
            Log.kv(["stage": "capture_action", "final_result": "success", "event_summary": event.summary])
            // TODO: In future phases, save ICS and show notification
            
        case .noEvent:
            Log.info("No event detected in screenshot")
            Log.kv(["stage": "capture_action", "final_result": "no_event"])
            
        case .noImage:
            Log.error("No image available for processing")
            Log.kv(["stage": "capture_action", "final_result": "failed", "error": "no_image"])
            
        case .nonWhatsApp(let appKind):
            Log.info("Non-WhatsApp app detected: \(appKind)")
            Log.kv(["stage": "capture_action", "final_result": "skipped", "reason": "non_whatsapp"])
            
        case .normalizationFailed:
            Log.error("Event normalization failed")
            Log.kv(["stage": "capture_action", "final_result": "failed", "error": "normalization_failed"])
            
        case .extractionFailed(let error):
            Log.error("Event extraction failed: \(error.localizedDescription)")
            Log.kv(["stage": "capture_action", "final_result": "failed", "error": "extraction_failed"])
        }
    }
    
    /// Handles quit menu item click
    @objc
    private func quitMenuItemClicked() {
        Log.section("Quit Action")
        Log.info("Quit menu item clicked")
        Log.kv(["stage": "quit", "result": "success"])
        
        NSApplication.shared.terminate(nil)
    }
    
    /// Removes the status bar item
    public func removeStatusBar() {
        Log.section("Status Bar Cleanup")
        Log.info("Removing status bar item")
        
        if let statusBarItem = statusBarItem {
            statusBar.removeStatusItem(statusBarItem)
            self.statusBarItem = nil
        }
        
        Log.kv(["stage": "cleanup", "result": "success"])
    }
}
