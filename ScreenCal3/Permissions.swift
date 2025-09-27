import Foundation
import ScreenCaptureKit
import ApplicationServices

/// Handles screen recording permissions for ScreenCal3
public struct Permissions {
    /// Ensures screen recording permission is granted
    /// - Returns: true if permission is granted, false otherwise
    public static func ensureScreenRecording() -> Bool {
        Log.section("Screen Recording Permissions")
        
        // Check if we already have permission
        if hasScreenRecordingPermission() {
            Log.info("Screen recording permission already granted")
            return true
        }
        
        Log.info("Requesting screen recording permission")
        
        // Request permission by attempting to create a screen capture
        // This will trigger the system permission dialog
        let semaphore = DispatchSemaphore(value: 0)
        var permissionGranted = false
        
        Task {
            do {
                // Try to get available content
                let availableContent = try await SCShareableContent.excludingDesktopWindows(false, onScreenWindowsOnly: true)
                permissionGranted = !availableContent.displays.isEmpty
                
                if permissionGranted {
                    Log.info("Screen recording permission granted")
                } else {
                    Log.warn("Screen recording permission denied - no displays available")
                }
            } catch {
                Log.error("Failed to request screen recording permission: \(error.localizedDescription)")
                permissionGranted = false
            }
            
            semaphore.signal()
        }
        
        // Wait for the permission request to complete (with timeout)
        let result = semaphore.wait(timeout: .now() + 10.0)
        
        if result == .timedOut {
            Log.error("Screen recording permission request timed out")
            return false
        }
        
        if !permissionGranted {
            Log.warn("permission_denied")
            Log.kv(["stage": "screen_recording", "result": "denied"])
        } else {
            Log.kv(["stage": "screen_recording", "result": "granted"])
        }
        
        return permissionGranted
    }
    
    /// Ensures accessibility permission is granted for window title detection
    /// - Returns: true if permission is granted, false otherwise
    public static func ensureAccessibility() -> Bool {
        Log.section("Accessibility Permissions")
        
        // Check if accessibility is enabled
        let accessibilityEnabled = AXIsProcessTrusted()
        
        if accessibilityEnabled {
            Log.info("Accessibility permission already granted")
            Log.kv(["stage": "accessibility", "result": "granted"])
            return true
        }
        
        Log.warn("Accessibility permission not granted")
        Log.info("Requesting accessibility permission...")
        
        // Request accessibility permission
        let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue(): true] as CFDictionary
        let accessibilityGranted = AXIsProcessTrustedWithOptions(options)
        
        if accessibilityGranted {
            Log.info("Accessibility permission granted")
            Log.kv(["stage": "accessibility", "result": "granted"])
        } else {
            Log.warn("Accessibility permission denied - window titles may not be available")
            Log.kv(["stage": "accessibility", "result": "denied"])
        }
        
        return accessibilityGranted
    }
    
    /// Ensures all required permissions are granted
    /// - Returns: true if all permissions are granted, false otherwise
    public static func ensureAllPermissions() -> Bool {
        Log.section("All Permissions Check")
        
        let screenRecording = ensureScreenRecording()
        let accessibility = ensureAccessibility()
        
        let allGranted = screenRecording && accessibility
        
        Log.info("Permission summary:")
        Log.kv([
            "screen_recording": screenRecording,
            "accessibility": accessibility,
            "all_granted": allGranted
        ])
        
        return allGranted
    }
    
    /// Checks if screen recording permission is already granted
    /// - Returns: true if permission is granted, false otherwise
    private static func hasScreenRecordingPermission() -> Bool {
        // Check if we can access screen capture content
        let semaphore = DispatchSemaphore(value: 0)
        var hasPermission = false
        
        Task {
            do {
                let availableContent = try await SCShareableContent.excludingDesktopWindows(false, onScreenWindowsOnly: true)
                hasPermission = !availableContent.displays.isEmpty
            } catch {
                hasPermission = false
            }
            semaphore.signal()
        }
        
        let result = semaphore.wait(timeout: .now() + 2.0)
        return result == .success && hasPermission
    }
}
