# How old am I? - AI Age Estimation iOS App

An AI-powered age estimation application built with Flutter and TensorFlow Lite, designed specifically for iOS devices.

## Project Overview

This app uses machine learning to estimate a person's age from facial photographs. The application processes images locally on the device using TensorFlow Lite, ensuring privacy and fast performance without requiring internet connectivity for inference.

## Key Features

- **AI-powered Age Estimation**: TensorFlow Lite model for accurate age prediction
- **Multi-language Support**: 5 languages (Korean, English, Japanese, Vietnamese, Traditional Chinese)
- **Privacy-focused**: All image processing happens locally on device
- **Memory Optimized**: Static model management for efficient resource usage
- **AdMob Integration**: Revenue generation with policy-compliant ad frequency
- **Security Hardened**: File access restrictions and image validation

## Technical Stack

- **Framework**: Flutter 3.8.1+
- **ML Engine**: TensorFlow Lite (tflite_flutter 0.11.0)
- **Platform**: iOS 14.5+ (with App Tracking Transparency)
- **Monetization**: Google Mobile Ads 6.0.0
- **Image Processing**: Memory-optimized preprocessing with resolution scaling and validation
- **Internationalization**: flutter_intl with ARB files

## Architecture Highlights

### Static Model Management
- TensorFlow Lite model loaded once and retained in memory
- Prevents memory leaks from repeated model loading/unloading
- Optimized for iOS memory constraints (stable at 430-450MB)

### Memory Optimization
- **Resolution optimization**: Reduced tensor size from 224×224 to 112×112 (75% memory reduction)
- **Input image optimization**: Limited to 320×320 pixels for efficient processing
- **Automatic cache clearing**: Image cache cleanup after each processing cycle
- **Lifecycle-aware resource management**: Proper disposal during app state changes
- **GC-friendly object disposal patterns**: Immediate null assignment and cleanup
- **Static model management**: Single model instance prevents memory accumulation

### Security Features
- File system access restrictions via Info.plist
- Image header validation (PNG/JPEG)
- File size limits (2.5MB maximum)
- Debug-only sensitive information logging

## Project Structure

```
lib/
├── main.dart                 # App entry point and configuration
├── screens/
│   ├── intro_screen.dart     # Landing page
│   └── face_recognition_screen.dart  # Main functionality
├── services/
│   ├── tflite_service.dart   # ML model management
│   └── image_service.dart    # Screenshot and gallery operations
├── widgets/
│   └── age_dialog.dart       # Age result modal with quotes
├── admob.dart               # AdMob integration and management
└── util/lang/               # Internationalization files

assets/
├── model_unquant.tflite     # TensorFlow Lite model
├── labels.txt               # Age group classifications
└── images/                  # App icons and graphics
```

## Development Setup

### Prerequisites
- macOS with Xcode 14.0+
- Flutter SDK 3.8.1+
- iOS Simulator or physical iOS device
- CocoaPods installed

### Installation

1. Clone the repository
```bash
git clone [repository-url]
cd facial_age_test_ai
```

2. Install dependencies
```bash
flutter pub get
cd ios && pod install && cd ..
```

3. Configure AdMob (Optional)
   - Update iOS app ID in `ios/Runner/Info.plist`
   - Replace test ad unit IDs in `lib/admob.dart`

4. Run the application
```bash
flutter run -d ios
```

## iOS Build and Deployment

### Development Build
```bash
flutter build ios --debug
```

### Release Build
```bash
flutter build ipa --release
```

### App Store Deployment
1. Open `ios/Runner.xcworkspace` in Xcode
2. Configure signing certificates and provisioning profiles
3. Update version numbers in `pubspec.yaml`
4. Archive and upload through Xcode or Transporter

### Important iOS Configuration

The app includes several iOS-specific configurations in `Info.plist`:

- **UIFileSharingEnabled**: `false` - Prevents external file access
- **ITSAppUsesNonExemptEncryption**: `false` - Simplifies App Store review
- **NSUserTrackingUsageDescription**: Required for AdMob tracking
- **NSPhotoLibraryUsageDescription**: Required for gallery save feature

## Memory Management Strategy

### Static Model Approach
- Model loaded once per app session
- Retained across screen transitions
- Disposed only on app termination
- Prevents TensorFlow Lite memory accumulation issues

### Resource Lifecycle
- **Image Processing**: Immediate cleanup after inference
- **Screen Navigation**: Instance-level resource disposal
- **App Background**: Observer cleanup, model retained
- **App Termination**: Complete model and resource disposal

## Internationalization

### Supported Languages
- Korean (ko)
- English (en)
- Japanese (ja)
- Vietnamese (vi)
- Traditional Chinese (zh-Hant)

### Adding New Languages
1. Create new ARB file in `lib/util/lang/l10n/`
2. Add locale to `supportedLocales` in `main.dart`
3. Update `CFBundleLocalizations` in `Info.plist`
4. Run `flutter packages pub run intl_utils:generate`

## Performance Characteristics

### Memory Usage
- Initial load: ~370MB
- With model: ~430-450MB
- Processing peak: ~480-490MB (temporary spikes)
- Stable operation: 430-450MB

### Processing Speed
- Model loading: ~1-2 seconds (first time only)
- Image inference: ~500ms-1s
- UI responsiveness: Maintained through async processing

## Ad Integration

### Policy Compliance
- Ad frequency: Every 3rd image analysis
- User control: No forced ad viewing
- Memory cleanup: Automatic after ad display
- Test/Production: Separate ad unit configurations

## Security Considerations

### File System Protection
- External file access disabled
- Document sharing restricted
- iTunes file sharing blocked

### Image Validation
- File extension verification
- Binary header validation
- Size limits enforced
- Malformed file rejection

## License

This project is privately developed and not intended for redistribution. All rights reserved.

## Development Notes

### Known Limitations
- iOS only (no Android support)
- Requires iOS 14.5+ for full functionality
- Model accuracy varies with image quality
- English and Korean are primary supported languages

### Future Considerations
- Model accuracy improvements
- Additional language support
- Performance optimizations
- Enhanced error recovery