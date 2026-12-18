import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../app_settings.dart';
import '../app_strings.dart';
import '../clinic_helpers.dart';
import 'public_display_screen.dart';
import 'settings_screen.dart';
import 'staff_login_screen.dart';
import 'take_token_screen.dart';
import 'track_token_screen.dart';
import 'visit_history_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: clinicQUrdu,
      builder: (context, urdu, _) {
        final s = AppStrings(urdu);
        return ValueListenableBuilder<bool>(
          valueListenable: clinicQModernHome,
          builder: (context, modern, _) {
            return ValueListenableBuilder<int>(
              valueListenable: clinicQAccentIndex,
              builder: (context, _, __) {
                return Scaffold(
                  body: SafeArea(
                    child: modern
                        ? _ModernHome(strings: s)
                        : _ClassicHome(strings: s),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}

void _openSettings(BuildContext context) {
  Navigator.of(context).push(
    MaterialPageRoute(builder: (_) => const SettingsScreen()),
  );
}

void _openPage(BuildContext context, Widget page) {
  Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
}

class _ModernHome extends StatelessWidget {
  final AppStrings strings;
  const _ModernHome({required this.strings});

  @override
  Widget build(BuildContext context) {
    final accent = clinicQAccent;
    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 24, 22, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Color.lerp(accent, Colors.black, 0.42)!, accent],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(
                color: accent.withValues(alpha: 0.28),
                blurRadius: 28,
                offset: const Offset(0, 14),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Icon(Icons.local_hospital_rounded,
                        color: accent, size: 34),
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: strings.settings,
                    onPressed: () => _openSettings(context),
                    icon: const Icon(Icons.settings_rounded,
                        color: Colors.white),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white.withValues(alpha: 0.16),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                strings.welcome,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 29,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                strings.welcomeSubtitle,
                style: const TextStyle(color: Colors.white, height: 1.45),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: _LiveSummaryBox(
                      label: strings.doctorsAvailableToday,
                      stream: FirebaseFirestore.instance
                          .collection('doctors')
                          .snapshots(),
                      count: (docs) {
                        var total = 0;
                        for (final doc in docs) {
                          if (clinicQDoctorAvailable(doc.data())) total++;
                        }
                        return total;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _LiveSummaryBox(
                      label: strings.patientsWaitingNow,
                      stream: FirebaseFirestore.instance
                          .collection('tokens')
                          .where('dateKey', isEqualTo: clinicQDateKey())
                          .where('status', isEqualTo: 'waiting')
                          .snapshots(),
                      count: (docs) => docs.length,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 26),
        Text(
          strings.whatDoYouNeed,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 14),
        _HeroTokenCard(strings: strings),
        const SizedBox(height: 14),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 14,
          crossAxisSpacing: 14,
          childAspectRatio: 0.92,
          children: [
            _GridCard(
              title: strings.trackToken,
              subtitle: strings.trackTokenSubtitle,
              icon: Icons.queue_rounded,
              color: const Color(0xFF2563EB),
              onTap: () => _openPage(context, const TrackTokenScreen()),
            ),
            _GridCard(
              title: strings.myVisits,
              subtitle: strings.myVisitsHomeSubtitle,
              icon: Icons.history_rounded,
              color: const Color(0xFF0F766E),
              onTap: () => _openPage(context, const VisitHistoryScreen()),
            ),
            _GridCard(
              title: strings.publicDisplay,
              subtitle: strings.publicDisplaySubtitle,
              icon: Icons.monitor_rounded,
              color: const Color(0xFF7C3AED),
              onTap: () => _openPage(context, const PublicDisplayScreen()),
            ),
            _GridCard(
              title: strings.staffLogin,
              subtitle: strings.staffLoginSubtitle,
              icon: Icons.admin_panel_settings_rounded,
              color: const Color(0xFFB45309),
              onTap: () => _openPage(context, const StaffLoginScreen()),
            ),
          ],
        ),
        const SizedBox(height: 18),
        _EmergencyNote(strings: strings),
      ],
    );
  }
}

class _LiveSummaryBox extends StatelessWidget {
  final String label;
  final Stream<QuerySnapshot<Map<String, dynamic>>> stream;
  final int Function(List<QueryDocumentSnapshot<Map<String, dynamic>>> docs)
      count;

  const _LiveSummaryBox({
    required this.label,
    required this.stream,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
      ),
      child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: stream,
        builder: (context, snapshot) {
          final List<QueryDocumentSnapshot<Map<String, dynamic>>> docs =
              snapshot.data?.docs ??
                  <QueryDocumentSnapshot<Map<String, dynamic>>>[];
          final value = snapshot.hasData ? count(docs) : -1;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 350),
                child: Text(
                  value < 0 ? '—' : '$value',
                  key: ValueKey(value),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(height: 3),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  height: 1.3,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _HeroTokenCard extends StatelessWidget {
  final AppStrings strings;
  const _HeroTokenCard({required this.strings});

  @override
  Widget build(BuildContext context) {
    final accent = clinicQAccent;
    return Material(
      color: accent,
      borderRadius: BorderRadius.circular(26),
      child: InkWell(
        borderRadius: BorderRadius.circular(26),
        onTap: () => _openPage(context, const TakeTokenScreen()),
        child: Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            boxShadow: [
              BoxShadow(
                color: accent.withValues(alpha: 0.25),
                blurRadius: 24,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Icon(Icons.confirmation_number_rounded,
                    color: accent, size: 38),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.takeToken,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 23,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      strings.takeTokenSubtitle,
                      style:
                          const TextStyle(color: Colors.white, height: 1.35),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_rounded,
                  color: Colors.white, size: 30),
            ],
          ),
        ),
      ),
    );
  }
}

class _GridCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _GridCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFFE2E8F0)),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.10),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(icon, color: color, size: 31),
              ),
              const Spacer(),
              Text(
                title,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 5),
              Text(
                subtitle,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFF64748B),
                  height: 1.32,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ClassicHome extends StatelessWidget {
  final AppStrings strings;
  const _ClassicHome({required this.strings});

  @override
  Widget build(BuildContext context) {
    final accent = clinicQAccent;
    final options = <_ClassicOption>[
      _ClassicOption(strings.takeToken, strings.takeTokenSubtitle,
          Icons.confirmation_number_rounded, accent, const TakeTokenScreen()),
      _ClassicOption(strings.trackToken, strings.trackTokenSubtitle,
          Icons.queue_rounded, const Color(0xFF2563EB),
          const TrackTokenScreen()),
      _ClassicOption(strings.myVisits, strings.myVisitsHomeSubtitle,
          Icons.history_rounded, const Color(0xFF0F766E),
          const VisitHistoryScreen()),
      _ClassicOption(strings.publicDisplay, strings.publicDisplaySubtitle,
          Icons.monitor_rounded, const Color(0xFF7C3AED),
          const PublicDisplayScreen()),
      _ClassicOption(strings.staffLogin, strings.staffLoginSubtitle,
          Icons.admin_panel_settings_rounded, const Color(0xFFB45309),
          const StaffLoginScreen()),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 28, 22, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Color.lerp(accent, Colors.black, 0.42)!, accent],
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
                    tooltip: strings.settings,
                    onPressed: () => _openSettings(context),
                    icon: const Icon(Icons.settings_rounded,
                        color: Colors.white),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white.withValues(alpha: 0.16),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                strings.welcome,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                strings.welcomeSubtitle,
                style: const TextStyle(color: Colors.white, height: 1.45),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        for (int i = 0; i < options.length; i++) ...[
          _ClassicCard(option: options[i]),
          if (i != options.length - 1) const SizedBox(height: 14),
        ],
        const SizedBox(height: 20),
        _EmergencyNote(strings: strings),
      ],
    );
  }
}

class _ClassicOption {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final Widget page;
  const _ClassicOption(
      this.title, this.subtitle, this.icon, this.color, this.page);
}

class _ClassicCard extends StatelessWidget {
  final _ClassicOption option;
  const _ClassicCard({required this.option});

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () => _openPage(context, option.page),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Row(
            children: [
              Container(
                width: 62,
                height: 62,
                decoration: BoxDecoration(
                  color: option.color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(option.icon, color: option.color, size: 32),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      option.title,
                      style: const TextStyle(
                          fontSize: 19, fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      option.subtitle,
                      style: const TextStyle(
                          color: Color(0xFF64748B), height: 1.35),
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
    );
  }
}

class _EmergencyNote extends StatelessWidget {
  final AppStrings strings;
  const _EmergencyNote({required this.strings});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF1F2),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFFECDD3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.emergency_rounded, color: Color(0xFFDC2626)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              strings.emergencyNote,
              style: const TextStyle(color: Color(0xFF881337), height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}
