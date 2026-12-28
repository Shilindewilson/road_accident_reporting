import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const AccidentApp());
}

class AccidentApp extends StatelessWidget {
  const AccidentApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Road Accident Report',
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
      useMaterial3: true,
    ),
    home: const GuestHomePage(),
  );
}

// Local storage service: reports are saved on this device.
class ReportStorage {
  static const String _storageKey = 'accident_reports';

  static Future<List<Map<String, dynamic>>> getReports() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);

    if (raw == null || raw.isEmpty) return [];

    final decoded = jsonDecode(raw) as List;
    return decoded
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList();
  }

  static Future<void> saveReport(Map<String, dynamic> report) async {
    final reports = await getReports();
    reports.insert(0, report);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, jsonEncode(reports));
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selectedIndex = 0;

  final List<Widget> pages = const [
    DashboardPage(),
    ReportsPage(),
    SafetyPage(),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
    body: pages[selectedIndex],
    bottomNavigationBar: NavigationBar(
      selectedIndex: selectedIndex,
      onDestinationSelected: (index) =>
          setState(() => selectedIndex = index),
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.home_outlined),
          label: 'Home',
        ),
        NavigationDestination(
          icon: Icon(Icons.assignment_outlined),
          label: 'Reports',
        ),
        NavigationDestination(
          icon: Icon(Icons.health_and_safety_outlined),
          label: 'Safety',
        ),
      ],
    ),
  );
}


// GUEST HOME PAGE: users can report an accident without signing in.
class GuestHomePage extends StatelessWidget {
  const GuestHomePage({super.key});

  void openAuthPage(BuildContext context, String mode) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AuthInfoPage(mode: mode),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFFF5F7FA),
    body: SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 28),
            const CircleAvatar(
              radius: 38,
              backgroundColor: Colors.blue,
              child: Icon(
                Icons.health_and_safety,
                color: Colors.white,
                size: 42,
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'ROAD ACCIDENT REPORTING',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Report road accidents and help improve road safety.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, color: Colors.black54),
            ),
            const SizedBox(height: 35),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.warning_rounded,
                    color: Colors.white,
                    size: 42,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Witnessed an accident?',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'You can submit an accident report without creating an account.',
                    style: TextStyle(color: Colors.white, fontSize: 14),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.red,
                      ),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ReportAccidentPage(),
                        ),
                      ),
                      icon: const Icon(Icons.add_alert),
                      label: const Text(
                        'REPORT ACCIDENT',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            const Text(
              'Access your account',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            const Text(
              'Sign in or create an account to access My Reports, Accident Map and other features.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 48,
              child: ElevatedButton(
                onPressed: () => openAuthPage(context, 'Login'),
                child: const Text('LOGIN'),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 48,
              child: OutlinedButton(
                onPressed: () => openAuthPage(context, 'Create Account'),
                child: const Text('CREATE ACCOUNT'),
              ),
            ),
            const SizedBox(height: 25),
            const Text(
              'For emergencies, contact the relevant emergency services directly.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: Colors.black54),
            ),
          ],
        ),
      ),
    ),
  );
}

// Temporary authentication screen layout.
// Real account creation and login will be connected in the Firebase step.

class AuthInfoPage extends StatefulWidget {
  final String mode;

  const AuthInfoPage({super.key, required this.mode});

  @override
  State<AuthInfoPage> createState() => _AuthInfoPageState();
}

class _AuthInfoPageState extends State<AuthInfoPage> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool isLoading = false;
  bool obscurePassword = true;
  bool obscureConfirmPassword = true;

  bool get isLogin => widget.mode == 'Login';

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> authenticate() async {
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text;
    final confirmPassword = confirmPasswordController.text;

    if (email.isEmpty || password.isEmpty ||
        (!isLogin && (name.isEmpty || confirmPassword.isEmpty))) {
      showMessage('Please fill all required fields.');
      return;
    }

    if (!isLogin && password != confirmPassword) {
      showMessage('Passwords do not match.');
      return;
    }

    if (password.length < 6) {
      showMessage('Password must contain at least 6 characters.');
      return;
    }

    setState(() => isLoading = true);

    try {
      final auth = FirebaseAuth.instance;

      if (isLogin) {
        await auth.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
      } else {
        final credential =
        await auth.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );

        await credential.user?.updateDisplayName(name);
        await credential.user?.reload();
      }

      if (!mounted) return;

      if (isLogin) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Login successful!'),
          ),
        );

        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (_) => const HomePage(),
          ),
              (route) => false,
        );
      } else {
        await auth.signOut();

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Account created successfully. Please login.'),
          ),
        );

        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (_) => const AuthInfoPage(mode: 'Login'),
          ),
              (route) => false,
        );
      }
    } on FirebaseAuthException catch (e) {
      String message;

      switch (e.code) {
        case 'email-already-in-use':
          message = 'This email is already registered.';
          break;
        case 'invalid-email':
          message = 'Please enter a valid email address.';
          break;
        case 'weak-password':
          message = 'Your password is too weak.';
          break;
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
          message = 'Incorrect email or password.';
          break;
        case 'network-request-failed':
          message = 'Check your internet connection.';
          break;
        case 'too-many-requests':
          message = 'Too many attempts. Try again later.';
          break;
        default:
          message = e.message ?? 'Authentication failed.';
      }

      if (mounted) showMessage(message);
    } catch (e) {
      if (mounted) {
        showMessage('Something went wrong. Please try again.');
      }
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.mode)),
      backgroundColor: const Color(0xFFF5F7FA),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(
                    isLogin
                        ? Icons.login
                        : Icons.person_add_alt_1,
                    size: 52,
                    color: Colors.blue,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    isLogin
                        ? 'Welcome Back'
                        : 'Create Your Account',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 22),

                  if (!isLogin) ...[
                    const Text('Full Name'),
                    const SizedBox(height: 7),
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        hintText: 'Enter your full name',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  const Text('Email Address'),
                  const SizedBox(height: 7),
                  TextField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      hintText: 'Enter your email address',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                  ),
                  const SizedBox(height: 16),

                  const Text('Password'),
                  const SizedBox(height: 7),
                  TextField(
                    controller: passwordController,
                    obscureText: obscurePassword,
                    decoration: InputDecoration(
                      hintText: 'Enter your password',
                      border: const OutlineInputBorder(),
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        icon: Icon(
                          obscurePassword
                              ? Icons.visibility
                              : Icons.visibility_off,
                        ),
                        onPressed: () {
                          setState(() {
                            obscurePassword = !obscurePassword;
                          });
                        },
                      ),
                    ),
                  ),

                  if (!isLogin) ...[
                    const SizedBox(height: 16),
                    const Text('Confirm Password'),
                    const SizedBox(height: 7),
                    TextField(
                      controller: confirmPasswordController,
                      obscureText: obscureConfirmPassword,
                      decoration: InputDecoration(
                        hintText: 'Confirm your password',
                        border: const OutlineInputBorder(),
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          icon: Icon(
                            obscureConfirmPassword
                                ? Icons.visibility
                                : Icons.visibility_off,
                          ),
                          onPressed: () {
                            setState(() {
                              obscureConfirmPassword =
                              !obscureConfirmPassword;
                            });
                          },
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: 22),
                  SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: isLoading ? null : authenticate,
                      child: isLoading
                          ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                          : Text(
                        isLogin ? 'LOGIN' : 'CREATE ACCOUNT',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}


// HOME DASHBOARD
class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFFF5F7FA),
    body: SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ROAD SAFETY',
                        style: TextStyle(
                          color: Colors.blue,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        'Accident Reporting',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton.icon(
                  onPressed: () async {
                    await FirebaseAuth.instance.signOut();

                    if (!context.mounted) return;

                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const GuestHomePage(),
                      ),
                          (route) => false,
                    );
                  },
                  icon: const Icon(Icons.logout, color: Colors.red),
                  label: const Text(
                    'Logout',
                    style: TextStyle(color: Colors.red),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 25),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.warning_rounded,
                    color: Colors.white,
                    size: 40,
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Witnessed an accident?',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Report the accident and help save lives.',
                    style: TextStyle(color: Colors.white),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.red,
                      ),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ReportAccidentPage(),
                        ),
                      ),
                      child: const Text('REPORT ACCIDENT'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 25),
            const Text(
              'Quick Actions',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),
            Row(
              children: [
                Expanded(
                  child: actionCard(
                    icon: Icons.location_on,
                    title: 'Accident Map',
                    color: Colors.blue,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AccidentMapPage(),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: actionCard(
                    icon: Icons.assignment,
                    title: 'My Reports',
                    color: Colors.orange,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ReportsPage(),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 25),
            const Text(
              'Road Safety Tip',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.lightbulb, color: Colors.orange, size: 30),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Always wear your seatbelt and avoid using your phone while driving.',
                      style: TextStyle(fontSize: 15),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 25),
            const Text(
              'Emergency Information',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Column(
                children: [
                  EmergencyRow(Icons.local_hospital, 'Medical Assistance'),
                  Divider(),
                  EmergencyRow(Icons.local_police, 'Police Assistance'),
                  Divider(),
                  EmergencyRow(Icons.fire_truck, 'Fire and Rescue'),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

Widget actionCard({
  required IconData icon,
  required String title,
  required Color color,
  required VoidCallback onTap,
}) =>
    InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 35),
            const SizedBox(height: 10),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );

class EmergencyRow extends StatelessWidget {
  final IconData icon;
  final String title;

  const EmergencyRow(this.icon, this.title, {super.key});

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, color: Colors.blue),
      const SizedBox(width: 12),
      Text(title),
    ],
  );
}

// REPORT ACCIDENT PAGE
class ReportAccidentPage extends StatefulWidget {
  const ReportAccidentPage({super.key});

  @override
  State<ReportAccidentPage> createState() => _ReportAccidentPageState();
}

class _ReportAccidentPageState extends State<ReportAccidentPage> {
  final nameController = TextEditingController();
  final locationController = TextEditingController();
  final descriptionController = TextEditingController();

  String accidentType = 'Vehicle Collision';
  bool isSaving = false;

  double? accidentLatitude;
  double? accidentLongitude;

  @override
  void dispose() {
    nameController.dispose();
    locationController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  // Get the phone's current GPS coordinates for the accident location.
  Future<void> getAccidentLocation() async {
    try {
      final serviceEnabled =
      await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please turn on GPS')),
        );
        return;
      }

      LocationPermission permission =
      await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Location permission denied')),
        );
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      if (!mounted) return;

      setState(() {
        accidentLatitude = position.latitude;
        accidentLongitude = position.longitude;
        locationController.text =
        '${position.latitude}, ${position.longitude}';
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Accident location captured successfully'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not get location: $e')),
      );
    }
  }

  Future<void> submitReport() async {
    if (nameController.text.trim().isEmpty ||
        locationController.text.trim().isEmpty ||
        descriptionController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields')),
      );
      return;
    }

    setState(() => isSaving = true);

    final report = <String, dynamic>{
      'name': nameController.text.trim(),
      'location': locationController.text.trim(),
      'latitude': accidentLatitude,
      'longitude': accidentLongitude,
      'type': accidentType,
      'description': descriptionController.text.trim(),
      'date': DateTime.now().toIso8601String(),
      'status': 'Pending',
    };

    try {
      await ReportStorage.saveReport(report);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Accident report saved successfully!'),
        ),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not save report. Please try again.'),
        ),
      );
    } finally {
      if (mounted) setState(() => isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFFF5F7FA),
    appBar: AppBar(title: const Text('Report Accident')),
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Accident Information',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          const Text('Your Name'),
          const SizedBox(height: 8),
          TextField(
            controller: nameController,
            decoration: InputDecoration(
              hintText: 'Enter your name',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              filled: true,
              fillColor: Colors.white,
            ),
          ),
          const SizedBox(height: 20),
          const Text('Accident Location'),
          const SizedBox(height: 8),
          TextField(
            controller: locationController,
            onChanged: (_) {
              // If the user edits the location manually, do not attach
              // previously captured GPS coordinates to the new text.
              if (accidentLatitude != null ||
                  accidentLongitude != null) {
                setState(() {
                  accidentLatitude = null;
                  accidentLongitude = null;
                });
              }
            },
            decoration: InputDecoration(
              hintText: 'Enter accident location',
              prefixIcon: const Icon(Icons.location_on),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              filled: true,
              fillColor: Colors.white,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: getAccidentLocation,
              icon: const Icon(Icons.my_location),
              label: const Text('USE CURRENT GPS LOCATION'),
            ),
          ),
          if (accidentLatitude != null &&
              accidentLongitude != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'GPS captured: '
                    '${accidentLatitude!.toStringAsFixed(6)}, '
                    '${accidentLongitude!.toStringAsFixed(6)}',
                style: const TextStyle(
                  color: Colors.green,
                  fontSize: 12,
                ),
              ),
            ),
          const SizedBox(height: 20),
          const Text('Accident Type'),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: accidentType,
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              filled: true,
              fillColor: Colors.white,
            ),
            items: const [
              DropdownMenuItem(
                value: 'Vehicle Collision',
                child: Text('Vehicle Collision'),
              ),
              DropdownMenuItem(
                value: 'Motorcycle Accident',
                child: Text('Motorcycle Accident'),
              ),
              DropdownMenuItem(
                value: 'Pedestrian Accident',
                child: Text('Pedestrian Accident'),
              ),
              DropdownMenuItem(
                value: 'Other',
                child: Text('Other'),
              ),
            ],
            onChanged: (value) {
              if (value != null) {
                setState(() => accidentType = value);
              }
            },
          ),
          const SizedBox(height: 20),
          const Text('Description'),
          const SizedBox(height: 8),
          TextField(
            controller: descriptionController,
            maxLines: 4,
            decoration: InputDecoration(
              hintText: 'Describe what happened...',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              filled: true,
              fillColor: Colors.white,
            ),
          ),
          const SizedBox(height: 25),
          SizedBox(
            width: double.infinity,
            height: 55,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: isSaving ? null : submitReport,
              child: isSaving
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text(
                'SUBMIT REPORT',
                style: TextStyle(fontSize: 16),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

// ACCIDENT MAP PAGE: shows current location and reports with GPS coordinates.
class AccidentMapPage extends StatefulWidget {
  const AccidentMapPage({super.key});

  @override
  State<AccidentMapPage> createState() => _AccidentMapPageState();
}

class _AccidentMapPageState extends State<AccidentMapPage> {
  Position? currentPosition;
  List<Map<String, dynamic>> reports = [];
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadMapData();
  }

  Future<void> loadMapData() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final serviceEnabled =
      await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        throw Exception('Please turn on your phone location (GPS).');
      }

      LocationPermission permission =
      await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        throw Exception('Location permission was denied.');
      }

      if (permission == LocationPermission.deniedForever) {
        throw Exception(
          'Location permission is permanently denied. Enable it in app settings.',
        );
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      final savedReports = await ReportStorage.getReports();

      if (!mounted) return;

      setState(() {
        currentPosition = position;
        reports = savedReports;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        errorMessage = e.toString().replaceFirst('Exception: ', '');
        isLoading = false;
      });
    }
  }

  List<Marker> buildReportMarkers() {
    final markers = <Marker>[];

    for (final report in reports) {
      final lat = report['latitude'];
      final lng = report['longitude'];

      if (lat is! num || lng is! num) continue;

      markers.add(
        Marker(
          point: LatLng(lat.toDouble(), lng.toDouble()),
          width: 48,
          height: 55,
          child: GestureDetector(
            onTap: () => showReportDetails(report),
            child: const Icon(
              Icons.warning_rounded,
              color: Colors.orange,
              size: 38,
            ),
          ),
        ),
      );
    }

    return markers;
  }

  void showReportDetails(Map<String, dynamic> report) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('${report['type'] ?? 'Accident'}'),
        content: Text(
          'Location: ${report['location'] ?? 'Not provided'}\n\n'
              'Reporter: ${report['name'] ?? 'Unknown'}\n\n'
              'Description: ${report['description'] ?? 'No description'}\n\n'
              'Status: ${report['status'] ?? 'Pending'}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('CLOSE'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final accidentMarkers = buildReportMarkers();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Accident Map'),
        actions: [
          IconButton(
            onPressed: loadMapData,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh map and reports',
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null
          ? Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.location_off,
                size: 70,
                color: Colors.red,
              ),
              const SizedBox(height: 16),
              Text(
                errorMessage!,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: loadMapData,
                icon: const Icon(Icons.refresh),
                label: const Text('Try Again'),
              ),
            ],
          ),
        ),
      )
          : Stack(
        children: [
          FlutterMap(
            options: MapOptions(
              initialCenter: LatLng(
                currentPosition!.latitude,
                currentPosition!.longitude,
              ),
              initialZoom: 14,
            ),
            children: [
              TileLayer(
                urlTemplate:
                'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName:
                'com.example.road_accident_reporting',
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: LatLng(
                      currentPosition!.latitude,
                      currentPosition!.longitude,
                    ),
                    width: 55,
                    height: 60,
                    child: const Icon(
                      Icons.my_location,
                      color: Colors.blue,
                      size: 38,
                    ),
                  ),
                  ...accidentMarkers,
                ],
              ),
            ],
          ),
          Positioned(
            left: 10,
            right: 10,
            bottom: 10,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Map legend',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    const Row(
                      children: [
                        Icon(
                          Icons.my_location,
                          color: Colors.blue,
                          size: 20,
                        ),
                        SizedBox(width: 6),
                        Text('Your current location'),
                        SizedBox(width: 16),
                        Icon(
                          Icons.warning_rounded,
                          color: Colors.orange,
                          size: 20,
                        ),
                        SizedBox(width: 6),
                        Text('Reported accident'),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Accident reports shown: ${accidentMarkers.length}',
                      style: const TextStyle(fontSize: 12),
                    ),
                    const Text(
                      '© OpenStreetMap contributors',
                      style: TextStyle(fontSize: 11),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// REPORTS PAGE - loads saved reports from device storage.
class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key});

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  late Future<List<Map<String, dynamic>>> reportsFuture;

  @override
  void initState() {
    super.initState();
    reportsFuture = ReportStorage.getReports();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFFF5F7FA),
    appBar: AppBar(
      title: const Text('Accident Reports'),
      actions: [
        IconButton(
          icon: const Icon(Icons.refresh),
          onPressed: () => setState(
                () => reportsFuture = ReportStorage.getReports(),
          ),
          tooltip: 'Refresh reports',
        ),
      ],
    ),
    body: FutureBuilder<List<Map<String, dynamic>>>(
      future: reportsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return const Center(child: Text('Unable to load reports.'));
        }

        final savedReports = snapshot.data ?? [];

        if (savedReports.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'No accident reports yet. Reports you submit will appear here.',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: savedReports.length,
          itemBuilder: (context, index) {
            final report = savedReports[index];
            final date =
            DateTime.tryParse('${report['date'] ?? ''}');
            final dateText = date == null
                ? ''
                : '${date.day}/${date.month}/${date.year}  '
                '${date.hour.toString().padLeft(2, '0')}:'
                '${date.minute.toString().padLeft(2, '0')}';

            return Card(
              margin: const EdgeInsets.only(bottom: 14),
              child: ListTile(
                contentPadding: const EdgeInsets.all(14),
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFFFE5E5),
                  child: Icon(Icons.warning, color: Colors.red),
                ),
                title: Text(
                  '${report['type'] ?? 'Accident'}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    '${report['location'] ?? ''}\n'
                        'Reporter: ${report['name'] ?? ''}\n'
                        '$dateText\n'
                        '${report['description'] ?? ''}',
                  ),
                ),
                trailing: Text(
                  '${report['status'] ?? 'Pending'}',
                  style: const TextStyle(
                    color: Colors.orange,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            );
          },
        );
      },
    ),
  );
}



// SAFETY PAGE
class SafetyPage extends StatelessWidget {
  const SafetyPage({super.key});

  static const List<Map<String, dynamic>> tips = [
    {
      'title': 'Observe Speed Limits',
      'description':
      'Always obey speed limits, slow down in high-risk areas and maintain a safe distance from other vehicles.',
      'icon': Icons.speed,
      'videoId': '92qF_SmIC58',
    },
    {
      'title': 'Wear Your Seatbelt',
      'description':
      'Always wear your seatbelt and ensure that all passengers are properly secured before travelling.',
      'icon': Icons.health_and_safety,
      'videoId': 'h60zfujnHsI',
    },
    {
      'title': 'Wear a Safety Helmet',
      'description':
      'Always wear a properly fitted and approved helmet when riding a motorcycle.',
      'icon': Icons.sports_motorsports,
      'videoId': 'kmj6bSOq66Y',
    },
    {
      'title': 'Avoid Phone Use While Driving',
      'description':
      'Do not text, call or use your phone while driving. Keep your attention on the road.',
      'icon': Icons.phone_disabled,
      'videoId': '0sny1gj_bsI',
    },
    {
      'title': 'Use Pedestrian Crossings',
      'description':
      'Use designated pedestrian crossings. Stop, look both ways and cross when it is safe.',
      'icon': Icons.directions_walk,
      'videoId': 'WEYMQ_V0SYQ',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text('Road Safety Tips'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Stay Safe on the Road',
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Learn important road safety practices through these tips and educational videos.',
            style: TextStyle(
              color: Colors.black54,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 20),

          ...tips.asMap().entries.map((entry) {
            final index = entry.key;
            final tip = entry.value;

            return Card(
              margin: const EdgeInsets.only(bottom: 16),
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: Colors.blue.shade50,
                          child: Icon(
                            tip['icon'] as IconData,
                            color: Colors.blue,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            '${index + 1}. ${tip['title']}',
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      tip['description'] as String,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.black54,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 15),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.play_circle_fill),
                        label: const Text('WATCH VIDEO'),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => SafetyVideoPage(
                                title: tip['title'] as String,
                                videoId: tip['videoId'] as String,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}


class SafetyVideoPage extends StatefulWidget {
  final String title;
  final String videoId;

  const SafetyVideoPage({
    super.key,
    required this.title,
    required this.videoId,
  });

  @override
  State<SafetyVideoPage> createState() => _SafetyVideoPageState();
}

class _SafetyVideoPageState extends State<SafetyVideoPage> {
  late YoutubePlayerController controller;

  @override
  void initState() {
    super.initState();

    controller = YoutubePlayerController.fromVideoId(
      videoId: widget.videoId,
      autoPlay: false,
    );
  }

  @override
  void dispose() {
    controller.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
      ),
      body: Column(
        children: [
          YoutubePlayer(
            controller: controller,
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              widget.title,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

