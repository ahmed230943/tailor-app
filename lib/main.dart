import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'screens/login_screen.dart';
import 'screens/admin_dashboard.dart';
import 'screens/customer_dashboard.dart';
import 'services/auth_service.dart';
// If you used flutterfire configure, import the generated options:
import 'firebase_options.dart'; // optional

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // If you have firebase_options generated:
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // If not generated, use Firebase.initializeApp(); and follow docs.
  runApp(const TailorApp());
}

class TailorApp extends StatelessWidget {
  const TailorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tailor App',
      theme: ThemeData(primarySwatch: Colors.indigo),
      home: const RootPage(),
    );
  }
}

class RootPage extends StatefulWidget {
  const RootPage({super.key});
  @override
  _RootPageState createState() => _RootPageState();
}

class _RootPageState extends State<RootPage> {
  final AuthService _authService = AuthService();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // Not logged in -> show login
        if (!snapshot.hasData) return const LoginScreen();

        // Logged in -> check role in Firestore
        final user = snapshot.data!;
        return FutureBuilder<String?>(
          future: _authService.getUserRole(user.uid),
          builder: (context, roleSnap) {
            if (roleSnap.connectionState != ConnectionState.done) {
              return const Scaffold(body: Center(child: CircularProgressIndicator()));
            }
            final role = roleSnap.data ?? 'customer';
            if (role == 'admin') {
              return const AdminDashboard();
            } else {
              return const CustomerDashboard();
            }
          },
        );
      },
    );
  }
}
