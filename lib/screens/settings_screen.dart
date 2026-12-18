import 'package:flutter/material.dart';

import '../app_strings.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: clinicQUrdu,
      builder: (context, urdu, _) {
        final s = AppStrings(urdu);
        return Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            title: Text(s.settings),
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 28),
              children: [
                Text(
                  s.language,
                  style: const TextStyle(
                      fontSize: 24, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                Text(
                  s.languageSubtitle,
                  style:
                      const TextStyle(color: Color(0xFF64748B), height: 1.4),
                ),
                const SizedBox(height: 22),
                _LanguageTile(
                  label: s.english,
                  selected: !urdu,
                  onTap: () => setClinicLanguage(false),
                ),
                const SizedBox(height: 12),
                _LanguageTile(
                  label: s.urduLanguage,
                  selected: urdu,
                  onTap: () => setClinicLanguage(true),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _LanguageTile extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _LanguageTile({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected
                  ? const Color(0xFF0E7C86)
                  : const Color(0xFFE2E8F0),
              width: selected ? 1.8 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                Icons.language_rounded,
                color: selected
                    ? const Color(0xFF0E7C86)
                    : const Color(0xFF94A3B8),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                      fontSize: 17, fontWeight: FontWeight.w700),
                ),
              ),
              if (selected)
                const Icon(Icons.check_circle_rounded,
                    color: Color(0xFF0E7C86)),
            ],
          ),
        ),
      ),
    );
  }
}
