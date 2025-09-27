import Foundation

/// Raw event data extracted from image by vision LLM
public struct VisionEvent {
    public let summary: String
    public let startIso: String
    public let endIso: String?
    public let location: String?
    public let confidence: Double
    
    public init(summary: String, startIso: String, endIso: String? = nil, location: String? = nil, confidence: Double) {
        self.summary = summary
        self.startIso = startIso
        self.endIso = endIso
        self.location = location
        self.confidence = confidence
    }
}

/// Well-formed event after normalization
public struct NormalizedEvent {
    public let summary: String
    public let startDate: Date
    public let endDate: Date
    public let location: String?
    public let confidence: Double
    
    public init(summary: String, startDate: Date, endDate: Date, location: String? = nil, confidence: Double) {
        self.summary = summary
        self.startDate = startDate
        self.endDate = endDate
        self.location = location
        self.confidence = confidence
    }
}

/// Normalizes raw vision events into well-formed events
public struct EventNormalizer {
    /// Converts a VisionEvent to a NormalizedEvent
    /// - Parameter visionEvent: The raw event from vision LLM
    /// - Returns: Normalized event with validated dates and filled end time
    public static func normalize(_ visionEvent: VisionEvent) -> NormalizedEvent? {
        Log.section("Event Normalization")
        
        Log.info("Normalizing vision event: \(visionEvent.summary)")
        Log.kv(["stage": "normalization", "summary": visionEvent.summary, "start_iso": visionEvent.startIso, "confidence": visionEvent.confidence])
        
        // Parse start date
        guard let startDate = parseISODate(visionEvent.startIso) else {
            Log.error("Failed to parse start date: \(visionEvent.startIso)")
            Log.kv(["stage": "normalization", "error": "invalid_start_date", "start_iso": visionEvent.startIso])
            return nil
        }
        
        // Parse end date or default to start + 1 hour
        let endDate: Date
        if let endIso = visionEvent.endIso, let parsedEndDate = parseISODate(endIso) {
            endDate = parsedEndDate
            Log.info("Using provided end date: \(endIso)")
        } else {
            endDate = startDate.addingTimeInterval(3600) // +1 hour
            Log.info("No end date provided, defaulting to start + 1 hour")
        }
        
        // Validate date order
        guard endDate > startDate else {
            Log.error("End date must be after start date")
            Log.kv(["stage": "normalization", "error": "invalid_date_order", "start": startDate, "end": endDate])
            return nil
        }
        
        let normalizedEvent = NormalizedEvent(
            summary: visionEvent.summary,
            startDate: startDate,
            endDate: endDate,
            location: visionEvent.location,
            confidence: visionEvent.confidence
        )
        
        Log.info("Successfully normalized event")
        Log.kv(["stage": "normalization", "result": "success", "duration_minutes": Int(endDate.timeIntervalSince(startDate) / 60)])
        
        return normalizedEvent
    }
    
    /// Parses ISO date string to Date
    /// - Parameter isoString: ISO 8601 date string
    /// - Returns: Parsed Date or nil if invalid
    private static func parseISODate(_ isoString: String) -> Date? {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        
        if let date = formatter.date(from: isoString) {
            return date
        }
        
        // Try without fractional seconds
        formatter.formatOptions = [.withInternetDateTime]
        return formatter.date(from: isoString)
    }
}
