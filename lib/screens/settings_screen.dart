import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../app_settings.dart';
import '../app_strings.dart';
import '../notification_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadInformation();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _loadInformation() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _nameController.text = prefs.getString('clinicq_patient_name') ?? '';
      _phoneController.text = prefs.getString('clinicq_patient_phone') ?? '';
    });
  }

  Future<void> _saveInformation(AppStrings s) async {
    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim().replaceAll(' ', '');
    if (name.isEmpty || phone.length < 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(s.enterNamePhone)),
      );
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('clinicq_patient_name', name);
    await prefs.setString('clinicq_patient_phone', phone);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(s.informationSaved)),
    );
  }

  Future<void> _clearInformation(AppStrings s) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('clinicq_patient_name');
    await prefs.remove('clinicq_patient_phone');
    if (!mounted) return;
    setState(() {
      _nameController.clear();
      _phoneController.clear();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(s.informationCleared)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: clinicQUrdu,
      builder: (context, urdu, _) {
        final s = AppStrings(urdu);
        return Scaffold(
          appBar: AppBar(title: Text(s.settings)),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 32),
              children: [
                _SectionTitle(icon: Icons.language_rounded, title: s.language),
                const SizedBox(height: 8),
                Text(
                  s.languageSubtitle,
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 16),
                _ChoiceTile(
                  icon: Icons.language_rounded,
                  title: s.english,
                  selected: !urdu,
                  onTap: () => setClinicLanguage(false),
                ),
                const SizedBox(height: 10),
                _ChoiceTile(
                  icon: Icons.translate_rounded,
                  title: s.urduLanguage,
                  selected: urdu,
                  onTap: () => setClinicLanguage(true),
                ),
                const SizedBox(height: 30),
                _SectionTitle(
                  icon: Icons.dashboard_customize_rounded,
                  title: s.appearance,
                ),
                const SizedBox(height: 16),
                Text(
                  s.homeStyle,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                ValueListenableBuilder<bool>(
                  valueListenable: clinicQModernHome,
                  builder: (context, modern, _) {
                    return Column(
                      children: [
                        _ChoiceTile(
                          icon: Icons.grid_view_rounded,
                          title: s.modernGrid,
                          subtitle: s.modernGridSubtitle,
                          selected: modern,
                          onTap: () => setClinicQModernHome(true),
                        ),
                        const SizedBox(height: 10),
                        _ChoiceTile(
                          icon: Icons.view_list_rounded,
                          title: s.classicList,
                          subtitle: s.classicListSubtitle,
                          selected: !modern,
                          onTap: () => setClinicQModernHome(false),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 22),
                Text(
                  s.themeColor,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                ValueListenableBuilder<int>(
                  valueListenable: clinicQAccentIndex,
                  builder: (context, selectedIndex, _) {
                    return Row(
                      children: [
                        for (int i = 0; i < clinicQAccentColors.length; i++)
                          Padding(
                            padding: EdgeInsetsDirectional.only(
                              end: i == clinicQAccentColors.length - 1 ? 0 : 14,
                            ),
                            child: InkWell(
                              customBorder: const CircleBorder(),
                              onTap: () => setClinicQAccentIndex(i),
                              child: Container(
                                width: 54,
                                height: 54,
                                decoration: BoxDecoration(
                                  color: clinicQAccentColors[i],
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: selectedIndex == i
                                        ? const Color(0xFF0F172A)
                                        : Colors.transparent,
                                    width: 3,
                                  ),
                                ),
                                child: selectedIndex == i
                                    ? const Icon(
                                        Icons.check_rounded,
                                        color: Colors.white,
                                        size: 28,
                                      )
                                    : null,
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 22),
                Text(
                  s.textSize,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                ValueListenableBuilder<double>(
                  valueListenable: clinicQTextScale,
                  builder: (context, scale, _) {
                    return _SegmentedChoices<double>(
                      values: const <double>[0.9, 1, 1.15],
                      labels: <String>[s.smallText, s.normalText, s.largeText],
                      selected: scale,
                      onChanged: setClinicQTextScale,
                    );
                  },
                ),
                const SizedBox(height: 30),
                _SectionTitle(
                  icon: Icons.notifications_rounded,
                  title: s.notifications,
                ),
                const SizedBox(height: 8),
                Text(
                  s.notificationsSubtitle,
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 16),
                ValueListenableBuilder<bool>(
                  valueListenable: clinicQNotifications,
                  builder: (context, enabled, _) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            enabled
                                ? Icons.notifications_active_rounded
                                : Icons.notifications_off_rounded,
                            color: clinicQAccent,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              s.notifications,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          Switch(
                            value: enabled,
                            onChanged: (value) async {
                              await setClinicQNotifications(value);
                              if (value) {
                                final granted = await ClinicQNotifications
                                    .requestPermission();
                                if (!granted && context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content:
                                          Text(s.notificationPermissionNeeded),
                                    ),
                                  );
                                }
                              }
                            },
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: ClinicQNotifications.showTestNotification,
                  icon: const Icon(Icons.send_rounded),
                  label: Text(s.testNotification),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                _SectionTitle(
                  icon: Icons.notifications_active_rounded,
                  title: s.turnAlert,
                ),
                const SizedBox(height: 8),
                Text(
                  s.turnAlertSubtitle,
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 16),
                ValueListenableBuilder<int>(
                  valueListenable: clinicQAlertThreshold,
                  builder: (context, threshold, _) {
                    return _SegmentedChoices<int>(
                      values: const <int>[3, 5, 10],
                      labels: <String>[
                        '3 ${s.tokensBefore}',
                        '5 ${s.tokensBefore}',
                        '10 ${s.tokensBefore}',
                      ],
                      selected: threshold,
                      onChanged: setClinicQAlertThreshold,
                    );
                  },
                ),
                const SizedBox(height: 30),
                _SectionTitle(
                  icon: Icons.person_rounded,
                  title: s.myInformation,
                ),
                const SizedBox(height: 8),
                Text(
                  s.myInformationSubtitle,
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(
                    labelText: s.patientName,
                    prefixIcon: const Icon(Icons.person_outline_rounded),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    labelText: s.phoneNumber,
                    hintText: '03xxxxxxxxx',
                    prefixIcon: const Icon(Icons.phone_outlined),
                  ),
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  onPressed: () => _saveInformation(s),
                  icon: const Icon(Icons.save_rounded),
                  label: Text(s.saveInformation),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () => _clearInformation(s),
                  icon: const Icon(Icons.delete_outline_rounded),
                  label: Text(s.clearInformation),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: clinicQAccent.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(
                          Icons.local_hospital_rounded,
                          color: clinicQAccent,
                          size: 30,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.aboutClinicQ,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              s.aboutClinicQSubtitle,
                              style: const TextStyle(
                                color: Color(0xFF64748B),
                                height: 1.35,
                              ),
                            ),
                          ],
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

class _SectionTitle extends StatelessWidget {
  final IconData icon;
  final String title;

  const _SectionTitle({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: clinicQAccent, size: 27),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w900),
          ),
        ),
      ],
    );
  }
}

class _ChoiceTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _ChoiceTile({
    required this.icon,
    required this.title,
    this.subtitle,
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
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? clinicQAccent : const Color(0xFFE2E8F0),
              width: selected ? 1.8 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color: selected ? clinicQAccent : const Color(0xFF94A3B8),
                size: 28,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        subtitle!,
                        style: const TextStyle(
                          color: Color(0xFF64748B),
                          height: 1.35,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (selected)
                Icon(Icons.check_circle_rounded, color: clinicQAccent),
            ],
          ),
        ),
      ),
    );
  }
}

class _SegmentedChoices<T> extends StatelessWidget {
  final List<T> values;
  final List<String> labels;
  final T selected;
  final ValueChanged<T> onChanged;

  const _SegmentedChoices({
    required this.values,
    required this.labels,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (int i = 0; i < values.length; i++) ...[
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => onChanged(values[i]),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 6,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: selected == values[i]
                      ? clinicQAccent
                      : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: selected == values[i]
                        ? clinicQAccent
                        : const Color(0xFFE2E8F0),
                  ),
                ),
                child: Text(
                  labels[i],
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: selected == values[i]
                        ? Colors.white
                        : const Color(0xFF334155),
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
          if (i != values.length - 1) const SizedBox(width: 10),
        ],
      ],
    );
  }
}
