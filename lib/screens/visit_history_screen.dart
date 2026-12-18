import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../app_strings.dart';

/// Mareez ki purani visits. Account nahi hai, is liye mobile number se
/// us number par liye gaye saare token dikhaye jate hain.
class VisitHistoryScreen extends StatefulWidget {
  const VisitHistoryScreen({super.key});

  @override
  State<VisitHistoryScreen> createState() => _VisitHistoryScreenState();
}

class _VisitHistoryScreenState extends State<VisitHistoryScreen> {
  final _phoneController = TextEditingController();
  String? _searchedPhone;
  bool _loadingSavedPhone = true;

  @override
  void initState() {
    super.initState();
    _loadSavedPhone();
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _loadSavedPhone() async {
    final prefs = await SharedPreferences.getInstance();
    final phone = prefs.getString('clinicq_patient_phone') ?? '';
    if (!mounted) return;
    if (phone.isNotEmpty) {
      _phoneController.text = phone;
      _searchedPhone = phone;
    }
    setState(() => _loadingSavedPhone = false);
  }

  Future<void> _search(AppStrings s) async {
    final phone = _phoneController.text.trim().replaceAll(' ', '');
    if (phone.length < 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(s.enterValidPhone)),
      );
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('clinicq_patient_phone', phone);
    if (!mounted) return;
    setState(() => _searchedPhone = phone);
  }

  String _statusText(AppStrings s, String status) {
    switch (status) {
      case 'called':
        return s.called;
      case 'completed':
        return s.completed;
      case 'cancelled':
        return s.cancelled;
      case 'no_show':
        return s.noShow;
      default:
        return s.waiting;
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'called':
        return const Color(0xFF2563EB);
      case 'completed':
        return const Color(0xFF16A34A);
      case 'cancelled':
        return const Color(0xFF64748B);
      case 'no_show':
        return const Color(0xFFDC2626);
      default:
        return const Color(0xFFD97706);
    }
  }

  String _sourceText(AppStrings s, Map<String, dynamic> data) {
    if (data['isEmergency'] == true) return s.emergency;
    switch ((data['source'] ?? '').toString()) {
      case 'walk_in':
        return s.walkInToken;
      case 'emergency':
        return s.emergency;
      default:
        return s.remoteToken;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: clinicQUrdu,
      builder: (context, urdu, _) {
        final s = AppStrings(urdu);
        return Scaffold(
          appBar: AppBar(title: Text(s.myVisits)),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(22, 16, 22, 28),
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF134E4A), Color(0xFF0F766E)],
                    ),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 58,
                        height: 58,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: const Icon(
                          Icons.history_rounded,
                          color: Colors.white,
                          size: 32,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.myVisits,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              s.myVisitsSubtitle,
                              style: const TextStyle(
                                color: Color(0xFFCCFBF1),
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _search(s),
                  decoration: InputDecoration(
                    labelText: s.phoneNumber,
                    hintText: '03xxxxxxxxx',
                    prefixIcon: const Icon(Icons.phone_outlined),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  onPressed: () => _search(s),
                  icon: const Icon(Icons.search_rounded),
                  label: Text(s.showMyVisits),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF0F766E),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                if (_loadingSavedPhone)
                  const Padding(
                    padding: EdgeInsets.all(28),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (_searchedPhone == null)
                  _EmptyHistory(
                    icon: Icons.phone_iphone_rounded,
                    text: s.enterPhoneForHistory,
                  )
                else
                  StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                    stream: FirebaseFirestore.instance
                        .collection('tokens')
                        .where('patientUid',
                            isEqualTo:
                                FirebaseAuth.instance.currentUser?.uid ?? '')
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState ==
                          ConnectionState.waiting) {
                        return const Padding(
                          padding: EdgeInsets.all(28),
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }
                      if (snapshot.hasError) {
                        return _EmptyHistory(
                          icon: Icons.cloud_off_rounded,
                          text: s.somethingWrong,
                        );
                      }

                      final List<QueryDocumentSnapshot<Map<String, dynamic>>>
                          docs =
                          snapshot.data?.docs ??
                              <QueryDocumentSnapshot<Map<String, dynamic>>>[];
                      docs.sort((a, b) {
                        final aData = a.data();
                        final bData = b.data();
                        final dateCompare = (bData['dateKey'] ?? '')
                            .toString()
                            .compareTo((aData['dateKey'] ?? '').toString());
                        if (dateCompare != 0) return dateCompare;
                        final aTime = aData['issuedAt'];
                        final bTime = bData['issuedAt'];
                        if (aTime is Timestamp && bTime is Timestamp) {
                          return bTime.compareTo(aTime);
                        }
                        return ((bData['tokenNo'] as num?)?.toInt() ?? 0)
                            .compareTo(
                                (aData['tokenNo'] as num?)?.toInt() ?? 0);
                      });

                      if (docs.isEmpty) {
                        return _EmptyHistory(
                          icon: Icons.event_busy_rounded,
                          text: s.noVisitsFound,
                        );
                      }

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${s.totalVisits}: ${docs.length}',
                            style: const TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 14),
                          for (int i = 0; i < docs.length; i++) ...[
                            _VisitCard(
                              data: docs[i].data(),
                              strings: s,
                              statusText: _statusText(
                                s,
                                (docs[i].data()['status'] ?? 'waiting')
                                    .toString(),
                              ),
                              statusColor: _statusColor(
                                (docs[i].data()['status'] ?? 'waiting')
                                    .toString(),
                              ),
                              sourceText: _sourceText(s, docs[i].data()),
                            ),
                            if (i != docs.length - 1)
                              const SizedBox(height: 12),
                          ],
                        ],
                      );
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _VisitCard extends StatelessWidget {
  final Map<String, dynamic> data;
  final AppStrings strings;
  final String statusText;
  final Color statusColor;
  final String sourceText;

  const _VisitCard({
    required this.data,
    required this.strings,
    required this.statusText,
    required this.statusColor,
    required this.sourceText,
  });

  @override
  Widget build(BuildContext context) {
    final isEmergency = data['isEmergency'] == true;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isEmergency ? const Color(0xFFFFF1F2) : Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isEmergency
              ? const Color(0xFFFECDD3)
              : const Color(0xFFE2E8F0),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              color: isEmergency
                  ? const Color(0xFFDC2626)
                  : const Color(0xFF0F766E),
              borderRadius: BorderRadius.circular(18),
            ),
            alignment: Alignment.center,
            child: Text(
              '${data['tokenNo'] ?? '-'}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  (data['doctorName'] ?? '').toString(),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${data['specialization'] ?? ''} • ${strings.room} ${data['room'] ?? ''}',
                  style: const TextStyle(color: Color(0xFF64748B)),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _Pill(
                      icon: Icons.calendar_month_rounded,
                      text: (data['dateKey'] ?? '').toString(),
                      color: const Color(0xFF334155),
                    ),
                    _Pill(
                      icon: Icons.info_outline_rounded,
                      text: statusText,
                      color: statusColor,
                    ),
                    _Pill(
                      icon: isEmergency
                          ? Icons.emergency_rounded
                          : Icons.confirmation_number_outlined,
                      text: sourceText,
                      color: isEmergency
                          ? const Color(0xFFDC2626)
                          : const Color(0xFF0F766E),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;

  const _Pill({required this.icon, required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 5),
          Text(
            text,
            style: TextStyle(color: color, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _EmptyHistory extends StatelessWidget {
  final IconData icon;
  final String text;

  const _EmptyHistory({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          Icon(icon, size: 44, color: const Color(0xFF94A3B8)),
          const SizedBox(height: 14),
          Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFF64748B), height: 1.45),
          ),
        ],
      ),
    );
  }
}
