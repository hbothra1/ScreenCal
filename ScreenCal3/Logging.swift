import Foundation

/// Lightweight logging utility for ScreenCal3
/// Provides structured logging with section headers and key-value pairs
/// All output goes to standard output for terminal visibility
public struct Log {
    /// Print a section header with title
    /// - Parameter title: The section title
    public static func section(_ title: String) {
        print("")
        print("===== \(title.uppercased()) =====")
    }
    
    /// Print an info message
    /// - Parameter message: The info message
    public static func info(_ message: String) {
        print("[INFO] \(message)")
    }
    
    /// Print a warning message
    /// - Parameter message: The warning message
    public static func warn(_ message: String) {
        print("[WARN] \(message)")
    }
    
    /// Print an error message
    /// - Parameter message: The error message
    public static func error(_ message: String) {
        print("[ERROR] \(message)")
    }
    
    /// Print key-value pairs in a compact format
    /// - Parameter pairs: Dictionary of key-value pairs to log
    public static func kv(_ pairs: [String: Any]) {
        let formatted = pairs.map { "\($0.key)=\($0.value)" }.joined(separator: " | ")
        print("[KV] \(formatted)")
    }
    
    /// Print key-value pairs with a custom prefix
    /// - Parameters:
    ///   - prefix: Custom prefix for the log line
    ///   - pairs: Dictionary of key-value pairs to log
    public static func kv(_ prefix: String, _ pairs: [String: Any]) {
        let formatted = pairs.map { "\($0.key)=\($0.value)" }.joined(separator: " | ")
        print("[\(prefix.uppercased())] \(formatted)")
    }
}
