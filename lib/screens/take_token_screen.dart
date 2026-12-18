import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../app_strings.dart';
import '../clinic_helpers.dart';
import '../notification_service.dart';
import 'track_token_screen.dart';

class TakeTokenScreen extends StatefulWidget {
  const TakeTokenScreen({super.key});

  @override
  State<TakeTokenScreen> createState() => _TakeTokenScreenState();
}

class _TakeTokenScreenState extends State<TakeTokenScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  String? _selectedDoctorId;
  Map<String, dynamic>? _selectedDoctor;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadSavedInformation();
  }

  Future<void> _loadSavedInformation() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _nameController.text = prefs.getString('clinicq_patient_name') ?? '';
      _phoneController.text = prefs.getString('clinicq_patient_phone') ?? '';
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _message(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _createToken(AppStrings s) async {
    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim().replaceAll(' ', '');
    if (_selectedDoctorId == null || _selectedDoctor == null) {
      _message(s.selectDoctorFirst);
      return;
    }
    if (name.isEmpty || phone.length < 10) {
      _message(s.enterNamePhone);
      return;
    }
    setState(() => _loading = true);
    try {
      // Gumnam pehchan pakki karein, token isi ke naam par bane ga.
      if (FirebaseAuth.instance.currentUser == null) {
        await FirebaseAuth.instance.signInAnonymously();
      }
      final patientUid = FirebaseAuth.instance.currentUser?.uid ?? '';
      final fcmToken = await ClinicQNotifications.pushToken();
      final db = FirebaseFirestore.instance;
      // Token banane se pehle dobara check: doctor abhi bhi available hai?
      final freshDoctor =
          await db.collection('doctors').doc(_selectedDoctorId).get();
      final freshData = freshDoctor.data();
      if (freshData == null || !clinicQDoctorAvailable(freshData)) {
        _message(s.doctorUnavailableHint);
        return;
      }
      _selectedDoctor = freshData;
      final dateKey = clinicQDateKey();
      final existing = await db
          .collection('tokens')
          .where('doctorId', isEqualTo: _selectedDoctorId)
          .where('dateKey', isEqualTo: dateKey)
          .where('patientUid', isEqualTo: patientUid)
          .where('status', isEqualTo: 'waiting')
          .limit(1)
          .get();
      if (existing.docs.isNotEmpty) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('clinicq_last_token_id', existing.docs.first.id);
        await prefs.setString('clinicq_patient_phone', phone);
        await prefs.setString('clinicq_patient_name', name);
        await ClinicQNotifications.requestPermission();
        await ClinicQNotifications.watchToken(existing.docs.first.id);
        _message(s.alreadyHaveToken);
        if (!mounted) return;
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const TrackTokenScreen()),
        );
        return;
      }

      final doctor = _selectedDoctor!;
      final queueRef = db
          .collection('queue_state')
          .doc('${_selectedDoctorId}_$dateKey');
      final tokenRef = db.collection('tokens').doc();
      final patientRef = db.collection('patients').doc();
      var tokenNo = 0;

      await db.runTransaction((transaction) async {
        final queueSnap = await transaction.get(queueRef);
        final queueData = queueSnap.data() ?? <String, dynamic>{};
        final lastTokenNo = (queueData['lastTokenNo'] as num?)?.toInt() ?? 0;
        tokenNo = lastTokenNo + 1;
        transaction.set(
          queueRef,
          {
            'doctorId': _selectedDoctorId,
            'dateKey': dateKey,
            'lastTokenNo': tokenNo,
            'currentServingNo':
                (queueData['currentServingNo'] as num?)?.toInt() ?? 0,
            'updatedAt': FieldValue.serverTimestamp(),
          },
          SetOptions(merge: true),
        );
        transaction.set(patientRef, {
          'name': name,
          'phone': phone,
          'uid': patientUid,
          'createdAt': FieldValue.serverTimestamp(),
        });
        transaction.set(tokenRef, {
          'tokenNo': tokenNo,
          'patientId': patientRef.id,
          'patientUid': patientUid,
          'doctorId': _selectedDoctorId,
          'doctorName': doctor['name'] ?? '',
          'specialization': doctor['specialization'] ?? '',
          'room': doctor['room'] ?? '',
          'tokensPerHour': (doctor['tokensPerHour'] as num?)?.toInt() ?? 10,
          'dateKey': dateKey,
          'status': 'waiting',
          'isEmergency': false,
          'source': 'remote',
          'issuedAt': FieldValue.serverTimestamp(),
        });
        // Naam aur number private jagah, queue mein sirf token number.
        transaction.set(
          db.collection('token_private').doc(tokenRef.id),
          {
            'patientName': name,
            'phone': phone,
            'patientUid': patientUid,
            'fcmToken': fcmToken,
            'createdAt': FieldValue.serverTimestamp(),
          },
        );
      });

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('clinicq_last_token_id', tokenRef.id);
      await prefs.setString('clinicq_patient_phone', phone);
      await prefs.setString('clinicq_patient_name', name);
      await ClinicQNotifications.requestPermission();
      await ClinicQNotifications.watchToken(tokenRef.id);
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => TrackTokenScreen(tokenId: tokenRef.id),
        ),
      );
    } catch (_) {
      _message(s.somethingWrong);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: clinicQUrdu,
      builder: (context, urdu, _) {
        final s = AppStrings(urdu);
        return Scaffold(
          appBar: AppBar(title: Text(s.takeToken)),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(22, 16, 22, 28),
              children: [
                Text(
                  s.chooseDoctor,
                  style: const TextStyle(
                      fontSize: 22, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 14),
                StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: FirebaseFirestore.instance
                      .collection('doctors')
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Padding(
                        padding: EdgeInsets.all(28),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }
                    final List<QueryDocumentSnapshot<Map<String, dynamic>>> docs =
                    snapshot.data?.docs ??
                        <QueryDocumentSnapshot<Map<String, dynamic>>>[];
                    if (docs.isEmpty) {
                      return Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(22),
                          border:
                              Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Text(s.noDoctors,
                            style: const TextStyle(height: 1.45)),
                      );
                    }
                    final sortedDocs = List<
                        QueryDocumentSnapshot<
                            Map<String, dynamic>>>.from(docs)
                      ..sort((a, b) {
                        final aRank =
                            clinicQDoctorAvailable(a.data()) ? 0 : 1;
                        final bRank =
                            clinicQDoctorAvailable(b.data()) ? 0 : 1;
                        if (aRank != bRank) return aRank.compareTo(bRank);
                        return (a.data()['name'] ?? '')
                            .toString()
                            .compareTo((b.data()['name'] ?? '').toString());
                      });
                    return Column(
                      children: [
                        for (final doc in sortedDocs) ...[
                          Builder(builder: (context) {
                            final data = doc.data();
                            final duty = clinicQEffectiveDuty(data);
                            final isAvailable =
                                duty == DoctorDuty.available;
                            final selected =
                                isAvailable && _selectedDoctorId == doc.id;
                            final timing = clinicQTodayTiming(data);
                            String statusText;
                            Color statusColor;
                            if (duty == DoctorDuty.available) {
                              statusText = timing.isEmpty
                                  ? s.available
                                  : '${s.available} • $timing';
                              statusColor = const Color(0xFF16A34A);
                            } else if (duty == DoctorDuty.brk) {
                              final back = clinicQBreakReturn(data);
                              statusText = back == null
                                  ? s.onBreak
                                  : '${s.onBreak} • ${s.backAt} ${clinicQFormatDateTime(back)}';
                              statusColor = const Color(0xFFD97706);
                            } else if (duty == DoctorDuty.leave) {
                              final backKey = clinicQLeaveReturnKey(data);
                              statusText = backKey.isEmpty
                                  ? s.onLeave
                                  : '${s.onLeave} • ${s.backOn} $backKey';
                              statusColor = const Color(0xFF7C3AED);
                            } else {
                              statusText = timing.isEmpty
                                  ? s.offDuty
                                  : '${s.offDuty} • ${s.todayTiming}: $timing';
                              statusColor = const Color(0xFF64748B);
                            }
                            return Opacity(
                              opacity: isAvailable ? 1 : 0.62,
                              child: Material(
                              color: selected
                                  ? const Color(0xFFE0F2F1)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(22),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(22),
                                onTap: isAvailable
                                    ? () => setState(() {
                                          _selectedDoctorId = doc.id;
                                          _selectedDoctor = data;
                                        })
                                    : () =>
                                        _message(s.doctorUnavailableHint),
                                child: Container(
                                  padding: const EdgeInsets.all(18),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(22),
                                    border: Border.all(
                                      color: selected
                                          ? const Color(0xFF0E7C86)
                                          : const Color(0xFFE2E8F0),
                                      width: selected ? 2 : 1,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      CircleAvatar(
                                        radius: 27,
                                        backgroundColor: isAvailable
                                            ? const Color(0xFF0E7C86)
                                            : const Color(0xFF94A3B8),
                                        child: const Icon(
                                            Icons.person_rounded,
                                            color: Colors.white),
                                      ),
                                      const SizedBox(width: 14),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              (data['name'] ?? '').toString(),
                                              style: const TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              '${data['specialization'] ?? ''} • ${s.room} ${data['room'] ?? ''}',
                                              style: const TextStyle(
                                                  color: Color(0xFF64748B)),
                                            ),
                                            const SizedBox(height: 5),
                                            Row(
                                              children: [
                                                Container(
                                                  width: 9,
                                                  height: 9,
                                                  decoration: BoxDecoration(
                                                    color: statusColor,
                                                    shape: BoxShape.circle,
                                                  ),
                                                ),
                                                const SizedBox(width: 7),
                                                Expanded(
                                                  child: Text(
                                                    statusText,
                                                    style: TextStyle(
                                                      color: statusColor,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                      Icon(
                                        !isAvailable
                                            ? Icons.block_rounded
                                            : selected
                                                ? Icons
                                                    .check_circle_rounded
                                                : Icons.circle_outlined,
                                        color: isAvailable
                                            ? const Color(0xFF0E7C86)
                                            : const Color(0xFF94A3B8),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              ),
                            );
                          }),
                          const SizedBox(height: 12),
                        ],
                      ],
                    );
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(
                    labelText: s.patientName,
                    prefixIcon: const Icon(Icons.person_outline_rounded),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18)),
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    labelText: s.phoneNumber,
                    hintText: '03xxxxxxxxx',
                    prefixIcon: const Icon(Icons.phone_outlined),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18)),
                  ),
                ),
                const SizedBox(height: 22),
                SizedBox(
                  height: 58,
                  child: FilledButton.icon(
                    onPressed: _loading ? null : () => _createToken(s),
                    icon: _loading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 3),
                          )
                        : const Icon(Icons.confirmation_number_rounded),
                    label: Text(
                      s.getToken,
                      style: const TextStyle(
                          fontSize: 17, fontWeight: FontWeight.w800),
                    ),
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
