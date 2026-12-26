import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/ngo_dashboard_screen.dart';
import 'firebase_options.dart';

import 'services/ngo_service.dart';
import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await NotificationService.initialize();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'KindDrop',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF146D40)),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF8FAF8),
        fontFamily: 'Plus Jakarta Sans',
      ),
      home: const AuthWrapper(),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // While waiting for connection, show a loader
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(color: Color(0xFF146D40)),
            ),
          );
        }

        // In testing, if we can't connect or user is null,
        // we still allow them to stay on whatever page the Navigator put them on.
        // If the app just started (user null), show LoginPage.
        if (snapshot.data == null) {
          return const LoginPage();
        } else {
          return StartScreen(key: ValueKey(snapshot.data!.uid), uid: snapshot.data!.uid);
        }
      },
    );
  }
}

/// Opens the NGO dashboard for approved NGOs and the donor home for others.
class StartScreen extends StatefulWidget {
  const StartScreen({super.key, required this.uid});

  final String uid;

  @override
  State<StartScreen> createState() => _StartScreenState();
}

class _StartScreenState extends State<StartScreen> {
  late final Future<bool> _isNgo = NGOService().isApprovedNgo(widget.uid);

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _isNgo,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(color: Color(0xFF146D40)),
            ),
          );
        }
        return snapshot.data == true ? const NGODashboardScreen() : const HomeScreen();
      },
    );
  }
}
