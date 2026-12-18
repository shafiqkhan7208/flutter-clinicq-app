import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_settings.dart';
import 'app_strings.dart';
import 'firebase_options.dart';
import 'notification_service.dart';
import 'screens/splash_screen.dart';

// ClinicQ — Hospital / Clinic Smart Queue & Appointment System
// Ye file sirf app start karti hai. Har screen ki apni file hai.

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  // Phase 13 security: mareez ko chup chaap gumnam pehchan milti hai,
  // taaki har token ka malik system ko maloom ho. Staff login isay
  // apne asal account se badal deta hai.
  try {
    if (FirebaseAuth.instance.currentUser == null) {
      await FirebaseAuth.instance.signInAnonymously();
    }
  } catch (_) {
    // Internet na ho to app phir bhi khulegi; token lete waqt dobara
    // koshish hogi.
  }
  final prefs = await SharedPreferences.getInstance();
  clinicQUrdu.value = prefs.getBool('clinicq_urdu') ?? false;
  await loadClinicQSettings();
  await ClinicQNotifications.initialize();
  await ClinicQNotifications.pushToken();
  await ClinicQNotifications.watchSavedToken();
  runApp(const ClinicQApp());
}

class ClinicQApp extends StatelessWidget {
  const ClinicQApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: clinicQUrdu,
      builder: (context, urdu, _) {
        return ValueListenableBuilder<int>(
          valueListenable: clinicQAccentIndex,
          builder: (context, accentIndex, _) {
            final accent = clinicQAccent;
            return ValueListenableBuilder<double>(
              valueListenable: clinicQTextScale,
              builder: (context, textScale, _) {
                return MaterialApp(
                  debugShowCheckedModeBanner: false,
                  title: 'ClinicQ',
                  theme: ThemeData(
                    useMaterial3: true,
                    colorScheme: ColorScheme.fromSeed(
                      seedColor: accent,
                      brightness: Brightness.light,
                    ),
                    scaffoldBackgroundColor: const Color(0xFFF4FAFB),
                    inputDecorationTheme: InputDecorationTheme(
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide:
                            const BorderSide(color: Color(0xFFD7E8EA)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide:
                            const BorderSide(color: Color(0xFFD7E8EA)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: accent, width: 1.6),
                      ),
                    ),
                  ),
                  builder: (context, child) {
                    final media = MediaQuery.of(context);
                    return Directionality(
                      textDirection:
                          urdu ? TextDirection.rtl : TextDirection.ltr,
                      child: MediaQuery(
                        data: media.copyWith(
                          textScaler: TextScaler.linear(textScale),
                        ),
                        child: child ?? const SizedBox.shrink(),
                      ),
                    );
                  },
                  home: const SplashScreen(),
                );
              },
            );
          },
        );
      },
    );
  }
}
