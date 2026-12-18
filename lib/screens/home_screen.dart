import 'package:flutter/material.dart';

import '../app_strings.dart';
import 'public_display_screen.dart';
import 'settings_screen.dart';
import 'staff_login_screen.dart';
import 'take_token_screen.dart';
import 'track_token_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: clinicQUrdu,
      builder: (context, urdu, _) {
        final s = AppStrings(urdu);
        final options = <_HomeOption>[
          _HomeOption(
            title: s.takeToken,
            subtitle: s.takeTokenSubtitle,
            icon: Icons.confirmation_number_rounded,
            color: const Color(0xFF0E7C86),
            destination: 'take',
          ),
          _HomeOption(
            title: s.trackToken,
            subtitle: s.trackTokenSubtitle,
            icon: Icons.queue_rounded,
            color: const Color(0xFF2563EB),
            destination: 'track',
          ),
          _HomeOption(
            title: s.publicDisplay,
            subtitle: s.publicDisplaySubtitle,
            icon: Icons.monitor_rounded,
            color: const Color(0xFF7C3AED),
            destination: 'display',
          ),
          _HomeOption(
            title: s.staffLogin,
            subtitle: s.staffLoginSubtitle,
            icon: Icons.admin_panel_settings_rounded,
            color: const Color(0xFFB45309),
            destination: 'staff',
          ),
        ];

        return Scaffold(
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(22, 28, 22, 28),
              children: [
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF063B4D), Color(0xFF0E7C86)],
                    ),
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.local_hospital_rounded,
                              color: Colors.white, size: 42),
                          const Spacer(),
                          IconButton(
                            tooltip: s.settings,
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const SettingsScreen(),
                                ),
                              );
                            },
                            icon: const Icon(Icons.settings_rounded,
                                color: Colors.white),
                            style: IconButton.styleFrom(
                              backgroundColor:
                                  Colors.white.withValues(alpha: 0.16),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        s.welcome,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        s.welcomeSubtitle,
                        style: const TextStyle(
                            color: Color(0xFFD8F3F1), height: 1.45),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                for (int i = 0; i < options.length; i++) ...[
                  _AnimatedOptionCard(option: options[i], index: i),
                  if (i != options.length - 1) const SizedBox(height: 14),
                ],
                const SizedBox(height: 22),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF1F2),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFFECDD3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.emergency_rounded,
                          color: Color(0xFFDC2626)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          s.emergencyNote,
                          style: const TextStyle(
                              color: Color(0xFF881337), height: 1.4),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _HomeOption {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final String destination;

  const _HomeOption({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.destination,
  });
}

class _AnimatedOptionCard extends StatefulWidget {
  final _HomeOption option;
  final int index;

  const _AnimatedOptionCard({required this.option, required this.index});

  @override
  State<_AnimatedOptionCard> createState() => _AnimatedOptionCardState();
}

class _AnimatedOptionCardState extends State<_AnimatedOptionCard> {
  bool _pressed = false;

  void _open() {
    Widget? page;
    switch (widget.option.destination) {
      case 'take':
        page = const TakeTokenScreen();
        break;
      case 'track':
        page = const TrackTokenScreen();
        break;
      case 'display':
        page = const PublicDisplayScreen();
        break;
      case 'staff':
        page = const StaffLoginScreen();
        break;
    }
    if (page != null) {
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => page!));
    } else {
      final s = AppStrings(clinicQUrdu.value);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(s.comingWithFirebase)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 550 + (widget.index * 160)),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 34 * (1 - value)),
            child: child,
          ),
        );
      },
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1,
        duration: const Duration(milliseconds: 130),
        child: Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          child: InkWell(
            borderRadius: BorderRadius.circular(24),
            onTapDown: (_) => setState(() => _pressed = true),
            onTapCancel: () => setState(() => _pressed = false),
            onTap: () {
              setState(() => _pressed = false);
              _open();
            },
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFFE2E8F0)),
                boxShadow: [
                  BoxShadow(
                    color: widget.option.color.withValues(alpha: 0.10),
                    blurRadius: 22,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 62,
                    height: 62,
                    decoration: BoxDecoration(
                      color: widget.option.color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Icon(widget.option.icon,
                        color: widget.option.color, size: 32),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.option.title,
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          widget.option.subtitle,
                          style: const TextStyle(
                            color: Color(0xFF64748B),
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    isRtl
                        ? Icons.arrow_back_ios_new_rounded
                        : Icons.arrow_forward_ios_rounded,
                    size: 18,
                    color: const Color(0xFF94A3B8),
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
