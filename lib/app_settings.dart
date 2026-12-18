import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Settings ki saari choices yahan rehti hain.
/// Har choice phone mein save hoti hai aur app dobara khulne par wapas aati hai.
final ValueNotifier<bool> clinicQModernHome = ValueNotifier<bool>(true);
final ValueNotifier<int> clinicQAccentIndex = ValueNotifier<int>(0);
final ValueNotifier<double> clinicQTextScale = ValueNotifier<double>(1);
final ValueNotifier<int> clinicQAlertThreshold = ValueNotifier<int>(5);
final ValueNotifier<bool> clinicQNotifications = ValueNotifier<bool>(true);

const List<Color> clinicQAccentColors = <Color>[
  Color(0xFF0E7C86), // Teal
  Color(0xFF2563EB), // Blue
  Color(0xFF7C3AED), // Purple
  Color(0xFF16A34A), // Green
];

Color get clinicQAccent {
  final index = clinicQAccentIndex.value;
  if (index < 0 || index >= clinicQAccentColors.length) {
    return clinicQAccentColors.first;
  }
  return clinicQAccentColors[index];
}

Future<void> loadClinicQSettings() async {
  final prefs = await SharedPreferences.getInstance();
  clinicQModernHome.value = prefs.getBool('clinicq_modern_home') ?? true;
  clinicQAccentIndex.value = prefs.getInt('clinicq_accent_index') ?? 0;
  clinicQTextScale.value = prefs.getDouble('clinicq_text_scale') ?? 1;
  clinicQAlertThreshold.value = prefs.getInt('clinicq_alert_threshold') ?? 5;
  clinicQNotifications.value = prefs.getBool('clinicq_notifications') ?? true;
}

Future<void> setClinicQModernHome(bool modern) async {
  clinicQModernHome.value = modern;
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool('clinicq_modern_home', modern);
}

Future<void> setClinicQAccentIndex(int index) async {
  clinicQAccentIndex.value = index;
  final prefs = await SharedPreferences.getInstance();
  await prefs.setInt('clinicq_accent_index', index);
}

Future<void> setClinicQTextScale(double scale) async {
  clinicQTextScale.value = scale;
  final prefs = await SharedPreferences.getInstance();
  await prefs.setDouble('clinicq_text_scale', scale);
}

Future<void> setClinicQAlertThreshold(int threshold) async {
  clinicQAlertThreshold.value = threshold;
  final prefs = await SharedPreferences.getInstance();
  await prefs.setInt('clinicq_alert_threshold', threshold);
}

Future<void> setClinicQNotifications(bool enabled) async {
  clinicQNotifications.value = enabled;
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool('clinicq_notifications', enabled);
}
