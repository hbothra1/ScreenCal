# ScreenCal3

A macOS menu bar application that automatically extracts calendar events from WhatsApp screenshots using AI vision models.

## 🎯 Overview

ScreenCal3 captures screenshots of WhatsApp conversations and uses OpenAI's GPT-4o-mini vision model to extract appointment details, then converts them into calendar events (.ics files).

## ✨ Features

- **Smart WhatsApp Detection**: Automatically detects WhatsApp Desktop and WhatsApp Web
- **AI-Powered Extraction**: Uses OpenAI GPT-4o-mini to analyze screenshots and extract event details
- **Event Normalization**: Converts raw AI responses into well-formed calendar events
- **Menu Bar Integration**: Clean, unobtrusive menu bar interface
- **Comprehensive Logging**: Detailed debug output following structured logging practices
- **Unit Testing**: Complete test coverage for core functionality

## 🏗️ Architecture

```
App (menu bar)
└─ StatusBarController (UI layer)
└─ ScreenCalProcessor (business logic)
    ├─ Permissions.ensureScreenRecording()
    ├─ FrontmostCapture.capture() → (NSImage, Context)
    ├─ AppRouter.detect(Context) → AppKind
    ├─ ImageLLMClient.extractEvent(image, context) → VisionEvent?
    ├─ EventNormalizer.normalize(VisionEvent) → NormalizedEvent
    └─ ICSGenerator.save(NormalizedEvent) → URL (future)
```

## 🚀 Quick Start

### Prerequisites

- macOS 14.0+
- Swift 5.9+
- OpenAI API key

### Installation

1. **Clone the repository:**
   ```bash
   git clone https://github.com/hbothra1/ScreenCal.git
   cd ScreenCal
   ```

2. **Build the project:**
   ```bash
   make build
   ```

3. **Run the application:**
   ```bash
   make run
   ```

4. **Grant permissions:**
   - Screen Recording permission (required for screenshots)
   - Accessibility permission (for window detection)

### Configuration

The app uses OpenAI GPT-4o-mini by default. To use your own API key:

1. Update `ImageLLMClientFactory.create()` in `ScreenCal3/ImageLLMClient.swift`
2. Replace the hardcoded API key with your own

## 📱 Usage

1. **Launch the app** - Look for the camera icon in your menu bar
2. **Open WhatsApp** - Desktop app or WhatsApp Web
3. **Capture** - Click the camera icon → "Capture"
4. **View logs** - Check terminal output for detailed processing information

## 🧪 Testing

### Unit Tests
```bash
swift test
```

### Manual Testing
```bash
./test_manual.sh
```

## 📊 Current Status

### ✅ Phase 2 Complete
- WhatsApp detection and routing
- OpenAI GPT-4o-mini integration
- Event extraction and normalization
- Comprehensive logging
- Unit test coverage
- Manual testing setup

### 🔄 Future Phases
- ICS file generation
- Notification system
- Hotkey support
- Additional app support (iMessage, Messenger, Email)

## 🛠️ Development

### Project Structure
```
ScreenCal3/
├── ScreenCal3/           # Main application code
│   ├── AppRouter.swift  # WhatsApp detection
│   ├── EventModels.swift # Data structures
│   ├── ImageLLMClient.swift # AI integration
│   ├── ScreenCalProcessor.swift # Business logic
│   └── StatusBarController.swift # UI layer
├── Tests/               # Unit tests
└── Makefile            # Build automation
```

### Key Components

- **AppRouter**: Detects WhatsApp apps (Desktop, Web)
- **ImageLLMClient**: Protocol for AI model integration
- **OpenAIImageLLMClient**: GPT-4o-mini implementation
- **EventNormalizer**: Converts AI responses to calendar events
- **ScreenCalProcessor**: Main business logic pipeline

### Logging

All components follow structured logging with:
- Section headers (`===== TITLE =====`)
- Info/warn/error levels
- Key-value pairs for context
- Terminal-first output

## 🔧 Configuration

### Environment Variables
- `APIKEY`: OpenAI API key (optional, defaults to hardcoded key)

### Build Targets
- `make build` - Build the application
- `make test` - Run unit tests
- `make run` - Build and run
- `make clean` - Clean build artifacts

## 📝 API Integration

### OpenAI Vision Model
- **Model**: GPT-4o-mini
- **Input**: Screenshot as base64 PNG
- **Output**: JSON with event details
- **Format**: Handles markdown-wrapped JSON responses

### Expected Response Format
```json
{
  "summary": "Team Meeting",
  "participants": ["you", "me"],
  "start_iso": "2024-01-15T14:00:00Z",
  "end_iso": "2024-01-15T15:00:00Z",
  "location": "Conference Room A",
  "confidence": 0.85
}
```

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Submit a pull request

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🙏 Acknowledgments

- OpenAI for GPT-4o-mini vision capabilities
- Apple for ScreenCaptureKit framework
- Swift Package Manager for dependency management

## 📞 Support

For issues and questions:
- Create an issue on GitHub
- Check the logs for debugging information
- Review the test cases for usage examples

---

**ScreenCal3** - Transform WhatsApp conversations into calendar events with AI precision.
