import Foundation

/// Types of applications that can be detected
public enum AppKind {
    case whatsapp
    case imessage
    case messenger
    case email
    case unknown
}

/// Handles application detection and routing
public struct AppRouter {
    /// Detects the type of application from capture context
    /// - Parameter context: The capture context containing app information
    /// - Returns: The detected app kind
    public static func detect(_ context: CaptureContext) -> AppKind {
        Log.section("App Detection")
        
        let bundleId = context.bundleId.lowercased()
        let windowTitle = context.windowTitle.lowercased()
        let appName = context.appName.lowercased()
        
        Log.info("Analyzing app: \(context.appName)")
        Log.kv(["stage": "detection", "bundle_id": context.bundleId, "title": context.windowTitle, "app_name": context.appName])
        
        // WhatsApp detection (only actionable app)
        if isWhatsApp(bundleId: bundleId, windowTitle: windowTitle, appName: appName) {
            Log.info("Detected: WhatsApp")
            Log.kv(["stage": "detection", "result": "whatsapp"])
            return .whatsapp
        }
        
        // iMessage detection (stub)
        if isIMessage(bundleId: bundleId, windowTitle: windowTitle, appName: appName) {
            Log.info("Detected: iMessage (stub)")
            Log.kv(["stage": "detection", "result": "imessage_stub"])
            return .imessage
        }
        
        // Messenger detection (stub)
        if isMessenger(bundleId: bundleId, windowTitle: windowTitle, appName: appName) {
            Log.info("Detected: Messenger (stub)")
            Log.kv(["stage": "detection", "result": "messenger_stub"])
            return .messenger
        }
        
        // Email detection (stub)
        if isEmail(bundleId: bundleId, windowTitle: windowTitle, appName: appName) {
            Log.info("Detected: Email (stub)")
            Log.kv(["stage": "detection", "result": "email_stub"])
            return .email
        }
        
        // Unknown app
        Log.info("Detected: Unknown app")
        Log.kv(["stage": "detection", "result": "unknown"])
        return .unknown
    }
    
    /// Checks if the app is WhatsApp
    /// - Parameters:
    ///   - bundleId: The bundle identifier
    ///   - windowTitle: The window title
    ///   - appName: The app name
    /// - Returns: true if WhatsApp is detected
    private static func isWhatsApp(bundleId: String, windowTitle: String, appName: String) -> Bool {
        // Check bundle ID for WhatsApp desktop app
        if bundleId.contains("whatsapp") {
            return true
        }
        
        // Check window title for WhatsApp web
        if windowTitle.contains("whatsapp") {
            return true
        }
        
        // Check app name
        if appName.contains("whatsapp") {
            return true
        }
        
        return false
    }
    
    /// Checks if the app is iMessage (stub implementation)
    /// - Parameters:
    ///   - bundleId: The bundle identifier
    ///   - windowTitle: The window title
    ///   - appName: The app name
    /// - Returns: true if iMessage is detected
    private static func isIMessage(bundleId: String, windowTitle: String, appName: String) -> Bool {
        // TODO: Implement iMessage detection
        // Cursor-LLM: expand here
        false
    }
    
    /// Checks if the app is Messenger (stub implementation)
    /// - Parameters:
    ///   - bundleId: The bundle identifier
    ///   - windowTitle: The window title
    ///   - appName: The app name
    /// - Returns: true if Messenger is detected
    private static func isMessenger(bundleId: String, windowTitle: String, appName: String) -> Bool {
        // TODO: Implement Messenger detection
        // Cursor-LLM: expand here
        false
    }
    
    /// Checks if the app is Email (stub implementation)
    /// - Parameters:
    ///   - bundleId: The bundle identifier
    ///   - windowTitle: The window title
    ///   - appName: The app name
    /// - Returns: true if Email is detected
    private static func isEmail(bundleId: String, windowTitle: String, appName: String) -> Bool {
        // TODO: Implement Email detection
        // Cursor-LLM: expand here
        false
    }
}
