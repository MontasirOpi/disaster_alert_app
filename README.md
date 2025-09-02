# Disaster Alert App

A comprehensive Flutter mobile application for real-time disaster and flood alerts with social media integration. Built to provide timely, location-based alerts and visualizations for enhanced situational awareness during emergencies.

## 🌟 Features

### Core Functionality
- **Real-Time Alerts**: Fetch live disaster and flood alert data from multiple APIs (GDACS, OpenWeatherMap)
- **Social Media Integration**: Monitor and display tweets with relevant hashtags (#floodBD, #CycloneMocha)
- **Interactive Map**: Display alerts and user location with OpenStreetMap integration
- **Push Notifications**: Instant notifications for relevant alerts and tweets
- **SOS Feature**: Emergency distress messaging with location sharing

### User Experience
- **Secure Authentication**: Firebase-based user management with email/password
- **Location Services**: GPS-based alert filtering and emergency location sharing
- **Offline Access**: Cache latest alerts for offline viewing
- **Multi-language Support**: Ready for localization
- **Dark/Light Theme**: Adaptive theming system

### Disaster Management
- **Weather Monitoring**: Real-time weather data and severe weather alerts
- **Safety Tips**: Categorized disaster preparedness and response guidance
- **Emergency Contacts**: Quick access to local emergency services
- **Evacuation Routes**: Navigation assistance during emergencies

## 🏗️ Architecture

### State Management
- **Provider Pattern**: Clean separation of concerns with ChangeNotifier
- **Repository Pattern**: Abstracted data access layer
- **Service Layer**: Modular API and external service integration

### Data Models
- **Alert**: Disaster alert information with severity levels
- **WeatherData**: Comprehensive weather information
- **SocialMediaPost**: Social media content with metadata
- **User**: User profile and preferences

### Services
- **AlertService**: Disaster alert data fetching and processing
- **WeatherService**: Weather API integration and data parsing
- **SocialMediaService**: Social media monitoring and analysis
- **LocationService**: GPS and geolocation services

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (3.0.0 or higher)
- Dart SDK (3.0.0 or higher)
- Android Studio / VS Code
- Firebase project setup

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/yourusername/disaster-alert-app.git
   cd disaster-alert-app
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Firebase Setup**
   - Create a new Firebase project
   - Enable Authentication, Firestore, and Cloud Messaging
   - Download `google-services.json` (Android) and `GoogleService-Info.plist` (iOS)
   - Place them in the appropriate platform directories

4. **API Keys Configuration**
   - OpenWeatherMap API key for weather data
   - Twitter API credentials for social media integration
   - Update the respective service files with your API keys

5. **Run the app**
   ```bash
   flutter run
   ```

## 📱 Screenshots

### Authentication
- Splash screen with animated logo
- Login with email/password
- User registration with validation
- Password reset functionality

### Main Interface
- Dashboard with critical alerts
- Interactive map view
- Social media feed
- User profile management

### Emergency Features
- SOS button for distress calls
- Emergency contact management
- Safety tips and resources
- Evacuation guidance

## 🔧 Configuration

### Environment Variables
Create a `.env` file in the root directory:
```env
OPENWEATHER_API_KEY=your_openweather_api_key
TWITTER_API_KEY=your_twitter_api_key
FIREBASE_PROJECT_ID=your_firebase_project_id
```

### Firebase Configuration
1. Enable Authentication methods (Email/Password)
2. Set up Firestore database rules
3. Configure Cloud Messaging for push notifications
4. Set up Storage for media files

### API Endpoints
- **GDACS**: Global Disaster Alert and Coordination System
- **OpenWeatherMap**: Weather data and forecasts
- **Twitter API**: Social media monitoring
- **Custom APIs**: Disaster management systems

## 🧪 Testing

### Unit Tests
```bash
flutter test
```

### Integration Tests
```bash
flutter test integration_test/
```

### Widget Tests
```bash
flutter test test/widget_test.dart
```

## 📦 Dependencies

### Core Dependencies
- **Flutter**: UI framework
- **Firebase**: Backend services
- **Provider**: State management
- **HTTP**: API communication

### UI Components
- **flutter_map**: Interactive maps
- **fl_chart**: Data visualization
- **flutter_svg**: Vector graphics
- **cached_network_image**: Image caching

### Location & Maps
- **geolocator**: GPS services
- **geocoding**: Address conversion
- **latlong2**: Coordinate handling

### Social Media
- **snscrape**: Social media scraping
- **Twitter API**: Official Twitter integration

## 🔒 Security Features

- **Data Encryption**: Secure storage of sensitive information
- **API Key Protection**: Environment-based configuration
- **User Privacy**: Location sharing controls
- **Authentication**: Secure user verification
- **Data Validation**: Input sanitization and validation

## 🌍 Localization

The app is prepared for multiple languages:
- English (default)
- Bengali (বাংলা)
- Hindi (हिन्दी)
- Arabic (العربية)

## 📊 Performance

- **Lazy Loading**: Efficient data fetching
- **Image Caching**: Optimized media handling
- **Background Processing**: Minimal battery impact
- **Offline Support**: Reduced data usage

## 🚨 Emergency Features

### SOS System
- One-tap emergency activation
- Automatic location sharing
- Emergency contact notification
- Integration with emergency services

### Alert System
- Real-time disaster notifications
- Severity-based prioritization
- Location-specific filtering
- Historical alert tracking

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Submit a pull request

### Code Style
- Follow Flutter/Dart conventions
- Use meaningful variable names
- Add comprehensive documentation
- Maintain test coverage

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- **GDACS**: Disaster alert data
- **OpenWeatherMap**: Weather information
- **Twitter**: Social media platform
- **Flutter Community**: Open-source contributions
- **Emergency Services**: Public safety information

## 📞 Support

For support and questions:
- **Email**: support@disasteralert.com
- **Documentation**: [docs.disasteralert.com](https://docs.disasteralert.com)
- **Issues**: [GitHub Issues](https://github.com/yourusername/disaster-alert-app/issues)

## 🔮 Roadmap

### Phase 1 (Current)
- [x] Basic app structure
- [x] Authentication system
- [x] Alert management
- [x] Weather integration

### Phase 2 (Next)
- [ ] Interactive maps
- [ ] Social media integration
- [ ] Push notifications
- [ ] Offline support

### Phase 3 (Future)
- [ ] Machine learning predictions
- [ ] Advanced analytics
- [ ] Multi-language support
- [ ] Community features

---

**Stay Safe, Stay Informed** 🚨

Built with ❤️ for community safety and disaster preparedness.
