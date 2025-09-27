import Foundation
import AppKit

/// Protocol for image LLM clients that extract events from screenshots
public protocol ImageLLMClient {
    /// Extracts event information from a screenshot
    /// - Parameters:
    ///   - image: The screenshot image
    ///   - context: Context about the captured window
    /// - Returns: VisionEvent if an event is found, nil otherwise
    func extractEvent(from image: NSImage, context: CaptureContext) async throws -> VisionEvent?
}

/// Stub implementation for offline testing
public struct StubImageLLMClient: ImageLLMClient {
    public init() {}
    
    public func extractEvent(from image: NSImage, context: CaptureContext) async throws -> VisionEvent? {
        Log.section("Stub Model Extraction")
        
        Log.info("Processing image with stub model")
        Log.kv(["stage": "model", "app": context.appName, "title": context.windowTitle])
        
        // Simulate processing delay
        try await Task.sleep(nanoseconds: 500_000_000) // 0.5 seconds
        
        // Return nil for neutral titles (no event detected)
        let title = context.windowTitle.lowercased()
        let appName = context.appName.lowercased()
        
        // Only process WhatsApp apps
        if !appName.contains("whatsapp") && !title.contains("whatsapp") {
            Log.info("Non-WhatsApp app detected, skipping")
            Log.kv(["stage": "model", "result": "no_event", "reason": "non_whatsapp"])
            return nil
        }
        
        if title.contains("whatsapp") && !title.contains("meeting") && !title.contains("call") && !title.contains("appointment") {
            Log.info("No event detected in neutral WhatsApp window")
            Log.kv(["stage": "model", "result": "no_event", "reason": "neutral_title"])
            return nil
        }
        
        // Return canned event for WhatsApp-like titles
        if title.contains("meeting") || title.contains("call") || title.contains("appointment") {
            let cannedEvent = VisionEvent(
                summary: "Team Meeting",
                startIso: "2024-01-15T14:00:00Z",
                endIso: "2024-01-15T15:00:00Z",
                location: "Conference Room A",
                confidence: 0.85
            )
            
            Log.info("Stub model detected event: \(cannedEvent.summary)")
            Log.kv(["stage": "model", "result": "event_detected", "summary": cannedEvent.summary, "confidence": cannedEvent.confidence])
            
            return cannedEvent
        }
        
        Log.info("No event detected")
        Log.kv(["stage": "model", "result": "no_event", "reason": "no_keywords"])
        return nil
    }
}

/// OpenAI implementation for real vision LLM calls
public struct OpenAIImageLLMClient: ImageLLMClient {
    private let apiKey: String
    private let model = "gpt-4o-mini"
    
    public init(apiKey: String) {
        self.apiKey = apiKey
    }
    
    public func extractEvent(from image: NSImage, context: CaptureContext) async throws -> VisionEvent? {
        Log.section("OpenAI Model Extraction")
        
        Log.info("Processing image with OpenAI vision model")
        Log.kv(["stage": "model", "app": context.appName, "title": context.windowTitle, "model": model])
        
        // Convert NSImage to base64
        guard let imageData = image.tiffRepresentation,
              let bitmapRep = NSBitmapImageRep(data: imageData),
              let pngData = bitmapRep.representation(using: .png, properties: [:]) else {
            Log.error("Failed to convert image to PNG")
            Log.kv(["stage": "model", "error": "image_conversion_failed"])
            throw NSError(domain: "OpenAIImageLLMClient", code: 2, userInfo: [NSLocalizedDescriptionKey: "Failed to convert image to PNG"])
        }
        
        let base64Image = pngData.base64EncodedString()
        Log.info("Image converted to base64 (\(base64Image.count) chars)")
        
        // Prepare API request
        let requestBody: [String: Any] = [
            "model": model,
            "messages": [
                [
                    "role": "system",
                    "content": """
                    You are an assistant that extracts appointment details from WhatsApp chat screenshots.

                    Task
                    Look only at the visible live conversation in the screenshot. Use all cues such as:

                    Conversation bubbles (timestamps, text like "you", "me").

                    Event pills / inline markers.

                    Chat context suggesting people are agreeing on a meeting.

                    From this, infer if a meeting is being arranged. If so, return a compact JSON object:

                    {
                      "summary": "string, short meeting title",
                      "participants": ["names if visible, else 'you', 'me' etc."],
                      "start_iso": "YYYY-MM-DDTHH:MM:SS±HH:MM",
                      "end_iso": "YYYY-MM-DDTHH:MM:SS±HH:MM (optional, default start+1h if missing)",
                      "location": "string or null",
                      "confidence": "0.0–1.0"
                    }

                    Rules

                    If no clear appointment: return {}.

                    Prefer explicit dates/times over vague mentions.

                    If duration is unclear, set end_iso = start_iso + 1h.

                    Keep JSON strictly valid, no extra text.
                    """
                ],
                [
                    "role": "user",
                    "content": [
                        [
                            "type": "text",
                            "text": "Extract appointment details from this WhatsApp screenshot."
                        ],
                        [
                            "type": "image_url",
                            "image_url": [
                                "url": "data:image/png;base64,\(base64Image)"
                            ]
                        ]
                    ]
                ]
            ],
            "max_tokens": 500,
            "temperature": 0.1
        ]
        
        // Make API request
        guard let url = URL(string: "https://api.openai.com/v1/chat/completions") else {
            Log.error("Invalid API URL")
            Log.kv(["stage": "model", "error": "invalid_url"])
            throw NSError(domain: "OpenAIImageLLMClient", code: 3, userInfo: [NSLocalizedDescriptionKey: "Invalid API URL"])
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
        } catch {
            Log.error("Failed to serialize request body")
            Log.kv(["stage": "model", "error": "serialization_failed"])
            throw NSError(domain: "OpenAIImageLLMClient", code: 4, userInfo: [NSLocalizedDescriptionKey: "Failed to serialize request body"])
        }
        
        Log.info("Making API request to OpenAI")
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            Log.error("Invalid HTTP response")
            Log.kv(["stage": "model", "error": "invalid_response"])
            throw NSError(domain: "OpenAIImageLLMClient", code: 5, userInfo: [NSLocalizedDescriptionKey: "Invalid HTTP response"])
        }
        
        Log.kv(["stage": "model", "status_code": httpResponse.statusCode])
        
        guard httpResponse.statusCode == 200 else {
            let errorMessage = String(data: data, encoding: .utf8) ?? "Unknown error"
            Log.error("API request failed: \(errorMessage)")
            Log.kv(["stage": "model", "error": "api_failed", "status": httpResponse.statusCode])
            throw NSError(domain: "OpenAIImageLLMClient", code: 6, userInfo: [NSLocalizedDescriptionKey: "API request failed: \(errorMessage)"])
        }
        
        // Parse response
        guard let jsonResponse = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let choices = jsonResponse["choices"] as? [[String: Any]],
              let firstChoice = choices.first,
              let message = firstChoice["message"] as? [String: Any],
              let content = message["content"] as? String else {
            Log.error("Failed to parse API response")
            Log.kv(["stage": "model", "error": "parse_failed"])
            throw NSError(domain: "OpenAIImageLLMClient", code: 7, userInfo: [NSLocalizedDescriptionKey: "Failed to parse API response"])
        }
        
        Log.info("Received response from OpenAI")
        Log.kv(["stage": "model", "response_length": content.count])
        
        Log.info("Raw response content: \(content)")
        
        // Strip markdown formatting if present
        let cleanedContent: String
        if content.hasPrefix("```json") && content.hasSuffix("```") {
            // Remove markdown code block formatting
            let startIndex = content.index(content.startIndex, offsetBy: 7) // Skip "```json"
            let endIndex = content.index(content.endIndex, offsetBy: -3)    // Skip "```"
            cleanedContent = String(content[startIndex..<endIndex]).trimmingCharacters(in: .whitespacesAndNewlines)
            Log.info("Stripped markdown formatting from response")
        } else {
            cleanedContent = content
        }
        
        // Parse the JSON content
        guard let responseData = cleanedContent.data(using: .utf8),
              let eventData = try JSONSerialization.jsonObject(with: responseData) as? [String: Any] else {
            Log.error("Failed to parse response JSON")
            Log.kv(["stage": "model", "error": "json_parse_failed", "cleaned_content": cleanedContent])
            throw NSError(domain: "OpenAIImageLLMClient", code: 8, userInfo: [NSLocalizedDescriptionKey: "Failed to parse response JSON"])
        }
        
        // Check if empty response (no appointment found)
        if eventData.isEmpty {
            Log.info("No appointment detected by OpenAI")
            Log.kv(["stage": "model", "result": "no_event"])
            return nil
        }
        
        // Extract event details
        guard let summary = eventData["summary"] as? String,
              let startIso = eventData["start_iso"] as? String,
              let confidence = eventData["confidence"] as? Double else {
            Log.error("Missing required fields in response")
            Log.kv(["stage": "model", "error": "missing_fields"])
            throw NSError(domain: "OpenAIImageLLMClient", code: 9, userInfo: [NSLocalizedDescriptionKey: "Missing required fields in response"])
        }
        
        let endIso = eventData["end_iso"] as? String
        let location = eventData["location"] as? String
        
        let visionEvent = VisionEvent(
            summary: summary,
            startIso: startIso,
            endIso: endIso,
            location: location,
            confidence: confidence
        )
        
        Log.info("Successfully extracted event: \(summary)")
        Log.kv(["stage": "model", "result": "event_detected", "summary": summary, "confidence": confidence])
        
        return visionEvent
    }
}

/// Factory for creating ImageLLMClient instances
/// needs to be changed to support other LLM clients in future phases and apikey should be stored in .env file
public struct ImageLLMClientFactory {
    /// Creates the appropriate ImageLLMClient based on configuration
    /// - Returns: ImageLLMClient instance
    public static func create() -> ImageLLMClient {
        // Retrieve the API key from environment variables
        guard let apiKey = ProcessInfo.processInfo.environment["apiKey"] else {
            Log.error("API key not found in environment variables")
            Log.kv(["stage": "factory", "error": "missing_api_key"])
            fatalError("API key not found in environment variables")
        }
        
        Log.info("Using OpenAI client with provided API key")
        Log.kv(["stage": "factory", "client": "openai", "model": "gpt-4o-mini"])
        return OpenAIImageLLMClient(apiKey: apiKey)
    }
}
