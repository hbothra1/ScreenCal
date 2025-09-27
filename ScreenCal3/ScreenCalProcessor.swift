import Foundation
import AppKit

/// Main processor that handles the complete screenshot-to-event pipeline
public struct ScreenCalProcessor {
    
    /// Processes a screenshot through the complete pipeline
    /// - Parameters:
    ///   - image: The captured screenshot
    ///   - context: Context about the captured window
    /// - Returns: Processed result with event data if found
    public static func process(image: NSImage?, context: CaptureContext) async -> ProcessingResult {
        Log.section("ScreenCal Processing")
        
        guard let image = image else {
            Log.error("No image available for processing")
            Log.kv(["stage": "processing", "error": "no_image"])
            return ProcessingResult.noImage
        }
        
        Log.info("Starting processing pipeline")
        Log.kv(["stage": "processing", "image_width": image.size.width, "image_height": image.size.height])
        
        // Step 1: Detect app type
        let appKind = AppRouter.detect(context)
        
        // Step 2: Only process WhatsApp
        guard appKind == .whatsapp else {
            Log.info("Non-WhatsApp app detected - skipping processing")
            Log.kv(["stage": "processing", "result": "skipped", "reason": "non_whatsapp", "app_kind": "\(appKind)"])
            return ProcessingResult.nonWhatsApp(appKind)
        }
        
        // Step 3: Extract event using ImageLLMClient
        let client = ImageLLMClientFactory.create()
        
        do {
            let visionEvent = try await client.extractEvent(from: image, context: context)
            
            guard let visionEvent = visionEvent else {
                Log.info("No event detected in image")
                Log.kv(["stage": "processing", "result": "no_event"])
                return ProcessingResult.noEvent
            }
            
            Log.info("Vision event extracted successfully")
            Log.kv(["stage": "processing", "result": "event_found", "summary": visionEvent.summary, "confidence": visionEvent.confidence])
            
            // Step 4: Normalize the event
            guard let normalizedEvent = EventNormalizer.normalize(visionEvent) else {
                Log.error("Event normalization failed")
                Log.kv(["stage": "processing", "error": "normalization_failed"])
                return ProcessingResult.normalizationFailed
            }
            
            Log.info("Event normalized successfully")
            Log.kv(["stage": "processing", "normalization": "success", "start_date": normalizedEvent.startDate, "end_date": normalizedEvent.endDate])
            
            // Step 5: Ready for ICS generation (future phase)
            Log.info("Processing complete - event ready for ICS generation")
            Log.kv(["stage": "processing", "final_result": "success", "event_summary": normalizedEvent.summary])
            
            return ProcessingResult.success(normalizedEvent)
            
        } catch {
            Log.error("Processing failed: \(error.localizedDescription)")
            Log.kv(["stage": "processing", "error": "extraction_failed", "error_message": error.localizedDescription])
            return ProcessingResult.extractionFailed(error)
        }
    }
}

/// Result of the processing pipeline
public enum ProcessingResult {
    case success(NormalizedEvent)
    case noEvent
    case noImage
    case nonWhatsApp(AppKind)
    case normalizationFailed
    case extractionFailed(Error)
}
