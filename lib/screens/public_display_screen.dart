import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../app_strings.dart';
import '../clinic_helpers.dart';

// Waiting hall wali bari screen.
// Yahan mareez ka naam nahi dikhaya jata, sirf token number dikhta hai.
// Har doctor ki halat (available / break / leave / off), aaj ka timing
// aur break ya chutti se wapas aane ka waqt bhi nazar aata hai.
class PublicDisplayScreen extends StatefulWidget {
  const PublicDisplayScreen({super.key});

  @override
  State<PublicDisplayScreen> createState() => _PublicDisplayScreenState();
}

class _PublicDisplayScreenState extends State<PublicDisplayScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  bool _availableOnly = false;
  Timer? _clockTimer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    // Har minute screen taza ho taaki break khatam hote hi
    // doctor khud available nazar aane lage.
    _clockTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  int _dutyRank(DoctorDuty duty) {
    switch (duty) {
      case DoctorDuty.available:
        return 0;
      case DoctorDuty.brk:
        return 1;
      case DoctorDuty.leave:
        return 2;
      case DoctorDuty.off:
        return 3;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: clinicQUrdu,
      builder: (context, urdu, _) {
        final s = AppStrings(urdu);
        final db = FirebaseFirestore.instance;

        return Scaffold(
          backgroundColor: const Color(0xFF063B4D),
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            foregroundColor: Colors.white,
            title: Text(s.publicDisplay),
            actions: [
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 16),
                child: Center(child: _LiveBadge(label: s.live)),
              ),
            ],
          ),
          body: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
                  child: Column(
                    children: [
                      TextField(
                        controller: _searchController,
                        onChanged: (value) =>
                            setState(() => _query = value.trim()),
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: s.searchDoctor,
                          hintStyle:
                              const TextStyle(color: Color(0xFF9FC6CC)),
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            color: Color(0xFF9FC6CC),
                          ),
                          filled: true,
                          fillColor: Colors.white.withValues(alpha: 0.10),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _FilterPill(
                              label: s.allDoctors,
                              selected: !_availableOnly,
                              onTap: () =>
                                  setState(() => _availableOnly = false),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _FilterPill(
                              label: s.availableOnly,
                              selected: _availableOnly,
                              onTap: () =>
                                  setState(() => _availableOnly = true),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: StreamBuilder<
                      QuerySnapshot<Map<String, dynamic>>>(
                    stream: db.collection('doctors').snapshots(),
                    builder: (context, doctorSnap) {
                      if (doctorSnap.connectionState ==
                          ConnectionState.waiting) {
                        return const Center(
                          child:
                              CircularProgressIndicator(color: Colors.white),
                        );
                      }
                      if (doctorSnap.hasError) {
                        return _DisplayMessage(text: s.somethingWrong);
                      }
                      final List<
                              QueryDocumentSnapshot<
                                  Map<String, dynamic>>> doctors =
                          doctorSnap.data?.docs ??
                              <QueryDocumentSnapshot<
                                  Map<String, dynamic>>>[];
                      if (doctors.isEmpty) {
                        return _DisplayMessage(text: s.noDoctors);
                      }

                      return StreamBuilder<
                          QuerySnapshot<Map<String, dynamic>>>(
                        stream: db
                            .collection('tokens')
                            .where('dateKey',
                                isEqualTo: clinicQDateKey(_now))
                            .snapshots(),
                        builder: (context, tokenSnap) {
                          if (tokenSnap.connectionState ==
                              ConnectionState.waiting) {
                            return const Center(
                              child: CircularProgressIndicator(
                                  color: Colors.white),
                            );
                          }
                          if (tokenSnap.hasError) {
                            return _DisplayMessage(text: s.somethingWrong);
                          }
                          final List<
                                  QueryDocumentSnapshot<
                                      Map<String, dynamic>>> tokens =
                              tokenSnap.data?.docs ??
                                  <QueryDocumentSnapshot<
                                      Map<String, dynamic>>>[];

                          final visible = doctors.where((doc) {
                            final data = doc.data();
                            final duty =
                                clinicQEffectiveDuty(data, _now);
                            if (_availableOnly &&
                                duty != DoctorDuty.available) {
                              return false;
                            }
                            if (_query.isEmpty) return true;
                            final q = _query.toLowerCase();
                            return (data['name'] ?? '')
                                    .toString()
                                    .toLowerCase()
                                    .contains(q) ||
                                (data['specialization'] ?? '')
                                    .toString()
                                    .toLowerCase()
                                    .contains(q) ||
                                (data['room'] ?? '')
                                    .toString()
                                    .toLowerCase()
                                    .contains(q);
                          }).toList();

                          // Available doctor sab se upar, phir break,
                          // phir chutti, phir off. Naam ke hisaab se tartib.
                          visible.sort((a, b) {
                            final rankA = _dutyRank(
                                clinicQEffectiveDuty(a.data(), _now));
                            final rankB = _dutyRank(
                                clinicQEffectiveDuty(b.data(), _now));
                            if (rankA != rankB) return rankA.compareTo(rankB);
                            return (a.data()['name'] ?? '')
                                .toString()
                                .compareTo(
                                    (b.data()['name'] ?? '').toString());
                          });

                          if (visible.isEmpty) {
                            return _DisplayMessage(text: s.noDoctorFound);
                          }

                          return ListView.builder(
                            padding:
                                const EdgeInsets.fromLTRB(20, 2, 20, 28),
                            itemCount: visible.length,
                            itemBuilder: (context, index) {
                              return _StaggeredEntrance(
                                index: index,
                                child: Padding(
                                  padding:
                                      const EdgeInsets.only(bottom: 16),
                                  child: _DoctorDisplayCard(
                                    s: s,
                                    doctor: visible[index],
                                    tokens: tokens,
                                    now: _now,
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      );
                    },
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

/// Card naram tareeqe se neeche se upar aata hai, ek ke baad ek.
class _StaggeredEntrance extends StatelessWidget {
  final int index;
  final Widget child;

  const _StaggeredEntrance({required this.index, required this.child});

  @override
  Widget build(BuildContext context) {
    final delay = index > 8 ? 8 : index;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: 520 + delay * 90),
      curve: Curves.easeOutCubic,
      builder: (context, value, inner) {
        return Opacity(
          opacity: value.clamp(0, 1),
          child: Transform.translate(
            offset: Offset(0, 36 * (1 - value)),
            child: inner,
          ),
        );
      },
      child: child,
    );
  }
}

/// LIVE wala nishan, naram dhadkan ke saath.
class _LiveBadge extends StatefulWidget {
  final String label;

  const _LiveBadge({required this.label});

  @override
  State<_LiveBadge> createState() => _LiveBadgeState();
}

class _LiveBadgeState extends State<_LiveBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFFDC2626),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final scale = 0.75 + (_controller.value * 0.45);
              return Transform.scale(
                scale: scale,
                child: Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(
                      alpha: 0.55 + (_controller.value * 0.45),
                    ),
                    shape: BoxShape.circle,
                  ),
                ),
              );
            },
          ),
          const SizedBox(width: 7),
          Text(
            widget.label,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        color: selected
            ? Colors.white
            : Colors.white.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 11),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: selected
                    ? const Color(0xFF063B4D)
                    : const Color(0xFFD8F3F1),
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Color _dutyColor(DoctorDuty duty) {
  switch (duty) {
    case DoctorDuty.available:
      return const Color(0xFF16A34A);
    case DoctorDuty.brk:
      return const Color(0xFFD97706);
    case DoctorDuty.leave:
      return const Color(0xFF7C3AED);
    case DoctorDuty.off:
      return const Color(0xFF64748B);
  }
}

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

class _DoctorDisplayCard extends StatelessWidget {
  final AppStrings s;
  final QueryDocumentSnapshot<Map<String, dynamic>> doctor;
  final List<QueryDocumentSnapshot<Map<String, dynamic>>> tokens;
  final DateTime now;

  const _DoctorDisplayCard({
    required this.s,
    required this.doctor,
    required this.tokens,
    required this.now,
  });

  @override
  Widget build(BuildContext context) {
    final doctorData = doctor.data();
    final duty = clinicQEffectiveDuty(doctorData, now);
    final dutyColor = _dutyColor(duty);
    final timing = clinicQTodayTiming(doctorData, now);
    final hasSchedule = clinicQHasSchedule(doctorData);

    QueryDocumentSnapshot<Map<String, dynamic>>? called;
    final waiting = <QueryDocumentSnapshot<Map<String, dynamic>>>[];
    for (final token in tokens) {
      if (token.data()['doctorId'] != doctor.id) continue;
      final status = token.data()['status'];
      if (status == 'called') {
        called = token;
      } else if (status == 'waiting') {
        waiting.add(token);
      }
    }
    waiting.sort((a, b) {
      final aEmergency = a.data()['isEmergency'] == true;
      final bEmergency = b.data()['isEmergency'] == true;
      if (aEmergency != bEmergency) return aEmergency ? -1 : 1;
      final aNo = (a.data()['tokenNo'] as num?)?.toInt() ?? 0;
      final bNo = (b.data()['tokenNo'] as num?)?.toInt() ?? 0;
      return aNo.compareTo(bNo);
    });

    final calledNo = (called?.data()['tokenNo'] as num?)?.toInt();
    final nextNo = waiting.isEmpty
        ? null
        : (waiting.first.data()['tokenNo'] as num?)?.toInt();

    String detailLine;
    if (duty == DoctorDuty.brk) {
      final back = clinicQBreakReturn(doctorData);
      detailLine = back == null
          ? s.onBreak
          : '${s.backAt} ${clinicQFormatDateTime(back)}';
    } else if (duty == DoctorDuty.leave) {
      final backKey = clinicQLeaveReturnKey(doctorData);
      detailLine = backKey.isEmpty ? s.onLeave : '${s.backOn} $backKey';
    } else if (timing.isNotEmpty) {
      detailLine = '${s.todayTiming}: $timing';
    } else if (hasSchedule) {
      detailLine = s.closedToday;
    } else {
      detailLine = s.noTimingSet;
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOut,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: dutyColor.withValues(alpha: 0.45),
          width: 1.6,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${doctorData['name'] ?? ''}',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${doctorData['specialization'] ?? ''} • ${s.room} ${doctorData['room'] ?? ''}',
                      style: const TextStyle(
                        color: Color(0xFF64748B),
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 450),
                curve: Curves.easeOut,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: dutyColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 450),
                      width: 9,
                      height: 9,
                      decoration: BoxDecoration(
                        color: dutyColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 7),
                    Text(
                      _dutyLabel(s, duty),
                      style: TextStyle(
                        color: dutyColor,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(
                duty == DoctorDuty.available
                    ? Icons.schedule_rounded
                    : Icons.info_outline_rounded,
                size: 19,
                color: dutyColor,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 350),
                  child: Text(
                    detailLine,
                    key: ValueKey<String>(detailLine),
                    style: TextStyle(
                      color: dutyColor,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          AnimatedContainer(
            duration: const Duration(milliseconds: 450),
            curve: Curves.easeOut,
            width: double.infinity,
            padding:
                const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: duty == DoctorDuty.available
                    ? const [Color(0xFF063B4D), Color(0xFF0E7C86)]
                    : const [Color(0xFF334155), Color(0xFF64748B)],
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                Text(
                  s.nowServing,
                  style: const TextStyle(
                    color: Color(0xFFD8F3F1),
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 480),
                  switchInCurve: Curves.easeOutBack,
                  switchOutCurve: Curves.easeIn,
                  transitionBuilder: (child, animation) {
                    return FadeTransition(
                      opacity: animation,
                      child: ScaleTransition(
                        scale: Tween<double>(begin: 0.55, end: 1)
                            .animate(animation),
                        child: child,
                      ),
                    );
                  },
                  child: Text(
                    calledNo == null ? '—' : '$calledNo',
                    key: ValueKey<String>('serving-${calledNo ?? 0}'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 72,
                      height: 1,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                if (called?.data()['isEmergency'] == true) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFDC2626),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      s.emergency,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _SmallDisplayBox(
                  label: s.nextToken,
                  value: nextNo == null ? '—' : '$nextNo',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _SmallDisplayBox(
                  label: s.waitingCount,
                  value: '${waiting.length}',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SmallDisplayBox extends StatelessWidget {
  final String label;
  final String value;

  const _SmallDisplayBox({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 350),
            transitionBuilder: (child, animation) {
              return FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.35),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              );
            },
            child: Text(
              value,
              key: ValueKey<String>(value),
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w900,
                color: Color(0xFF063B4D),
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFF64748B)),
          ),
        ],
      ),
    );
  }
}

class _DisplayMessage extends StatelessWidget {
  final String text;

  const _DisplayMessage({required this.text});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            height: 1.45,
          ),
        ),
      ),
    );
  }
}
