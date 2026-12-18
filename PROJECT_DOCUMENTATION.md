# WoSafe - Women Safety Mobile Application

## Project Overview

WoSafe is a comprehensive women safety mobile application built with Flutter that provides real-time emergency assistance, location tracking, and safety features. The app enables users to stay connected with their emergency contacts through intelligent alert systems, voice commands, and various safety mechanisms.

## Key Features

### 1. **Emergency Alert System**

- **Shake Detection**: Triggers SOS alerts by detecting rapid device shaking (3 consecutive shakes)
- **Scream Detection**: Uses audio monitoring to detect screams (≥92 dB) and automatically sends emergency alerts
- **One-Tap SOS**: Quick emergency button for immediate help
- **Fake Call Feature**: Simulates incoming calls to help escape uncomfortable situations

### 2. **Location & Tracking**

- **Real-time GPS Tracking**: Tracks and shares live location with emergency contacts
- **Get Home Safe**: Periodic location updates sent to selected contacts every 15 minutes
- **Location Sharing**: Automatically includes Google Maps links in emergency messages

### 3. **Communication Features**

- **Emergency Contacts Management**: Store and manage trusted contacts
- **Automated SMS Alerts**: Sends location-based emergency messages to all saved contacts
- **Direct Calling**: Quick access to emergency services (Police, Ambulance, Fire Brigade)

### 4. **Voice Assistant Integration**

- **Alan AI Voice Commands**: Hands-free operation with 14+ voice commands
- **Voice-activated Features**: Control app functions without touching the device
- Supported commands: fake call, siren, emergency services, spy camera detection, etc.

### 5. **Safety Tools**

- **Hidden Camera Detection**: Uses magnetometer sensors to detect hidden cameras
- **Loud Siren/Alarm**: Activates emergency siren to attract attention
- **Self-Defense Guide**: Educational content on self-defense techniques
- **Safety Articles**: Curated safety tips and awareness content

### 6. **Smart Features**

- **Battery Monitor**: Tracks device battery and alerts contacts if battery is low
- **Background Services**: Runs safety features even when app is in background
- **Offline Functionality**: Core features work without internet connection

## Technical Stack

### **Frontend Framework**

- **Flutter SDK 3.9.2**: Cross-platform mobile app development
- **Dart**: Primary programming language
- **Material Design**: UI/UX implementation

### **State Management**

- **Provider**: State management pattern
- **GetX**: Navigation and dependency injection
- **Shared Preferences**: Local state persistence

### **Location & Maps**

- **Geolocator**: Real-time GPS location tracking
- **Geocoding**: Address to coordinates conversion
- **Google Maps Flutter**: Interactive map integration
- **Location Package**: Location services and permissions

### **Sensors & Hardware**

- **Sensors Plus**: Accelerometer, gyroscope, magnetometer access
- **Noise Meter**: Audio level detection for scream alerts
- **Camera**: Camera access for hidden camera detection
- **Vibration**: Haptic feedback for alerts
- **Battery Plus**: Battery status monitoring

### **Communication**

- **Another Telephony**: SMS sending functionality
- **Flutter Phone Direct Caller**: Direct call functionality
- **URL Launcher**: Open maps, make calls, send messages
- **Flutter Contacts**: Access device contacts

### **Background Processing**

- **Workmanager**: Schedule periodic background tasks
- **Wakelock Plus**: Keep device awake during critical operations

### **Security & Storage**

- **Flutter Secure Storage**: Encrypted local storage for sensitive data
- **Encrypt**: Data encryption utilities
- **SQLite**: Local database for contacts and settings
- **Path Provider**: File system access

### **Permissions Management**

- **Permission Handler**: Comprehensive permission management
- Location, SMS, Phone, Contacts, Camera, Microphone, Storage permissions

### **UI Components & Animations**

- **Lottie**: Vector animations
- **Flutter Spinkit**: Loading indicators
- **Avatar Glow**: Animated avatar effects
- **Flutter Glow**: Glow effects
- **Carousel Slider**: Image carousels
- **Flutter Slidable**: Swipeable list items
- **Pinput**: PIN input widget
- **Blurry**: Blur effects for dialogs

### **Audio & Media**

- **Audioplayers**: Play emergency siren and alerts
- **Flutter Ringtone Player**: System ringtone playback
- **YouTube Player Flutter**: Embedded video tutorials

### **Web Integration**

- **Flutter InAppWebView**: Alan AI voice assistant integration
- **HTTP & Dio**: Network requests and API calls

### **Third-Party Integrations**

- **Alan AI SDK**: Voice assistant and natural language processing
- **Google Maps API**: Location visualization
- **Cab Services Integration**: Quick access to Uber, Ola, Rapido

### **Device & App Management**

- **Device Apps Plus**: List and manage installed apps
- **Installed Apps**: App detection and launching
- **Flutter Device Apps**: Device application access
- **Android Intent Plus**: Android intents for app launching

### **Utilities**

- **Intl**: Internationalization and date formatting
- **UUID**: Generate unique identifiers
- **Vector Math**: Mathematical operations for sensor calculations
- **Google Fonts**: Custom typography
- **Fluttertoast**: Toast notifications

## Architecture & Design Patterns

### **Project Structure**

```
lib/
├── Dashboard/          # Main app screens
│   ├── home.dart       # Home screen with safety features
│   ├── dashboard.dart  # Main navigation container
│   ├── DashWidgets/    # Reusable dashboard widgets
│   ├── Settings/       # App settings and about
│   └── ContactScreens/ # Emergency contacts management
├── Onboarding/        # First-time user onboarding
├── Fake call/         # Fake call feature
├── SelfDefence/       # Self-defense guide
├── HiddenCamera/      # Spy camera detection
├── alan/              # Alan AI integration
├── animations/        # Custom animations
├── background_services.dart  # Background task management
├── shake_detector.dart       # Shake detection logic
└── main.dart          # App entry point
```

### **Design Patterns Used**

- **MVC Pattern**: Separation of UI, logic, and data
- **Provider Pattern**: State management
- **Singleton Pattern**: Shared preferences and services
- **Observer Pattern**: Sensor event listening
- **Factory Pattern**: Widget creation

## Key Algorithms & Logic

### 1. **Shake Detection Algorithm**

```
- Monitor accelerometer events in real-time
- Calculate g-force: sqrt(gX² + gY² + gZ²)
- Threshold: g-force > 7 (customizable)
- Count consecutive shakes within 500ms window
- Trigger alert after 3 valid shakes
- Reset counter after 3 seconds of inactivity
```

### 2. **Scream Detection**

```
- Continuous audio level monitoring using microphone
- Detect noise level >= 92 decibels
- Immediate alert trigger on threshold breach
- Background processing for always-on protection
```

### 3. **Hidden Camera Detection**

```
- Monitor magnetometer sensor readings
- Calculate magnetic field strength: sqrt(x² + y² + z²)
- Track maximum field strength
- Detect anomalies in magnetic field patterns
- Alert user of potential hidden cameras
```

## Performance Optimizations

- **Lazy Loading**: Load widgets and data on demand
- **Image Caching**: Efficient asset management
- **Background Task Optimization**: Minimal battery usage
- **Sensor Sampling Rate Control**: Balance accuracy and power consumption
- **Null Safety**: Dart null-safety for crash prevention

## Security Features

- **Encrypted Storage**: Sensitive data encrypted at rest
- **Permission Validation**: Runtime permission checks
- **Secure SMS Transmission**: Direct system SMS API usage
- **PIN Protection**: Optional PIN lock for alert features
- **Privacy-First Design**: Minimal data collection

## Platform Support

- **Android**: Full feature support (API 21+)
- **iOS**: Core features supported (iOS 11+)
- **Target Platforms**: Mobile phones and tablets

## Testing & Quality Assurance

- Unit tests for core logic
- Widget tests for UI components
- Integration tests for critical flows
- Real device testing on multiple Android versions
- Performance profiling and optimization

## Development Practices

- **Version Control**: Git for source code management
- **Code Quality**: Flutter lints and static analysis
- **Documentation**: Inline code comments and documentation
- **Modular Design**: Reusable components and services
- **Error Handling**: Comprehensive exception handling

## Future Enhancements

- Firebase integration for cloud features
- Multi-language support
- Wearable device integration
- Community safety network
- AI-powered threat detection
- Video recording during emergencies
- Live video streaming to contacts

## Impact & Use Cases

- **Personal Safety**: Individual women's security
- **Educational Institutions**: Campus safety solutions
- **Corporate Environments**: Employee safety programs
- **Public Transportation**: Commuter safety
- **Night Travel**: Enhanced security for solo travelers

## Technical Achievements

- Real-time sensor data processing
- Background service management
- Complex permission handling
- Voice recognition integration
- Multi-threaded operations
- Efficient battery management
- Cross-platform development
- Native Android features integration

## Learning Outcomes

- Mobile app development lifecycle
- Sensor integration and signal processing
- Real-time location tracking
- Background service architecture
- State management patterns
- UI/UX design principles
- Third-party API integration
- Permission and security handling
- Performance optimization techniques

## Project Statistics

- **Lines of Code**: ~10,000+
- **Number of Dependencies**: 50+
- **Features Implemented**: 15+
- **Screens**: 20+
- **Development Time**: Ongoing
- **Supported Android Versions**: API 21-35

## Installation & Deployment

```bash
# Clone repository
git clone [repository-url]

# Install dependencies
flutter pub get

# Run on device/emulator
flutter run

# Build APK
flutter build apk --release

# Build App Bundle
flutter build appbundle
```

## Repository Structure

```
wosafe/
├── android/           # Android-specific code
├── ios/              # iOS-specific code
├── lib/              # Dart source code
├── assets/           # Images, icons, animations
├── test/             # Unit and widget tests
├── pubspec.yaml      # Dependencies and configuration
└── README.md         # Project documentation
```

## Contact & Contributions

- **Developer**: [Your Name]
- **Institution**: IIIT Bhubaneswar
- **Technology Stack**: Flutter, Dart, Android SDK
- **Project Type**: Academic/Personal Project
- **Status**: Active Development

---

## Resume Summary

**WoSafe - Women Safety Mobile Application**

- Developed a comprehensive Flutter-based women safety app with 15+ features
- Implemented real-time GPS tracking, shake detection, and scream alert systems
- Integrated 50+ Flutter packages including sensors, location services, and AI voice commands
- Built background services for always-on protection with minimal battery usage
- Created custom algorithms for shake detection and hidden camera detection using sensor fusion
- Designed intuitive UI/UX following Material Design guidelines
- Managed complex state with Provider pattern and GetX
- Implemented secure local storage and encrypted data handling
- Integrated Alan AI for hands-free voice control with 14+ commands
- Handled runtime permissions for location, SMS, contacts, camera, and microphone
- Deployed background task scheduling with WorkManager for periodic location updates
- Technologies: Flutter, Dart, Firebase, Google Maps API, Alan AI SDK, SQLite

**Key Technical Skills Demonstrated**:

- Mobile App Development (Flutter/Dart)
- Sensor Integration (Accelerometer, Magnetometer, Microphone)
- Real-time Location Tracking & Geofencing
- Background Service Architecture
- State Management (Provider, GetX)
- API Integration & Network Programming
- Database Management (SQLite, Secure Storage)
- Voice Recognition & AI Integration
- Security & Encryption
- Performance Optimization
- Version Control (Git)

---

_This project demonstrates proficiency in mobile app development, sensor programming, real-time systems, and creating impactful solutions for social good._
