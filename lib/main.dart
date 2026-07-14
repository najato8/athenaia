import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'LoginPage.dart'; // <-- Import your LoginPage
import 'package:athenaia/director_dashboard.dart';
import 'package:athenaia/manager_dashboard.dart';
import 'package:athenaia/user_home.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  Map<String, dynamic>? user;

  @override
  Widget build(BuildContext context) {
    Widget home;
    if (user == null) {
      home = LoginPage(onLogin: (u) => setState(() => user = u));
    } else if (user!['role'] == 'manager') {
      home = ManagerDashboard(
        user: user!,
        onLogout: () => setState(() => user = null),
      );
    } else if (user!['role'] == 'director') {
      home = DirectorDashboard(
        user: user!,
        onLogout: () => setState(() => user = null),
      );
    } else {
      home = UserHome(user: user!, onLogout: () => setState(() => user = null));
    }

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Athénaia - Gestion de stock',
      theme: ThemeData(
        primaryColor: const Color(0xFF02569B), // Flutter blue
        scaffoldBackgroundColor: Colors.white,
        colorScheme: ColorScheme.fromSwatch().copyWith(
          primary: const Color(0xFF02569B),
          secondary: const Color(0xFF40C4FF), // Light blue accent
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: const Color(0xFF02569B),
          titleTextStyle: GoogleFonts.merriweather(
            textStyle: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          iconTheme: const IconThemeData(color: Colors.white),
        ),
        textTheme: TextTheme(
          bodyLarge: GoogleFonts.merriweather(
            textStyle: const TextStyle(color: Color(0xFF212121), fontSize: 16),
          ),
          bodyMedium: GoogleFonts.merriweather(
            textStyle: const TextStyle(color: Color(0xFF212121), fontSize: 14),
          ),
          titleLarge: GoogleFonts.merriweather(
            textStyle: const TextStyle(
              color: Color(0xFF212121),
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        cardTheme: CardTheme(
          color: const Color(0xFFE3F2FD), // Very light blue
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.0),
            side: const BorderSide(color: Color(0xFF40C4FF), width: 1.5),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF40C4FF), // Light blue accent
            foregroundColor: const Color(0xFF02569B), // Flutter blue text
            textStyle: GoogleFonts.merriweather(
              textStyle: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
      home: home,
    );
  }
}
