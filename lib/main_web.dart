import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  runApp(WoSafeWebApp());
}

class WoSafeWebApp extends StatelessWidget {
  const WoSafeWebApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'WoSafe - Women Safety App',
      theme: ThemeData(
        fontFamily: GoogleFonts.poppins().fontFamily,
        primarySwatch: Colors.pink,
        primaryColor: Color(0xFFE91E63),
        colorScheme: ColorScheme.fromSwatch(
          primarySwatch: Colors.pink,
        ).copyWith(
          primary: Color(0xFFE91E63),
          secondary: Color(0xFF673AB7),
        ),
      ),
      home: WebHomePage(),
    );
  }
}

class WebHomePage extends StatefulWidget {
  const WebHomePage({super.key});

  @override
  State<WebHomePage> createState() => _WebHomePageState();
}

class _WebHomePageState extends State<WebHomePage> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    WebDashboardScreen(),
    WebFeaturesScreen(),
    WebAboutScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Theme.of(context).primaryColor,
        unselectedItemColor: Colors.grey,
        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.security),
            label: 'Features',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.info),
            label: 'About',
          ),
        ],
      ),
    );
  }
}

class WebDashboardScreen extends StatelessWidget {
  const WebDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Icon(Icons.shield, color: Colors.white),
            SizedBox(width: 8),
            Text(
              'WoSafe',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 24,
              ),
            ),
          ],
        ),
        backgroundColor: Theme.of(context).primaryColor,
        elevation: 0,
        centerTitle: false,
        actions: [
          IconButton(
            icon: Icon(Icons.notifications, color: Colors.white),
            onPressed: () {
              _showWebAlert(context, 'Notifications', 
                'In the mobile app, you would receive real-time safety alerts here.');
            },
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Theme.of(context).primaryColor.withValues(alpha: 0.1),
              Colors.white,
            ],
          ),
        ),
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildWelcomeCard(context),
              SizedBox(height: 20),
              _buildQuickActions(context),
              SizedBox(height: 20),
              _buildEmergencyFeatures(context),
              SizedBox(height: 20),
              _buildSafetyTools(context),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _showSOSDialog(context);
        },
        backgroundColor: Colors.red,
        tooltip: 'Emergency SOS',
        child: Icon(Icons.emergency, color: Colors.white, size: 32),
      ),
    );
  }

  Widget _buildWelcomeCard(BuildContext context) {
    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [Color(0xFFE91E63), Color(0xFF673AB7)],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.waving_hand, color: Colors.white, size: 28),
                SizedBox(width: 10),
                Text(
                  'Welcome to WoSafe',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            SizedBox(height: 12),
            Text(
              'Your personal safety companion. Stay connected with loved ones and access emergency services instantly.',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.9),
                fontSize: 16,
              ),
            ),
            SizedBox(height: 16),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '🌐 Web Demo Version',
                style: TextStyle(color: Colors.white, fontSize: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildActionCard(
                context,
                Icons.phone,
                'Emergency Call',
                Colors.red,
                () => _showWebAlert(context, 'Emergency Call', 
                  'In the mobile app, this would directly call emergency services (100, 101, 102, 108).'),
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: _buildActionCard(
                context,
                Icons.message,
                'Send SOS',
                Colors.orange,
                () => _showWebAlert(context, 'SOS Alert', 
                  'In the mobile app, this would send your location to emergency contacts via SMS.'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionCard(BuildContext context, IconData icon, String title, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Container(
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: color.withValues(alpha: 0.1),
          ),
          child: Column(
            children: [
              Icon(icon, size: 32, color: color),
              SizedBox(height: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmergencyFeatures(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Emergency Features',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 12),
        _buildFeatureCard(
          context,
          Icons.vibration,
          'Shake Detection',
          'Automatic SOS when device is shaken rapidly',
          Colors.purple,
          () => _showWebAlert(context, 'Shake Detection', 
            'Mobile feature: Shake your phone 3 times rapidly to trigger emergency alert.'),
        ),
        SizedBox(height: 12),
        _buildFeatureCard(
          context,
          Icons.mic,
          'Scream Alert',
          'Audio monitoring for emergency situations',
          Colors.red,
          () => _showWebAlert(context, 'Scream Alert', 
            'Mobile feature: Detects screams ≥92dB and automatically sends alerts.'),
        ),
        SizedBox(height: 12),
        _buildFeatureCard(
          context,
          Icons.location_on,
          'Live Location',
          'Real-time GPS tracking and sharing',
          Colors.blue,
          () => _showWebAlert(context, 'Live Location', 
            'Mobile feature: Shares real-time location with emergency contacts.'),
        ),
      ],
    );
  }

  Widget _buildSafetyTools(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Safety Tools',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 12),
        GridView.count(
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.2,
          children: [
            _buildToolCard(
              context,
              Icons.camera_alt,
              'Spy Camera\nDetection',
              Colors.orange,
              () => _showWebAlert(context, 'Spy Camera Detection', 
                'Mobile feature: Uses magnetometer to detect hidden cameras.'),
            ),
            _buildToolCard(
              context,
              Icons.phone_callback,
              'Fake Call',
              Colors.green,
              () => _showWebAlert(context, 'Fake Call', 
                'Mobile feature: Simulate incoming calls to escape uncomfortable situations.'),
            ),
            _buildToolCard(
              context,
              Icons.volume_up,
              'Emergency\nSiren',
              Colors.red,
              () => _showWebAlert(context, 'Emergency Siren', 
                'Mobile feature: Plays loud siren to attract attention.'),
            ),
            _buildToolCard(
              context,
              Icons.record_voice_over,
              'Voice\nAssistant',
              Colors.purple,
              () => _showWebAlert(context, 'Voice Assistant', 
                'Mobile feature: Alan AI voice commands for hands-free operation.'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFeatureCard(BuildContext context, IconData icon, String title, String subtitle, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: ListTile(
          leading: Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color),
          ),
          title: Text(
            title,
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: Text(subtitle),
          trailing: Icon(Icons.arrow_forward_ios, size: 16),
        ),
      ),
    );
  }

  Widget _buildToolCard(BuildContext context, IconData icon, String title, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Container(
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: color.withValues(alpha: 0.1),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 32, color: color),
              SizedBox(height: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSOSDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.warning, color: Colors.red),
            SizedBox(width: 8),
            Text('Emergency SOS'),
          ],
        ),
        content: Text(
          'In the mobile app, this would:\n\n'
          '• Get your current location\n'
          '• Send SMS to emergency contacts\n'
          '• Call emergency services\n'
          '• Start recording video\n'
          '• Activate loud siren\n\n'
          'This is a web demo version.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('📱 SOS Demo: Emergency alert would be sent!'),
                  backgroundColor: Colors.red,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text('Demo SOS', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showWebAlert(BuildContext context, String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Got it!'),
          ),
        ],
      ),
    );
  }
}

class WebFeaturesScreen extends StatelessWidget {
  const WebFeaturesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Safety Features', style: TextStyle(color: Colors.white)),
        backgroundColor: Theme.of(context).primaryColor,
      ),
      body: ListView(
        padding: EdgeInsets.all(16),
        children: [
          _buildFeatureSection('Emergency Alerts', [
            'Shake Detection - 3 rapid shakes trigger SOS',
            'Scream Detection - Audio monitoring ≥92dB',
            'One-tap SOS - Instant emergency activation',
            'Background monitoring - Always protected',
          ], Icons.emergency),
          
          _buildFeatureSection('Location & Tracking', [
            'Real-time GPS tracking',
            'Live location sharing with contacts',
            'Get Home Safe - Periodic updates',
            'Google Maps integration',
          ], Icons.location_on),
          
            _buildFeatureSection('Communication', [
            'Automated SMS alerts to emergency contacts',
            'Direct calling to emergency services',
            'Voice assistant integration (Alan AI)',
            'Hands-free operation',
          ], Icons.chat),          _buildFeatureSection('Smart Safety Tools', [
            'Hidden camera detection using magnetometer',
            'Fake call feature for escape situations',
            'Emergency siren and alerts',
            'Self-defense guide and tips',
          ], Icons.security),
        ],
      ),
    );
  }

  Widget _buildFeatureSection(String title, List<String> features, IconData icon) {
    return Card(
      margin: EdgeInsets.only(bottom: 16),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Color(0xFFE91E63)),
                SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            SizedBox(height: 12),
            ...features.map((feature) => Padding(
              padding: EdgeInsets.symmetric(vertical: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.check_circle, color: Colors.green, size: 16),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(feature, style: TextStyle(fontSize: 14)),
                  ),
                ],
              ),
            )),
          ],
        ),
      ),
    );
  }
}

class WebAboutScreen extends StatelessWidget {
  const WebAboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('About WoSafe', style: TextStyle(color: Colors.white)),
        backgroundColor: Theme.of(context).primaryColor,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Column(
                children: [
                  Container(
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Icon(
                      Icons.shield,
                      size: 80,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                  SizedBox(height: 16),
                  Text(
                    'WoSafe',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                  Text(
                    'Women Safety Mobile Application',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 24),
            
            _buildInfoCard(
              'Project Overview',
              'WoSafe is a comprehensive women safety mobile application that provides real-time emergency assistance, location tracking, and safety features. Built with Flutter for cross-platform compatibility.',
              Icons.info,
            ),
            
            _buildInfoCard(
              'Key Technologies',
              '• Flutter SDK 3.9.2 - Cross-platform development\n'
              '• Dart - Programming language\n'
              '• Firebase - Backend services\n'
              '• Google Maps API - Location services\n'
              '• Alan AI SDK - Voice assistant\n'
              '• Sensors Plus - Hardware integration\n'
              '• 50+ Flutter packages',
              Icons.code,
            ),
            
            _buildInfoCard(
              'Developer',
              'Shaurya Shakya\n'
              'IIIT Bhubaneswar\n\n'
              'Made with ❤️ for women\'s safety',
              Icons.person,
            ),
            
            _buildInfoCard(
              'Web Demo Note',
              'This is a simplified web demo version. The full mobile app includes:\n'
              '• Real sensor integration\n'
              '• Background services\n'
              '• Native platform features\n'
              '• Hardware access (camera, microphone, GPS)\n'
              '• SMS and calling capabilities',
              Icons.web,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(String title, String content, IconData icon) {
    return Card(
      margin: EdgeInsets.only(bottom: 16),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Color(0xFFE91E63)),
                SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            SizedBox(height: 12),
            Text(
              content,
              style: TextStyle(fontSize: 14, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}