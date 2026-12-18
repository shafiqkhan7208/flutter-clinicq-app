import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../app_strings.dart';
import '../clinic_helpers.dart';

// Admin ki screen: hospital ke saare doctor ek dafa yahan add hote hain.
// Rozana entry nahi karni parti, bas halat badalni hai:
// Available / On Break / On Leave / Off Duty, aur haftay ka timetable.
class DoctorManagementScreen extends StatefulWidget {
  const DoctorManagementScreen({super.key});

  @override
  State<DoctorManagementScreen> createState() =>
      _DoctorManagementScreenState();
}

class _DoctorManagementScreenState extends State<DoctorManagementScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  DoctorDuty? _filter;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _message(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _updateDoctor(
    AppStrings s,
    String doctorId,
    Map<String, dynamic> fields,
  ) async {
    try {
      await FirebaseFirestore.instance
          .collection('doctors')
          .doc(doctorId)
          .update(fields);
      _message(s.statusUpdated);
    } catch (_) {
      _message(s.somethingWrong);
    }
  }

  Future<void> _setAvailable(AppStrings s, String doctorId) {
    return _updateDoctor(s, doctorId, <String, dynamic>{
      'dutyStatus': 'available',
      'isAvailable': true,
      'breakUntil': FieldValue.delete(),
      'leaveUntil': FieldValue.delete(),
    });
  }

  Future<void> _setOff(AppStrings s, String doctorId) {
    return _updateDoctor(s, doctorId, <String, dynamic>{
      'dutyStatus': 'off',
      'isAvailable': false,
      'breakUntil': FieldValue.delete(),
      'leaveUntil': FieldValue.delete(),
    });
  }

  Future<void> _chooseBreak(AppStrings s, String doctorId) async {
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
                        label: Text(option == 60
                            ? s.oneHour
                            : '$option ${s.minutesShort}'),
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
    await _updateDoctor(s, doctorId, <String, dynamic>{
      'dutyStatus': 'break',
      'isAvailable': false,
      'breakUntil': Timestamp.fromDate(backAt),
      'leaveUntil': FieldValue.delete(),
    });
  }

  Future<void> _chooseLeave(AppStrings s, String doctorId) async {
    // 0 = sirf aaj, 1 = kal tak, 2 = 3 din (aaj samait).
    final days = await showModalBottomSheet<int>(
      context: context,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 20, 22, 26),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.leaveFor,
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
                    ChoiceChip(
                      label: Text(s.todayOnly),
                      selected: false,
                      onSelected: (_) => Navigator.of(sheetContext).pop(0),
                    ),
                    ChoiceChip(
                      label: Text(s.untilTomorrow),
                      selected: false,
                      onSelected: (_) => Navigator.of(sheetContext).pop(1),
                    ),
                    ChoiceChip(
                      label: Text(s.threeDays),
                      selected: false,
                      onSelected: (_) => Navigator.of(sheetContext).pop(2),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
    if (days == null || !mounted) return;
    final lastDay = DateTime.now().add(Duration(days: days));
    await _updateDoctor(s, doctorId, <String, dynamic>{
      'dutyStatus': 'leave',
      'isAvailable': false,
      'leaveUntil': clinicQDateKey(lastDay),
      'breakUntil': FieldValue.delete(),
    });
  }

  Future<void> _editDoctor(
    AppStrings s, {
    QueryDocumentSnapshot<Map<String, dynamic>>? doctor,
  }) async {
    final data = doctor?.data() ?? <String, dynamic>{};
    final nameController =
        TextEditingController(text: (data['name'] ?? '').toString());
    final specController = TextEditingController(
        text: (data['specialization'] ?? '').toString());
    final roomController =
        TextEditingController(text: (data['room'] ?? '').toString());
    final perHourController = TextEditingController(
      text: '${(data['tokensPerHour'] as num?)?.toInt() ?? 10}',
    );

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(doctor == null ? s.addDoctor : s.editDoctor),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(labelText: s.doctorName),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: specController,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(labelText: s.specialization),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: roomController,
                  decoration: InputDecoration(labelText: s.room),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: perHourController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: s.tokensPerHour),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(s.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(s.save),
            ),
          ],
        );
      },
    );

    if (saved != true || !mounted) return;
    final name = nameController.text.trim();
    final spec = specController.text.trim();
    final room = roomController.text.trim();
    final perHour = int.tryParse(perHourController.text.trim()) ?? 10;
    if (name.isEmpty || spec.isEmpty || room.isEmpty) {
      _message(s.fillDoctorFields);
      return;
    }

    try {
      final collection = FirebaseFirestore.instance.collection('doctors');
      if (doctor == null) {
        await collection.add(<String, dynamic>{
          'name': name,
          'specialization': spec,
          'room': room,
          'tokensPerHour': perHour,
          'isAvailable': true,
          'dutyStatus': 'available',
          'schedule': clinicQDefaultSchedule(),
          'createdAt': FieldValue.serverTimestamp(),
        });
        _message(s.doctorAdded);
      } else {
        await collection.doc(doctor.id).update(<String, dynamic>{
          'name': name,
          'specialization': spec,
          'room': room,
          'tokensPerHour': perHour,
        });
        _message(s.doctorSaved);
      }
    } catch (_) {
      _message(s.somethingWrong);
    }
  }

  Future<void> _editTimetable(
    AppStrings s,
    QueryDocumentSnapshot<Map<String, dynamic>> doctor,
  ) async {
    final data = doctor.data();
    final existing = data['schedule'];
    // Har din ki apni copy taaki dialog mein tabdeeli asal data na bigaare.
    final draft = <String, Map<String, dynamic>>{};
    for (final day in clinicQDayKeys) {
      Map<String, dynamic> value;
      if (existing is Map && existing[day] is Map) {
        final raw = existing[day] as Map;
        value = raw.map((key, v) => MapEntry(key.toString(), v));
      } else {
        value = <String, dynamic>{
          'enabled': day != 'sun',
          'start': '09:00',
          'end': '14:00',
        };
      }
      draft[day] = value;
    }

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(
                '${s.weeklyTimetable}\n${data['name'] ?? ''}',
                style: const TextStyle(fontSize: 19),
              ),
              content: SizedBox(
                width: double.maxFinite,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final day in clinicQDayKeys) ...[
                        Row(
                          children: [
                            Expanded(
                              child: CheckboxListTile(
                                contentPadding: EdgeInsets.zero,
                                dense: true,
                                title: Text(
                                  s.dayName(day),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700),
                                ),
                                value: draft[day]!['enabled'] == true,
                                onChanged: (value) {
                                  setDialogState(() {
                                    draft[day]!['enabled'] = value ?? false;
                                  });
                                },
                              ),
                            ),
                          ],
                        ),
                        if (draft[day]!['enabled'] == true)
                          Padding(
                            padding:
                                const EdgeInsetsDirectional.only(start: 14),
                            child: Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton(
                                    onPressed: () async {
                                      final picked =
                                          await _pickTime(
                                        dialogContext,
                                        draft[day]!['start'],
                                      );
                                      if (picked != null) {
                                        setDialogState(() {
                                          draft[day]!['start'] = picked;
                                        });
                                      }
                                    },
                                    child: Text(
                                      '${s.startTime} ${clinicQFormatTime(draft[day]!['start'])}',
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: OutlinedButton(
                                    onPressed: () async {
                                      final picked =
                                          await _pickTime(
                                        dialogContext,
                                        draft[day]!['end'],
                                      );
                                      if (picked != null) {
                                        setDialogState(() {
                                          draft[day]!['end'] = picked;
                                        });
                                      }
                                    },
                                    child: Text(
                                      '${s.endTime} ${clinicQFormatTime(draft[day]!['end'])}',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        const Divider(height: 18),
                      ],
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  child: Text(s.cancel),
                ),
                FilledButton(
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                  child: Text(s.save),
                ),
              ],
            );
          },
        );
      },
    );

    if (saved != true || !mounted) return;
    try {
      await FirebaseFirestore.instance
          .collection('doctors')
          .doc(doctor.id)
          .update(<String, dynamic>{'schedule': draft});
      _message(s.timetableSaved);
    } catch (_) {
      _message(s.somethingWrong);
    }
  }

  Future<String?> _pickTime(BuildContext context, Object? current) async {
    final minutes = clinicQTimeToMinutes(current) ?? 9 * 60;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
    );
    if (picked == null) return null;
    final hour = picked.hour.toString().padLeft(2, '0');
    final minute = picked.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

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
            title: Text(s.manageDoctors),
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _editDoctor(s),
            icon: const Icon(Icons.person_add_rounded),
            label: Text(s.addDoctor),
          ),
          body: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.permanentDoctorsHint,
                        style: const TextStyle(
                          color: Color(0xFF475569),
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: _searchController,
                        onChanged: (value) =>
                            setState(() => _query = value.trim()),
                        decoration: InputDecoration(
                          hintText: s.searchDoctor,
                          prefixIcon: const Icon(Icons.search_rounded),
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            ChoiceChip(
                              label: Text(s.allDoctors),
                              selected: _filter == null,
                              onSelected: (_) =>
                                  setState(() => _filter = null),
                            ),
                            const SizedBox(width: 8),
                            ChoiceChip(
                              label: Text(s.available),
                              selected: _filter == DoctorDuty.available,
                              onSelected: (_) => setState(
                                  () => _filter = DoctorDuty.available),
                            ),
                            const SizedBox(width: 8),
                            ChoiceChip(
                              label: Text(s.onBreak),
                              selected: _filter == DoctorDuty.brk,
                              onSelected: (_) =>
                                  setState(() => _filter = DoctorDuty.brk),
                            ),
                            const SizedBox(width: 8),
                            ChoiceChip(
                              label: Text(s.onLeave),
                              selected: _filter == DoctorDuty.leave,
                              onSelected: (_) => setState(
                                  () => _filter = DoctorDuty.leave),
                            ),
                            const SizedBox(width: 8),
                            ChoiceChip(
                              label: Text(s.offDuty),
                              selected: _filter == DoctorDuty.off,
                              onSelected: (_) =>
                                  setState(() => _filter = DoctorDuty.off),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Expanded(
                  child: StreamBuilder<
                      QuerySnapshot<Map<String, dynamic>>>(
                    stream: FirebaseFirestore.instance
                        .collection('doctors')
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState ==
                          ConnectionState.waiting) {
                        return const Center(
                            child: CircularProgressIndicator());
                      }
                      if (snapshot.hasError) {
                        return Center(child: Text(s.somethingWrong));
                      }
                      final List<
                              QueryDocumentSnapshot<
                                  Map<String, dynamic>>> docs =
                          snapshot.data?.docs ??
                              <QueryDocumentSnapshot<
                                  Map<String, dynamic>>>[];

                      final now = DateTime.now();
                      final visible = docs.where((doc) {
                        final data = doc.data();
                        if (_filter != null &&
                            clinicQEffectiveDuty(data, now) != _filter) {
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
                      }).toList()
                        ..sort((a, b) => (a.data()['name'] ?? '')
                            .toString()
                            .compareTo((b.data()['name'] ?? '').toString()));

                      if (visible.isEmpty) {
                        return Center(child: Text(s.noDoctorFound));
                      }

                      return ListView.builder(
                        padding: const EdgeInsets.fromLTRB(20, 2, 20, 96),
                        itemCount: visible.length,
                        itemBuilder: (context, index) {
                          final doctor = visible[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: _DoctorManageCard(
                              s: s,
                              doctor: doctor,
                              now: now,
                              onAvailable: () =>
                                  _setAvailable(s, doctor.id),
                              onBreak: () => _chooseBreak(s, doctor.id),
                              onLeave: () => _chooseLeave(s, doctor.id),
                              onOff: () => _setOff(s, doctor.id),
                              onEdit: () => _editDoctor(s, doctor: doctor),
                              onTimetable: () =>
                                  _editTimetable(s, doctor),
                            ),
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

class _DoctorManageCard extends StatelessWidget {
  final AppStrings s;
  final QueryDocumentSnapshot<Map<String, dynamic>> doctor;
  final DateTime now;
  final VoidCallback onAvailable;
  final VoidCallback onBreak;
  final VoidCallback onLeave;
  final VoidCallback onOff;
  final VoidCallback onEdit;
  final VoidCallback onTimetable;

  const _DoctorManageCard({
    required this.s,
    required this.doctor,
    required this.now,
    required this.onAvailable,
    required this.onBreak,
    required this.onLeave,
    required this.onOff,
    required this.onEdit,
    required this.onTimetable,
  });

  @override
  Widget build(BuildContext context) {
    final data = doctor.data();
    final duty = clinicQEffectiveDuty(data, now);
    final timing = clinicQTodayTiming(data, now);
    final hasSchedule = clinicQHasSchedule(data);

    String detail;
    if (duty == DoctorDuty.brk) {
      final back = clinicQBreakReturn(data);
      detail = back == null
          ? s.onBreak
          : '${s.backAt} ${clinicQFormatDateTime(back)}';
    } else if (duty == DoctorDuty.leave) {
      final backKey = clinicQLeaveReturnKey(data);
      detail = backKey.isEmpty ? s.onLeave : '${s.backOn} $backKey';
    } else if (timing.isNotEmpty) {
      detail = '${s.todayTiming}: $timing';
    } else if (hasSchedule) {
      detail = s.closedToday;
    } else {
      detail = s.noTimingSet;
    }

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: const Color(0xFF0E7C86),
                child: const Icon(Icons.person_rounded, color: Colors.white),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      (data['name'] ?? '').toString(),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${data['specialization'] ?? ''} • ${s.room} ${data['room'] ?? ''}',
                      style: const TextStyle(color: Color(0xFF64748B)),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      detail,
                      style: const TextStyle(
                        color: Color(0xFF0E7C86),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: s.editDoctor,
                onPressed: onEdit,
                icon: const Icon(Icons.edit_rounded),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _StatusButton(
                label: s.available,
                icon: Icons.check_circle_rounded,
                color: const Color(0xFF16A34A),
                selected: duty == DoctorDuty.available,
                onTap: onAvailable,
              ),
              _StatusButton(
                label: s.onBreak,
                icon: Icons.coffee_rounded,
                color: const Color(0xFFD97706),
                selected: duty == DoctorDuty.brk,
                onTap: onBreak,
              ),
              _StatusButton(
                label: s.onLeave,
                icon: Icons.event_busy_rounded,
                color: const Color(0xFF7C3AED),
                selected: duty == DoctorDuty.leave,
                onTap: onLeave,
              ),
              _StatusButton(
                label: s.offDuty,
                icon: Icons.power_settings_new_rounded,
                color: const Color(0xFF64748B),
                selected: duty == DoctorDuty.off,
                onTap: onOff,
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onTimetable,
              icon: const Icon(Icons.calendar_month_rounded),
              label: Text(s.weeklyTimetable),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _StatusButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        color: selected ? color : color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: selected ? color : color.withValues(alpha: 0.35),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: onTap,
          child: Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 18,
                  color: selected ? Colors.white : color,
                ),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: TextStyle(
                    color: selected ? Colors.white : color,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
