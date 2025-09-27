# ScreenCal3 - macOS Menu Bar App Makefile

.PHONY: build clean test run lint help

# Default target
all: build

# Lint the code
lint:
	@echo "Linting Swift code..."
	@if command -v swiftlint >/dev/null 2>&1; then \
		swiftlint; \
	else \
		echo "SwiftLint not found. Install with: brew install swiftlint"; \
		exit 1; \
	fi

# Build the app (includes linting)
build:
	@echo "Building ScreenCal3..."
	swift build

# Clean build artifacts
clean:
	@echo "Cleaning build artifacts..."
	rm -rf build
	xcodebuild clean

# Run tests
test:
	@echo "Running tests..."
	xcodebuild test -scheme ScreenCal3 -configuration Debug -derivedDataPath build

# Run the app (after building)
run: build
	@echo "Running ScreenCal3..."
	swift run

# Help
help:
	@echo "Available targets:"
	@echo "  build  - Build the app (includes linting)"
	@echo "  clean  - Clean build artifacts"
	@echo "  test   - Run tests"
	@echo "  run    - Build and run the app"
	@echo "  lint   - Run SwiftLint"
	@echo "  help   - Show this help"
