import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../app_strings.dart';
import '../clinic_helpers.dart';

// Admin report: aaj ya kal ke tokens ka khulasa.
// Average wait issuedAt se calledAt tak ginna jata hai.
class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  int _daysAgo = 0;

  DateTime get _selectedDate =>
      DateTime.now().subtract(Duration(days: _daysAgo));

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: clinicQUrdu,
      builder: (context, urdu, _) {
        final s = AppStrings(urdu);
        final dateKey = clinicQDateKey(_selectedDate);

        return Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            title: Text(s.reports),
          ),
          body: SafeArea(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('tokens')
                  .where('dateKey', isEqualTo: dateKey)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: Text(
                        s.somethingWrong,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }

                final docs = snapshot.data?.docs ??
                    <QueryDocumentSnapshot<Map<String, dynamic>>>[];
                final report = _ReportData.fromDocs(docs);

                return ListView(
                  padding: const EdgeInsets.fromLTRB(22, 12, 22, 30),
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: ChoiceChip(
                            label: Center(child: Text(s.today)),
                            selected: _daysAgo == 0,
                            onSelected: (_) =>
                                setState(() => _daysAgo = 0),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ChoiceChip(
                            label: Center(child: Text(s.yesterday)),
                            selected: _daysAgo == 1,
                            onSelected: (_) =>
                                setState(() => _daysAgo = 1),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF063B4D), Color(0xFF0E7C86)],
                        ),
                        borderRadius: BorderRadius.circular(28),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.bar_chart_rounded,
                            color: Colors.white,
                            size: 44,
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${report.total}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 42,
                                    height: 1,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  s.totalPatients,
                                  style: const TextStyle(
                                    color: Color(0xFFD8F3F1),
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            dateKey,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 1.18,
                      children: [
                        _ReportCard(
                          icon: Icons.check_circle_rounded,
                          color: const Color(0xFF16A34A),
                          value: '${report.completed}',
                          label: s.completed,
                        ),
                        _ReportCard(
                          icon: Icons.hourglass_top_rounded,
                          color: const Color(0xFF2563EB),
                          value: '${report.waiting}',
                          label: s.waiting,
                        ),
                        _ReportCard(
                          icon: Icons.campaign_rounded,
                          color: const Color(0xFF0E7C86),
                          value: '${report.called}',
                          label: s.called,
                        ),
                        _ReportCard(
                          icon: Icons.person_off_rounded,
                          color: const Color(0xFFD97706),
                          value: '${report.noShow}',
                          label: s.noShow,
                        ),
                        _ReportCard(
                          icon: Icons.emergency_rounded,
                          color: const Color(0xFFDC2626),
                          value: '${report.emergency}',
                          label: s.emergency,
                        ),
                        _ReportCard(
                          icon: Icons.cancel_rounded,
                          color: const Color(0xFF64748B),
                          value: '${report.cancelled}',
                          label: s.cancelled,
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    _WideReportCard(
                      icon: Icons.timer_rounded,
                      title: s.averageWait,
                      value: report.averageWaitMinutes == null
                          ? '—'
                          : '${report.averageWaitMinutes} ${s.minutes}',
                      subtitle: s.averageWaitHint,
                    ),
                    const SizedBox(height: 12),
                    _WideReportCard(
                      icon: Icons.trending_up_rounded,
                      title: s.peakHour,
                      value: report.peakHourLabel(s),
                      subtitle: s.peakHourHint,
                    ),
                    const SizedBox(height: 12),
                    _WideReportCard(
                      icon: Icons.confirmation_number_rounded,
                      title: s.tokenSources,
                      value:
                          '${s.walkInToken}: ${report.walkIn}  •  ${s.remoteToken}: ${report.remote}',
                      subtitle: s.tokenSourcesHint,
                    ),
                    const SizedBox(height: 26),
                    Text(
                      s.doctorReport,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (report.doctors.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: const Color(0xFFE2E8F0),
                          ),
                        ),
                        child: Text(s.noReportData),
                      )
                    else
                      for (final doctor in report.doctors) ...[
                        _DoctorReportCard(s: s, doctor: doctor),
                        const SizedBox(height: 12),
                      ],
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }
}

class _ReportData {
  final int total;
  final int completed;
  final int waiting;
  final int called;
  final int noShow;
  final int cancelled;
  final int emergency;
  final int walkIn;
  final int remote;
  final int? averageWaitMinutes;
  final int? peakHour;
  final int peakHourCount;
  final List<_DoctorReport> doctors;

  const _ReportData({
    required this.total,
    required this.completed,
    required this.waiting,
    required this.called,
    required this.noShow,
    required this.cancelled,
    required this.emergency,
    required this.walkIn,
    required this.remote,
    required this.averageWaitMinutes,
    required this.peakHour,
    required this.peakHourCount,
    required this.doctors,
  });

  factory _ReportData.fromDocs(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    var completed = 0;
    var waiting = 0;
    var called = 0;
    var noShow = 0;
    var cancelled = 0;
    var emergency = 0;
    var walkIn = 0;
    var remote = 0;

    var waitTotalMinutes = 0.0;
    var waitCount = 0;
    final hourCounts = <int, int>{};
    final doctorMap = <String, _DoctorReport>{};

    for (final doc in docs) {
      final data = doc.data();
      final status = '${data['status'] ?? ''}';
      final source = '${data['source'] ?? ''}';

      if (status == 'completed') completed++;
      if (status == 'waiting') waiting++;
      if (status == 'called') called++;
      if (status == 'no_show') noShow++;
      if (status == 'cancelled') cancelled++;
      if (data['isEmergency'] == true) emergency++;
      if (source == 'walk_in') walkIn++;
      if (source == 'remote') remote++;

      final issuedAt = data['issuedAt'];
      final calledAt = data['calledAt'];
      if (issuedAt is Timestamp) {
        final issued = issuedAt.toDate();
        hourCounts[issued.hour] = (hourCounts[issued.hour] ?? 0) + 1;

        if (calledAt is Timestamp) {
          final difference = calledAt.toDate().difference(issued);
          if (!difference.isNegative) {
            waitTotalMinutes += difference.inSeconds / 60;
            waitCount++;
          }
        }
      }

      final doctorId = '${data['doctorId'] ?? 'unknown'}';
      final doctor = doctorMap.putIfAbsent(
        doctorId,
        () => _DoctorReport(
          name: '${data['doctorName'] ?? ''}',
          room: '${data['room'] ?? ''}',
        ),
      );
      doctor.total++;
      if (status == 'completed') doctor.completed++;
      if (status == 'waiting') doctor.waiting++;
      if (status == 'no_show') doctor.noShow++;
      if (data['isEmergency'] == true) doctor.emergency++;
    }

    int? peakHour;
    var peakHourCount = 0;
    for (final entry in hourCounts.entries) {
      if (entry.value > peakHourCount) {
        peakHour = entry.key;
        peakHourCount = entry.value;
      }
    }

    final doctors = doctorMap.values.toList()
      ..sort((a, b) => b.total.compareTo(a.total));

    return _ReportData(
      total: docs.length,
      completed: completed,
      waiting: waiting,
      called: called,
      noShow: noShow,
      cancelled: cancelled,
      emergency: emergency,
      walkIn: walkIn,
      remote: remote,
      averageWaitMinutes:
          waitCount == 0 ? null : (waitTotalMinutes / waitCount).round(),
      peakHour: peakHour,
      peakHourCount: peakHourCount,
      doctors: doctors,
    );
  }

  String peakHourLabel(AppStrings s) {
    if (peakHour == null) return '—';
    final start = _hourLabel(peakHour!);
    final end = _hourLabel((peakHour! + 1) % 24);
    return '$start – $end • $peakHourCount ${s.tokens}';
  }

  String _hourLabel(int hour) {
    final suffix = hour >= 12 ? 'PM' : 'AM';
    var shownHour = hour % 12;
    if (shownHour == 0) shownHour = 12;
    return '$shownHour $suffix';
  }
}

class _DoctorReport {
  final String name;
  final String room;
  int total = 0;
  int completed = 0;
  int waiting = 0;
  int noShow = 0;
  int emergency = 0;

  _DoctorReport({required this.name, required this.room});
}

class _ReportCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String value;
  final String label;

  const _ReportCard({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 26),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 26,
              height: 1,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Color(0xFF64748B)),
          ),
        ],
      ),
    );
  }
}

class _WideReportCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final String subtitle;

  const _WideReportCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: const Color(0xFF0E7C86).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: const Color(0xFF0E7C86), size: 28),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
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
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DoctorReportCard extends StatelessWidget {
  final AppStrings s;
  final _DoctorReport doctor;

  const _DoctorReportCard({required this.s, required this.doctor});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  doctor.name,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${doctor.total} ${s.tokens}',
                  style: const TextStyle(
                    color: Color(0xFF1D4ED8),
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            '${s.room} ${doctor.room}',
            style: const TextStyle(color: Color(0xFF64748B)),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _MiniStat(label: s.completed, value: doctor.completed),
              _MiniStat(label: s.waiting, value: doctor.waiting),
              _MiniStat(label: s.noShow, value: doctor.noShow),
              _MiniStat(label: s.emergency, value: doctor.emergency),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final int value;

  const _MiniStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        '$label: $value',
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
    );
  }
}
