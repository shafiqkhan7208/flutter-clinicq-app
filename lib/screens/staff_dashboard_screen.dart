import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../app_strings.dart';
import '../clinic_helpers.dart';
import 'doctor_management_screen.dart';
import 'home_screen.dart';
import 'public_display_screen.dart';
import 'qr_scan_screen.dart';
import 'reports_screen.dart';
import 'settings_screen.dart';
import 'staff_management_screen.dart';

// Phase 7: teenon roles ke bilkul alag dashboards.
// Receptionist = Token Desk (token dena, queue dekhna, No Show, Re-queue).
// Doctor = My Queue (sirf apni queue, Call Next, Complete, apni halat).
// Admin = sirf management (Manage Doctors, Reports, Public Display).
// Queue ka asal kaam ek hi shared widget (_QueueSection) karta hai,
// role ke flags se buttons on/off hote hain, taaki code do jagah na bane.

class StaffDashboardScreen extends StatelessWidget {
  final String name;
  final String role;

  /// Login karne wale staff ki uid. Doctor profile link karne ke kaam aati hai.
  final String uid;

  /// Doctor role ke liye: staff doc mein pehle se saved doctorId, agar hai.
  final String doctorId;

  const StaffDashboardScreen({
    super.key,
    required this.name,
    required this.role,
    this.uid = '',
    this.doctorId = '',
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: clinicQUrdu,
      builder: (context, urdu, _) {
        final s = AppStrings(urdu);
        final isDoctor = role == 'Doctor';
        final isAdmin = role == 'Admin';

        final title = isAdmin
            ? s.adminPanel
            : isDoctor
                ? s.myQueue
                : s.tokenDesk;
        final subtitle = isAdmin
            ? s.adminPanelSubtitle
            : isDoctor
                ? s.myQueueSubtitle
                : s.tokenDeskSubtitle;
        final icon = isAdmin
            ? Icons.admin_panel_settings_rounded
            : isDoctor
                ? Icons.medical_services_rounded
                : Icons.confirmation_number_rounded;
        final colors = isAdmin
            ? const <Color>[Color(0xFF1E293B), Color(0xFFB45309)]
            : isDoctor
                ? const <Color>[Color(0xFF4C1D95), Color(0xFF7C3AED)]
                : const <Color>[Color(0xFF063B4D), Color(0xFF0E7C86)];

        return Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            automaticallyImplyLeading: false,
            title: Text(title),
            actions: [
              IconButton(
                tooltip: s.settings,
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const SettingsScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.settings_rounded),
              ),
            ],
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(22, 20, 22, 28),
              children: [
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: colors),
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(icon, color: Colors.white, size: 42),
                      const SizedBox(height: 14),
                      Text(
                        title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          color: Color(0xFFE2E8F0),
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        name.isEmpty ? s.welcomeBack : name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        '${s.signedInAs} ${s.roleName(role)}',
                        style: const TextStyle(
                          color: Color(0xFFE2E8F0),
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                if (isAdmin)
                  _AdminHome(s: s)
                else if (isDoctor)
                  _DoctorHome(s: s, uid: uid, initialDoctorId: doctorId)
                else
                  _QueueSection(
                    s: s,
                    fixedDoctorId: null,
                    canIssue: true,
                    canCallNext: false,
                    canNoShow: true,
                    canRequeue: true,
                  ),
                const SizedBox(height: 22),
                SizedBox(
                  height: 54,
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      await FirebaseAuth.instance.signOut();
                      // Staff ke baad mareez wali gumnam pehchan wapas.
                      try {
                        await FirebaseAuth.instance.signInAnonymously();
                      } catch (_) {}
                      if (!context.mounted) return;
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(builder: (_) => const HomeScreen()),
                        (route) => false,
                      );
                    },
                    icon: const Icon(Icons.logout_rounded),
                    label: Text(s.signOut),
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

// ---------------------------------------------------------------------------
// Chhote shared hisse
// ---------------------------------------------------------------------------

String _dutyLabel(AppStrings s, DoctorDuty duty) {
  switch (duty) {
    case DoctorDuty.available:
      return s.available;
    case DoctorDuty.brk:
      return s.onBreak;
    case DoctorDuty.leave:
      return s.onLeave;
    case DoctorDuty.off:
      return s.offDuty;
  }
}

Color _dutyColor(DoctorDuty duty) {
  switch (duty) {
    case DoctorDuty.available:
      return const Color(0xFF15803D);
    case DoctorDuty.brk:
      return const Color(0xFFEA580C);
    case DoctorDuty.leave:
      return const Color(0xFF7C3AED);
    case DoctorDuty.off:
      return const Color(0xFF64748B);
  }
}

Widget _statBox(String label, String value, IconData icon, Color color) {
  return Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFF64748B), fontSize: 12),
          ),
        ],
      ),
    ),
  );
}

Widget _infoNote(String text, IconData icon) {
  return Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: const Color(0xFFF1F5F9),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: const Color(0xFFE2E8F0)),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: const Color(0xFF475569), size: 22),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(color: Color(0xFF475569), height: 1.45),
          ),
        ),
      ],
    ),
  );
}

int _queueCompare(
  QueryDocumentSnapshot<Map<String, dynamic>> a,
  QueryDocumentSnapshot<Map<String, dynamic>> b,
) {
  final ad = a.data();
  final bd = b.data();
  final ae = ad['isEmergency'] == true;
  final be = bd['isEmergency'] == true;
  if (ae != be) return ae ? -1 : 1;
  final an = (ad['tokenNo'] as num?)?.toInt() ?? 0;
  final bn = (bd['tokenNo'] as num?)?.toInt() ?? 0;
  return an.compareTo(bn);
}

// ---------------------------------------------------------------------------
// Admin: sirf management. Yahan queue, Call Next ya token bilkul nahi hai.
// ---------------------------------------------------------------------------

class _AdminHome extends StatelessWidget {
  final AppStrings s;
  const _AdminHome({required this.s});

  Widget _bigCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required Widget screen,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => screen),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: color,
              child: Icon(icon, color: Colors.white, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: Color(0xFF64748B),
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: Color(0xFF94A3B8),
              size: 30,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          s.clinicSummary,
          style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 12),
        StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance.collection('doctors').snapshots(),
          builder: (context, doctorSnapshot) {
            final List<QueryDocumentSnapshot<Map<String, dynamic>>> doctors =
                doctorSnapshot.data?.docs ??
                    <QueryDocumentSnapshot<Map<String, dynamic>>>[];
            var availableNow = 0;
            for (final doctor in doctors) {
              if (clinicQDoctorAvailable(doctor.data())) availableNow++;
            }
            return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('tokens')
                  .where('dateKey', isEqualTo: clinicQDateKey())
                  .snapshots(),
              builder: (context, tokenSnapshot) {
                final List<QueryDocumentSnapshot<Map<String, dynamic>>> tokens =
                    tokenSnapshot.data?.docs ??
                        <QueryDocumentSnapshot<Map<String, dynamic>>>[];
                var waiting = 0;
                var completed = 0;
                for (final token in tokens) {
                  final status = token.data()['status'];
                  if (status == 'waiting') waiting++;
                  if (status == 'completed') completed++;
                }
                return Column(
                  children: [
                    Row(
                      children: [
                        _statBox(
                          s.totalDoctors,
                          '${doctors.length}',
                          Icons.medical_services_rounded,
                          const Color(0xFF1E293B),
                        ),
                        const SizedBox(width: 10),
                        _statBox(
                          s.availableNow,
                          '$availableNow',
                          Icons.check_circle_rounded,
                          const Color(0xFF15803D),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        _statBox(
                          s.waitingToday,
                          '$waiting',
                          Icons.queue_rounded,
                          const Color(0xFFEA580C),
                        ),
                        const SizedBox(width: 10),
                        _statBox(
                          s.completedToday,
                          '$completed',
                          Icons.done_all_rounded,
                          const Color(0xFF0E7C86),
                        ),
                      ],
                    ),
                  ],
                );
              },
            );
          },
        ),
        const SizedBox(height: 22),
        _bigCard(
          context,
          icon: Icons.medical_services_rounded,
          title: s.manageDoctors,
          subtitle: s.manageDoctorsSubtitle,
          color: const Color(0xFF1E293B),
          screen: const DoctorManagementScreen(),
        ),
        const SizedBox(height: 14),
        _bigCard(
          context,
          icon: Icons.groups_rounded,
          title: s.manageStaff,
          subtitle: s.manageStaffSubtitle,
          color: const Color(0xFF7C3AED),
          screen: const StaffManagementScreen(),
        ),
        const SizedBox(height: 14),
        _bigCard(
          context,
          icon: Icons.bar_chart_rounded,
          title: s.reports,
          subtitle: s.reportsSubtitle,
          color: const Color(0xFFB45309),
          screen: const ReportsScreen(),
        ),
        const SizedBox(height: 14),
        _bigCard(
          context,
          icon: Icons.monitor_rounded,
          title: s.publicDisplay,
          subtitle: s.publicDisplaySubtitle,
          color: const Color(0xFF0E7C86),
          screen: const PublicDisplayScreen(),
        ),
        const SizedBox(height: 18),
        _infoNote(s.adminNoQueueNote, Icons.info_outline_rounded),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Doctor: sirf apni queue. Pehli dafa apna doctor profile select karta hai,
// jo staff doc mein doctorId ke naam se save ho jata hai.
// ---------------------------------------------------------------------------

class _DoctorHome extends StatefulWidget {
  final AppStrings s;
  final String uid;
  final String initialDoctorId;
  const _DoctorHome({
    required this.s,
    required this.uid,
    required this.initialDoctorId,
  });
  @override
  State<_DoctorHome> createState() => _DoctorHomeState();
}

class _DoctorHomeState extends State<_DoctorHome> {
  late String _doctorId;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _doctorId = widget.initialDoctorId;
  }

  void _message(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _linkProfile(String doctorId) async {
    if (_busy) return;
    final uid = widget.uid.isNotEmpty
        ? widget.uid
        : (FirebaseAuth.instance.currentUser?.uid ?? '');
    if (uid.isEmpty) {
      _message(widget.s.somethingWrong);
      return;
    }
    setState(() => _busy = true);
    try {
      await FirebaseFirestore.instance
          .collection('staff')
          .doc(uid)
          .update(<String, dynamic>{'doctorId': doctorId});
      if (!mounted) return;
      setState(() => _doctorId = doctorId);
      _message(widget.s.doctorProfileSaved);
    } catch (_) {
      _message(widget.s.somethingWrong);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _setMyStatus(Map<String, dynamic> fields) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      // Doctor sirf apni halat badalta hai: dutyStatus, isAvailable,
      // breakUntil. leaveUntil ko haath nahi lagata, chutti admin ka kaam hai.
      await FirebaseFirestore.instance
          .collection('doctors')
          .doc(_doctorId)
          .update(fields);
      _message(widget.s.statusUpdated);
    } catch (_) {
      _message(widget.s.somethingWrong);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _chooseBreak() async {
    final s = widget.s;
    final minutes = await showModalBottomSheet<int>(
      context: context,
      builder: (sheetContext) {
        final options = <int>[15, 30, 45, 60];
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 20, 22, 26),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.breakFor,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final option in options)
                      ChoiceChip(
                        label: Text(
                          option == 60
                              ? s.oneHour
                              : '$option ${s.minutesShort}',
                        ),
                        selected: false,
                        onSelected: (_) =>
                            Navigator.of(sheetContext).pop(option),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
    if (minutes == null || !mounted) return;
    final backAt = DateTime.now().add(Duration(minutes: minutes));
    await _setMyStatus(<String, dynamic>{
      'dutyStatus': 'break',
      'isAvailable': false,
      'breakUntil': Timestamp.fromDate(backAt),
    });
  }

  Widget _profilePicker() {
    final s = widget.s;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          s.selectDoctorProfile,
          style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 8),
        Text(
          s.selectDoctorProfileSubtitle,
          style: const TextStyle(color: Color(0xFF64748B), height: 1.45),
        ),
        const SizedBox(height: 16),
        StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance.collection('doctors').snapshots(),
          builder: (context, snapshot) {
            final List<QueryDocumentSnapshot<Map<String, dynamic>>> doctors =
                snapshot.data?.docs ??
                    <QueryDocumentSnapshot<Map<String, dynamic>>>[];
            if (doctors.isEmpty) {
              return _infoNote(s.noDoctors, Icons.info_outline_rounded);
            }
            return Column(
              children: [
                for (final doctor in doctors) ...[
                  InkWell(
                    borderRadius: BorderRadius.circular(22),
                    onTap: _busy ? null : () => _linkProfile(doctor.id),
                    child: Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Row(
                        children: [
                          const CircleAvatar(
                            radius: 26,
                            backgroundColor: Color(0xFF7C3AED),
                            child: Icon(
                              Icons.medical_services_rounded,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${doctor.data()['name'] ?? ''}',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                Text(
                                  '${doctor.data()['specialization'] ?? ''} • ${s.room} ${doctor.data()['room'] ?? ''}',
                                  style: const TextStyle(
                                    color: Color(0xFF64748B),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right_rounded,
                            color: Color(0xFF94A3B8),
                            size: 30,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _statusCard(Map<String, dynamic> doctor) {
    final s = widget.s;
    final duty = clinicQEffectiveDuty(doctor);
    final onLeave = duty == DoctorDuty.leave;
    final timing = clinicQTodayTiming(doctor);
    final breakReturn = clinicQBreakReturn(doctor);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${doctor['name'] ?? ''}',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      '${doctor['specialization'] ?? ''} • ${s.room} ${doctor['room'] ?? ''}',
                      style: const TextStyle(color: Color(0xFF64748B)),
                    ),
                    if (timing.isNotEmpty)
                      Text(
                        '${s.todayTiming}: $timing',
                        style: const TextStyle(color: Color(0xFF64748B)),
                      ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: _dutyColor(duty).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  _dutyLabel(s, duty),
                  style: TextStyle(
                    color: _dutyColor(duty),
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          if (duty == DoctorDuty.brk && breakReturn != null) ...[
            const SizedBox(height: 10),
            Text(
              '${s.backAt} ${clinicQFormatDateTime(breakReturn)}',
              style: const TextStyle(
                color: Color(0xFFEA580C),
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
          const SizedBox(height: 16),
          Text(
            s.myStatus,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 10),
          if (onLeave)
            _infoNote(s.leaveAdminOnly, Icons.event_busy_rounded)
          else
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF15803D),
                  ),
                  onPressed: _busy
                      ? null
                      : () => _setMyStatus(<String, dynamic>{
                            'dutyStatus': 'available',
                            'isAvailable': true,
                            'breakUntil': FieldValue.delete(),
                          }),
                  icon: const Icon(Icons.check_circle_rounded),
                  label: Text(s.markAvailable),
                ),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFEA580C),
                  ),
                  onPressed: _busy ? null : _chooseBreak,
                  icon: const Icon(Icons.coffee_rounded),
                  label: Text(s.takeBreak),
                ),
                OutlinedButton.icon(
                  onPressed: _busy
                      ? null
                      : () => _setMyStatus(<String, dynamic>{
                            'dutyStatus': 'off',
                            'isAvailable': false,
                            'breakUntil': FieldValue.delete(),
                          }),
                  icon: const Icon(Icons.power_settings_new_rounded),
                  label: Text(s.goOffDuty),
                ),
              ],
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.s;
    if (_doctorId.isEmpty) return _profilePicker();
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('doctors')
          .doc(_doctorId)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        final doc = snapshot.data!;
        if (!doc.exists) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _infoNote(s.doctorProfileMissing, Icons.info_outline_rounded),
              const SizedBox(height: 14),
              SizedBox(
                height: 52,
                child: FilledButton.icon(
                  onPressed: () => setState(() => _doctorId = ''),
                  icon: const Icon(Icons.medical_services_rounded),
                  label: Text(s.selectAgain),
                ),
              ),
            ],
          );
        }
        final doctor = doc.data() ?? <String, dynamic>{};
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _statusCard(doctor),
            const SizedBox(height: 18),
            _QueueSection(
              s: s,
              fixedDoctorId: _doctorId,
              canIssue: false,
              canCallNext: true,
              canNoShow: true,
              canRequeue: false,
            ),
            const SizedBox(height: 16),
            _infoNote(s.tokensReceptionistJob, Icons.info_outline_rounded),
          ],
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Shared queue. Receptionist ke liye saare doctors ka selector, doctor ke
// liye fixed apni queue. Buttons flags se aate hain.
// ---------------------------------------------------------------------------

class _QueueSection extends StatefulWidget {
  final AppStrings s;

  /// Doctor ke liye uski apni doctorId. Receptionist ke liye null,
  /// phir selector se doctor choose hota hai.
  final String? fixedDoctorId;
  final bool canIssue;
  final bool canCallNext;
  final bool canNoShow;
  final bool canRequeue;

  const _QueueSection({
    required this.s,
    required this.fixedDoctorId,
    required this.canIssue,
    required this.canCallNext,
    required this.canNoShow,
    required this.canRequeue,
  });

  @override
  State<_QueueSection> createState() => _QueueSectionState();
}

class _QueueSectionState extends State<_QueueSection> {
  String? _doctorId;
  bool _busy = false;

  void _message(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _finishCurrent(
    QueryDocumentSnapshot<Map<String, dynamic>>? current,
    String status,
  ) async {
    if (current == null) return;
    final db = FirebaseFirestore.instance;
    final batch = db.batch();
    batch.update(current.reference, <String, dynamic>{
      'status': status,
      if (status == 'completed') 'servedAt': FieldValue.serverTimestamp(),
      if (status == 'no_show') 'noShowAt': FieldValue.serverTimestamp(),
    });
    batch.set(db.collection('visits').doc(), <String, dynamic>{
      'tokenId': current.id,
      'doctorId': current.data()['doctorId'] ?? '',
      'dateKey': current.data()['dateKey'] ?? clinicQDateKey(),
      'calledAt': current.data()['calledAt'],
      'servedAt':
          status == 'completed' ? FieldValue.serverTimestamp() : null,
      'noShow': status == 'no_show',
      'createdAt': FieldValue.serverTimestamp(),
    });
    await batch.commit();
  }

  Future<void> _callToken(
    QueryDocumentSnapshot<Map<String, dynamic>> token,
  ) async {
    final data = token.data();
    final db = FirebaseFirestore.instance;
    final batch = db.batch();
    batch.update(token.reference, <String, dynamic>{
      'status': 'called',
      'calledAt': FieldValue.serverTimestamp(),
      'calledBy': FirebaseAuth.instance.currentUser?.uid ?? '',
    });
    batch.set(
      db.collection('queue_state').doc('${data['doctorId']}_${data['dateKey']}'),
      <String, dynamic>{
        'doctorId': data['doctorId'],
        'dateKey': data['dateKey'],
        'currentServingNo': (data['tokenNo'] as num?)?.toInt() ?? 0,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
    await batch.commit();
  }

  Future<void> _callNext(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> waiting,
    QueryDocumentSnapshot<Map<String, dynamic>>? current,
  ) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await _finishCurrent(current, 'completed');
      if (waiting.isNotEmpty) {
        await _callToken(waiting.first);
        _message(widget.s.tokenCalled);
      } else if (current != null) {
        _message(widget.s.visitCompleted);
      }
    } catch (_) {
      _message(widget.s.somethingWrong);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _setStatus(
    QueryDocumentSnapshot<Map<String, dynamic>> token,
    String status,
  ) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await _finishCurrent(token, status);
      _message(
        status == 'completed'
            ? widget.s.visitCompleted
            : widget.s.markedNoShow,
      );
    } catch (_) {
      _message(widget.s.somethingWrong);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _requeue(
    QueryDocumentSnapshot<Map<String, dynamic>> token,
  ) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final db = FirebaseFirestore.instance;
      final data = token.data();
      final queueRef = db
          .collection('queue_state')
          .doc('${data['doctorId']}_${data['dateKey']}');
      await db.runTransaction((transaction) async {
        final snap = await transaction.get(queueRef);
        final q = snap.data() ?? <String, dynamic>{};
        final next = ((q['lastTokenNo'] as num?)?.toInt() ?? 0) + 1;
        transaction.set(
          queueRef,
          <String, dynamic>{
            'doctorId': data['doctorId'],
            'dateKey': data['dateKey'],
            'lastTokenNo': next,
            'currentServingNo': (q['currentServingNo'] as num?)?.toInt() ?? 0,
            'updatedAt': FieldValue.serverTimestamp(),
          },
          SetOptions(merge: true),
        );
        transaction.update(token.reference, <String, dynamic>{
          'tokenNo': next,
          'status': 'waiting',
          'requeuedAt': FieldValue.serverTimestamp(),
        });
      });
      _message(widget.s.requeued);
    } catch (_) {
      _message(widget.s.somethingWrong);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _issueToken(
    String doctorId,
    Map<String, dynamic> doctor,
    bool emergency,
  ) async {
    final s = widget.s;
    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    final reasonController = TextEditingController();
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(emergency ? s.emergencyToken : s.walkInToken),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(labelText: s.patientName),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(labelText: s.phoneNumber),
              ),
              if (emergency) ...[
                const SizedBox(height: 12),
                TextField(
                  controller: reasonController,
                  decoration: InputDecoration(labelText: s.emergencyReason),
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(s.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(s.issueToken),
          ),
        ],
      ),
    );
    if (saved != true) return;
    final name = nameController.text.trim();
    final phone = phoneController.text.trim().replaceAll(' ', '');
    if (name.isEmpty || phone.length < 10) {
      _message(s.enterNamePhone);
      return;
    }
    setState(() => _busy = true);
    try {
      final db = FirebaseFirestore.instance;
      final dateKey = clinicQDateKey();
      final queueRef = db.collection('queue_state').doc('${doctorId}_$dateKey');
      final tokenRef = db.collection('tokens').doc();
      final patientRef = db.collection('patients').doc();
      await db.runTransaction((transaction) async {
        final snap = await transaction.get(queueRef);
        final q = snap.data() ?? <String, dynamic>{};
        final next = ((q['lastTokenNo'] as num?)?.toInt() ?? 0) + 1;
        transaction.set(
          queueRef,
          <String, dynamic>{
            'doctorId': doctorId,
            'dateKey': dateKey,
            'lastTokenNo': next,
            'currentServingNo': (q['currentServingNo'] as num?)?.toInt() ?? 0,
            'updatedAt': FieldValue.serverTimestamp(),
          },
          SetOptions(merge: true),
        );
        transaction.set(patientRef, <String, dynamic>{
          'name': name,
          'phone': phone,
          'uid': '',
          'createdAt': FieldValue.serverTimestamp(),
        });
        transaction.set(tokenRef, <String, dynamic>{
          'tokenNo': next,
          'patientId': patientRef.id,
          'doctorId': doctorId,
          'doctorName': doctor['name'] ?? '',
          'specialization': doctor['specialization'] ?? '',
          'room': doctor['room'] ?? '',
          'tokensPerHour': (doctor['tokensPerHour'] as num?)?.toInt() ?? 10,
          'dateKey': dateKey,
          'status': 'waiting',
          'isEmergency': emergency,
          'source': emergency ? 'emergency' : 'walk_in',
          'issuedAt': FieldValue.serverTimestamp(),
          'issuedBy': FirebaseAuth.instance.currentUser?.uid ?? '',
        });
        transaction.set(
          db.collection('token_private').doc(tokenRef.id),
          <String, dynamic>{
            'patientName': name,
            'phone': phone,
            'patientUid': '',
            'createdAt': FieldValue.serverTimestamp(),
          },
        );
        if (emergency) {
          transaction.set(db.collection('emergency_flags').doc(),
              <String, dynamic>{
            'tokenId': tokenRef.id,
            'verifiedBy': FirebaseAuth.instance.currentUser?.uid ?? '',
            'reason': reasonController.text.trim(),
            'createdAt': FieldValue.serverTimestamp(),
          });
        }
      });
      _message(s.tokenCreated);
    } catch (_) {
      _message(s.somethingWrong);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _issueButtons(String doctorId, Map<String, dynamic> doctor) {
    final s = widget.s;
    return Column(
      children: [
        Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 58,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF0E7C86),
              ),
              onPressed: _busy ? null : () => _issueToken(doctorId, doctor, false),
              icon: const Icon(Icons.confirmation_number_rounded),
              label: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  s.walkInToken,
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: SizedBox(
            height: 58,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFDC2626),
              ),
              onPressed: _busy ? null : () => _issueToken(doctorId, doctor, true),
              icon: const Icon(Icons.emergency_rounded),
              label: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  s.emergencyToken,
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
              ),
            ),
          ),
        ),
        ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          height: 54,
          child: OutlinedButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const QrScanScreen(),
                ),
              );
            },
            icon: const Icon(Icons.qr_code_scanner_rounded),
            label: Text(
              s.scanQr,
              style: const TextStyle(fontWeight: FontWeight.w900),
            ),
          ),
        ),
      ],
    );
  }

  Widget _doctorStatusBanner(Map<String, dynamic> doctor) {
    final s = widget.s;
    final duty = clinicQEffectiveDuty(doctor);
    final timing = clinicQTodayTiming(doctor);
    final breakReturn = clinicQBreakReturn(doctor);
    final leaveReturn = clinicQLeaveReturnKey(doctor);
    var detail = '';
    if (duty == DoctorDuty.brk && breakReturn != null) {
      detail = '${s.backAt} ${clinicQFormatDateTime(breakReturn)}';
    } else if (duty == DoctorDuty.leave && leaveReturn.isNotEmpty) {
      detail = '${s.backOn} $leaveReturn';
    } else if (timing.isNotEmpty) {
      detail = '${s.todayTiming}: $timing';
    }
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _dutyColor(duty).withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _dutyColor(duty).withValues(alpha: 0.45)),
      ),
      child: Row(
        children: [
          Icon(Icons.circle, color: _dutyColor(duty), size: 14),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              detail.isEmpty
                  ? '${doctor['name'] ?? ''} • ${_dutyLabel(s, duty)}'
                  : '${doctor['name'] ?? ''} • ${_dutyLabel(s, duty)} • $detail',
              style: const TextStyle(fontWeight: FontWeight.w800, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tokensView(String doctorId) {
    final s = widget.s;
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('tokens')
          .where('doctorId', isEqualTo: doctorId)
          .where('dateKey', isEqualTo: clinicQDateKey())
          .snapshots(),
      builder: (context, snapshot) {
        final List<QueryDocumentSnapshot<Map<String, dynamic>>> docs =
            snapshot.data?.docs ??
                <QueryDocumentSnapshot<Map<String, dynamic>>>[];
        final List<QueryDocumentSnapshot<Map<String, dynamic>>> waiting =
            docs.where((d) => d.data()['status'] == 'waiting').toList()
              ..sort(_queueCompare);
        final List<QueryDocumentSnapshot<Map<String, dynamic>>> called =
            docs.where((d) => d.data()['status'] == 'called').toList()
              ..sort(_queueCompare);
        final List<QueryDocumentSnapshot<Map<String, dynamic>>> missed =
            docs.where((d) => d.data()['status'] == 'no_show').toList()
              ..sort(_queueCompare);
        final done =
            docs.where((d) => d.data()['status'] == 'completed').length;
        final QueryDocumentSnapshot<Map<String, dynamic>>? current =
            called.isEmpty ? null : called.first;

        // Naam/number private jagah se aata hai, sirf staff parh sakta hai.
        return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance
              .collection('token_private')
              .snapshots(),
          builder: (context, privateSnapshot) {
            final privates = <String, Map<String, dynamic>>{};
            for (final doc in privateSnapshot.data?.docs ??
                <QueryDocumentSnapshot<Map<String, dynamic>>>[]) {
              privates[doc.id] = doc.data();
            }
            String privateName(
                String id, Map<String, dynamic> data) =>
                '${privates[id]?['patientName'] ?? data['patientName'] ?? ''}';
            String privatePhone(
                String id, Map<String, dynamic> data) =>
                '${privates[id]?['phone'] ?? data['phone'] ?? ''}';
            return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _statBox(
                  s.nowServing,
                  current == null ? '-' : '${current.data()['tokenNo']}',
                  Icons.campaign_rounded,
                  const Color(0xFF0E7C86),
                ),
                const SizedBox(width: 10),
                _statBox(
                  s.waitingCount,
                  '${waiting.length}',
                  Icons.queue_rounded,
                  const Color(0xFFEA580C),
                ),
                const SizedBox(width: 10),
                _statBox(
                  s.doneToday,
                  '$done',
                  Icons.check_circle_rounded,
                  const Color(0xFF15803D),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (current != null) ...[
              Text(
                s.currentPatient,
                style:
                    const TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: <Color>[Color(0xFF063B4D), Color(0xFF0E7C86)],
                  ),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  children: [
                    Text(
                      '${current.data()['tokenNo']}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 44,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            privateName(current.id, current.data()),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            privatePhone(current.id, current.data()),
                            style:
                                const TextStyle(color: Color(0xFFD8F3F1)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              if (widget.canCallNext)
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 52,
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFF15803D),
                          ),
                          onPressed: _busy
                              ? null
                              : () => _setStatus(current, 'completed'),
                          icon: const Icon(Icons.check_rounded),
                          label: Text(s.complete),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: SizedBox(
                        height: 52,
                        child: OutlinedButton.icon(
                          onPressed: _busy
                              ? null
                              : () => _setStatus(current, 'no_show'),
                          icon: const Icon(Icons.person_off_rounded),
                          label: Text(s.markNoShow),
                        ),
                      ),
                    ),
                  ],
                )
              else if (widget.canNoShow)
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: OutlinedButton.icon(
                    onPressed:
                        _busy ? null : () => _setStatus(current, 'no_show'),
                    icon: const Icon(Icons.person_off_rounded),
                    label: Text(s.markNoShow),
                  ),
                ),
              const SizedBox(height: 14),
            ],
            if (widget.canCallNext) ...[
              SizedBox(
                width: double.infinity,
                height: 62,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF7C3AED),
                  ),
                  onPressed: _busy || (waiting.isEmpty && current == null)
                      ? null
                      : () => _callNext(waiting, current),
                  icon: _busy
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 3,
                          ),
                        )
                      : const Icon(Icons.skip_next_rounded, size: 28),
                  label: Text(
                    s.callNext,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
            Text(
              s.todayQueue,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 12),
            if (waiting.isEmpty)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Text(s.queueEmpty, style: const TextStyle(height: 1.45)),
              )
            else
              for (final token in waiting) ...[
                Builder(
                  builder: (context) {
                    final data = token.data();
                    final emergency = data['isEmergency'] == true;
                    return Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: emergency
                            ? const Color(0xFFFEF2F2)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: emergency
                              ? const Color(0xFFDC2626)
                              : const Color(0xFFE2E8F0),
                          width: emergency ? 2 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 27,
                            backgroundColor: emergency
                                ? const Color(0xFFDC2626)
                                : const Color(0xFF0E7C86),
                            child: Text(
                              '${data['tokenNo']}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  privateName(token.id, data),
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  emergency
                                      ? '${s.emergency} • ${privatePhone(token.id, data)}'
                                      : privatePhone(token.id, data),
                                  style: TextStyle(
                                    color: emergency
                                        ? const Color(0xFFDC2626)
                                        : const Color(0xFF64748B),
                                    fontWeight: emergency
                                        ? FontWeight.w800
                                        : FontWeight.normal,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (widget.canNoShow)
                            IconButton(
                              tooltip: s.markNoShow,
                              onPressed: _busy
                                  ? null
                                  : () => _setStatus(token, 'no_show'),
                              icon: const Icon(Icons.person_off_rounded),
                            ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 10),
              ],
            if (widget.canRequeue && missed.isNotEmpty) ...[
              const SizedBox(height: 14),
              Text(
                s.missedPatients,
                style:
                    const TextStyle(fontSize: 19, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 10),
              for (final token in missed) ...[
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF7ED),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFFDBA74)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${token.data()['tokenNo']} • ${privateName(token.id, token.data())}',
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: _busy ? null : () => _requeue(token),
                        icon: const Icon(Icons.replay_rounded),
                        label: Text(s.requeue),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ],
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.s;
    final fixedId = widget.fixedDoctorId;
    if (fixedId != null) {
      // Doctor: koi selector nahi, sirf apni queue.
      return _tokensView(fixedId);
    }

    // Receptionist: saare doctors ka selector, har chip par halat bhi.
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance.collection('doctors').snapshots(),
      builder: (context, doctorSnapshot) {
        final List<QueryDocumentSnapshot<Map<String, dynamic>>> doctors =
            doctorSnapshot.data?.docs ??
                <QueryDocumentSnapshot<Map<String, dynamic>>>[];
        if (doctors.isEmpty) {
          return _infoNote(s.noDoctors, Icons.info_outline_rounded);
        }
        _doctorId ??= doctors.first.id;
        var selectedDoctor = doctors.first;
        for (final doctor in doctors) {
          if (doctor.id == _doctorId) {
            selectedDoctor = doctor;
            break;
          }
        }
        _doctorId = selectedDoctor.id;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              s.chooseDoctor,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final doc in doctors) ...[
                    ChoiceChip(
                      avatar: Icon(
                        Icons.circle,
                        size: 12,
                        color: _dutyColor(clinicQEffectiveDuty(doc.data())),
                      ),
                      label: Text(
                        '${doc.data()['name'] ?? ''} • ${s.room} ${doc.data()['room'] ?? ''} • ${_dutyLabel(s, clinicQEffectiveDuty(doc.data()))}',
                      ),
                      selected: _doctorId == doc.id,
                      onSelected: (_) => setState(() => _doctorId = doc.id),
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),
            _doctorStatusBanner(selectedDoctor.data()),
            if (widget.canIssue) ...[
              const SizedBox(height: 16),
              _issueButtons(selectedDoctor.id, selectedDoctor.data()),
            ],
            const SizedBox(height: 18),
            _tokensView(selectedDoctor.id),
            const SizedBox(height: 16),
            _infoNote(s.callNextDoctorJob, Icons.info_outline_rounded),
          ],
        );
      },
    );
  }
}
