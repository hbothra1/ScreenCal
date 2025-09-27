import SwiftUI

/// Main application entry point for ScreenCal3
@main
public struct ScreenCalApp: App {
    @StateObject private var statusBarController = StatusBarController()
    
    public init() {}
    
    public var body: some Scene {
        // No visible window - this is a menu bar only app
        Settings {
            EmptyView()
        }
    }
}
