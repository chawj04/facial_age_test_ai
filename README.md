# How old am I? - AI Age Estimation iOS App

An AI-powered age estimation application built with Flutter and TensorFlow Lite, designed specifically for iOS devices.

## Project Overview

This app uses machine learning to estimate a person's age from facial photographs. The application processes images locally on the device using TensorFlow Lite, ensuring privacy and fast performance without requiring internet connectivity for inference.

## Key Features

- **AI-powered Age Estimation**: TensorFlow Lite model for accurate age prediction from facial images
- **Multi-language Support**: 5 languages (Korean, English, Japanese, Vietnamese, Traditional Chinese)
- **Privacy-focused**: All image processing happens locally on device - no data sent to external servers
- **Static Model Management**: Optimized memory usage with single model instance across app lifecycle
- **AdMob Integration**: Revenue generation with policy-compliant ad frequency (every 3rd analysis)
- **App Tracking Transparency**: Full iOS 14.5+ compliance with user privacy controls
- **Gallery Integration**: Save results to photo library with user permission
- **Native Splash Screen**: Custom branding with flutter_native_splash integration

## Technical Stack

- **Framework**: Flutter SDK 3.8.1+
- **ML Engine**: TensorFlow Lite (tflite_flutter 0.11.0)
- **Platform**: iOS 14.5+ (with App Tracking Transparency)
- **Monetization**: Google Mobile Ads 6.0.0
- **Image Processing**: image 4.1.3 with memory-optimized preprocessing
- **Gallery Access**: image_gallery_saver 2.0.3 + permission_handler 11.0.1
- **Internationalization**: flutter_intl with ARB files for 5 languages
- **UI Icons**: Cupertino Icons 1.0.8 for native iOS feel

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
- iOS Simulator or physical iOS device (iOS 14.5+)
- CocoaPods installed

### Installation

1. Clone the repository
```bash
git clone [repository-url]
cd facial_age_test_ai
```

2. Install Flutter dependencies
```bash
flutter pub get
```

3. Install iOS dependencies
```bash
cd ios && pod install && cd ..
```

4. Configure AdMob (Optional for testing)
   - Update iOS app ID in `ios/Runner/Info.plist`
   - Replace test ad unit IDs in `lib/admob.dart` with your production IDs

5. Generate app icons and splash screen
```bash
flutter pub run flutter_launcher_icons
flutter pub run flutter_native_splash:create
```

6. Run the application
```bash
flutter run -d ios
```

### Internationalization Setup

If adding new languages:
```bash
flutter packages pub run intl_utils:generate
```

## Build and Deployment

### Development Build
```bash
flutter build ios --debug --flavor dev
```

### Release Build
```bash
flutter build ipa --release
```

### App Store Deployment
1. Update version in `pubspec.yaml` (currently 1.1.0+1)
2. Open `ios/Runner.xcworkspace` in Xcode
3. Configure signing certificates and provisioning profiles
4. Set deployment target to iOS 14.5+
5. Archive and upload through Xcode or Transporter

### Key iOS Configuration

The app includes critical iOS-specific configurations in `Info.plist`:

- **UIFileSharingEnabled**: `false` - Prevents external file access for security
- **ITSAppUsesNonExemptEncryption**: `false` - Simplifies App Store review process
- **NSUserTrackingUsageDescription**: Required for AdMob App Tracking Transparency
- **NSPhotoLibraryUsageDescription**: Required for gallery save functionality
- **LSSupportsOpeningDocumentsInPlace**: `false` - Additional security measure
- **UIFileSharingEnabled**: `false` - Disables iTunes file sharing
- **CFBundleLocalizations**: Declares supported languages (ko, en, ja, vi, zh-Hant)

### Portrait-Only Orientation
App is configured for portrait-only mode via:
- `main.dart`: `SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp])`
- iOS project settings: Portrait orientation only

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

### Memory Usage Profile
- **Initial load**: ~370MB (baseline Flutter app)
- **With TensorFlow Lite model**: ~430-450MB (model loaded once)
- **Processing peak**: ~480-490MB (temporary image processing spikes)
- **Stable operation**: 430-450MB (consistent across app lifecycle)
- **Memory optimization**: 75% reduction via 112×112 tensor size vs 224×224

### Processing Performance
- **Model initialization**: ~1-2 seconds (one-time per app session)
- **Image preprocessing**: ~200-300ms (resize + normalize)
- **ML inference**: ~300-500ms (age prediction)
- **Total processing time**: ~500ms-1s per image
- **UI responsiveness**: Maintained through async processing with progress indicators

### Static Model Benefits
- **Memory stability**: No memory leaks from repeated model loading
- **Performance consistency**: Predictable response times after initial load
- **Resource efficiency**: Single model instance shared across all predictions

## AdMob Integration

### Revenue Strategy
- **Ad frequency**: Every 3rd image analysis (33% monetization rate)
- **Ad format**: Banner and interstitial ads
- **User experience**: Non-intrusive ad placement with skip options
- **Memory management**: Automatic ad instance cleanup after display

### Privacy Compliance
- **App Tracking Transparency**: Full iOS 14.5+ compliance
- **User consent**: Explicit tracking permission request
- **Test/Production modes**: Separate ad unit configurations for development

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

## Project Assets

### TensorFlow Lite Model
- **File**: `assets/model_unquant.tflite` - Unquantized TensorFlow Lite model for age prediction
- **Labels**: `assets/labels.txt` - Age group classification labels
- **Model Type**: Image classification for facial age estimation

### Visual Assets
- **App Icon**: `assets/images/app_icon.png` - iOS app launcher icon
- **Splash Screen**: `assets/images/splash_icon.png` - Native splash screen branding
- **Logo**: `assets/images/logo.png` - In-app branding element

### Splash Screen Configuration
- **Background Color**: #402100 (custom brown theme)
- **Content Mode**: Center positioning for iOS
- **Fullscreen**: Disabled for status bar visibility

## Development Dependencies

### Build Tools
- **flutter_launcher_icons 0.13.1**: Automated icon generation for iOS
- **flutter_native_splash 2.3.13**: Native splash screen generation
- **flutter_lints 5.0.0**: Code quality and style enforcement
- **flutter_test**: Built-in testing framework

## License

This project is privately developed and not intended for redistribution. All rights reserved.

## Development Notes

### Current Limitations
- **Platform Support**: iOS only (no Android implementation)
- **iOS Version**: Requires iOS 14.5+ for full App Tracking Transparency functionality
- **Model Accuracy**: Varies with image quality, lighting, and face positioning
- **Language Priority**: Korean and English are primary supported languages

### Technical Constraints
- **Portrait Mode Only**: Fixed orientation for optimal user experience
- **Memory Requirements**: ~450MB stable operation (consider device limits)
- **Offline Operation**: No network required for core functionality (AdMob requires network)

### Future Development Opportunities
- **Model Enhancement**: Improved accuracy with updated TensorFlow Lite models
- **Language Expansion**: Additional internationalization beyond current 5 languages
- **Performance Optimization**: Further memory usage reduction techniques
- **Error Recovery**: Enhanced user experience during processing failures
- **Android Port**: Cross-platform expansion possibility