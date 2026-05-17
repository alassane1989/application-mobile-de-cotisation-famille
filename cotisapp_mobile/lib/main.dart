import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'controllers/auth_controller.dart';
import 'views/screens/login_screen.dart';
import 'views/screens/dashboard_screen.dart';
import 'views/screens/invitation_screen.dart';
import 'views/screens/join_group_screen.dart';
import 'views/screens/register_screen.dart';
import 'views/screens/announcements_screen.dart';
import 'views/screens/create_announcement_screen.dart';
import 'views/screens/add_payment_screen.dart';
import 'views/screens/settings_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Récupérer le token sauvegardé
  final prefs = await SharedPreferences.getInstance();
  final token = prefs.getString('auth_token');
  
  runApp(MyApp(initialToken: token));
}

class MyApp extends StatelessWidget {
  final String? initialToken;
  
  const MyApp({super.key, this.initialToken});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AuthController(initialToken),
      child: MaterialApp(
        title: 'CotisApp',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primaryColor: const Color(0xFF185FA5),
          fontFamily: 'Poppins',
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.white,
            foregroundColor: Color(0xFF111827),
            elevation: 0,
            centerTitle: true,
          ),
        ),
        initialRoute: '/',
        routes: {
          '/': (context) => Consumer<AuthController>(
            builder: (context, auth, _) {
              if (auth.isLoading) {
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              }
              
              if (auth.isAuthenticated) {
                return const DashboardScreen();
              }
              
              return const LoginScreen();
            },
          ),
          '/dashboard': (context) => const DashboardScreen(),
          '/register': (context) => const RegisterScreen(isCreatingGroup: true),
          '/join': (context) => const JoinGroupScreen(),
        },
        onGenerateRoute: (settings) {
          if (settings.name == '/invitation') {
            final args = settings.arguments as Map<String, dynamic>;
            return MaterialPageRoute(
              builder: (context) => InvitationScreen(
                group: args['group'],
                invitationCode: args['invitationCode'],
              ),
            );
          }
          if (settings.name == '/announcements') {
            return MaterialPageRoute(
              builder: (context) => const AnnouncementsScreen(),
            );
          }
          if (settings.name == '/create-announcement') {
            return MaterialPageRoute(
              builder: (context) => const CreateAnnouncementScreen(),
            );
          }
          // je vens d'ajouter 1
          if (settings.name == '/add-payment') {
  return MaterialPageRoute(
    builder: (context) => const AddPaymentScreen(),
  );
}

// Ecran du paramètre


if (settings.name == '/settings') {
  return MaterialPageRoute(
    builder: (context) => const SettingsScreen(),
  );
}
          return null;
        },
      ),
    );
  }
}