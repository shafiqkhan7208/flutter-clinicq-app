import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../app_settings.dart';
import '../app_strings.dart';
import '../clinic_helpers.dart';

class TrackTokenScreen extends StatefulWidget {
  final String? tokenId;

  const TrackTokenScreen({super.key, this.tokenId});

  @override
  State<TrackTokenScreen> createState() => _TrackTokenScreenState();
}

class _TrackTokenScreenState extends State<TrackTokenScreen> {
  String? _tokenId;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (widget.tokenId != null) {
      _tokenId = widget.tokenId;
    } else {
      final prefs = await SharedPreferences.getInstance();
      _tokenId = prefs.getString('clinicq_last_token_id');
    }
    if (mounted) setState(() => _loaded = true);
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

  Future<void> _cancel(AppStrings s) async {
    if (_tokenId == null) return;
    await FirebaseFirestore.instance
        .collection('tokens')
        .doc(_tokenId)
        .update({'status': 'cancelled'});
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(s.tokenCancelled)));
  }

  Widget _infoCard(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF0E7C86), size: 30),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(color: Color(0xFF64748B))),
                const SizedBox(height: 3),
                Text(value,
                    style: const TextStyle(
                        fontSize: 19, fontWeight: FontWeight.w800)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: clinicQUrdu,
      builder: (context, urdu, _) {
        final s = AppStrings(urdu);
        return Scaffold(
          appBar: AppBar(title: Text(s.trackToken)),
          body: SafeArea(
            child: !_loaded
                ? const Center(child: CircularProgressIndicator())
                : _tokenId == null
                    ? Padding(
                        padding: const EdgeInsets.all(24),
                        child: Center(
                          child: Text(s.noTokenYet,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  fontSize: 17, height: 1.5)),
                        ),
                      )
                    : StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                        stream: FirebaseFirestore.instance
                            .collection('tokens')
                            .doc(_tokenId)
                            .snapshots(),
                        builder: (context, tokenSnapshot) {
                          if (!tokenSnapshot.hasData) {
                            return const Center(
                                child: CircularProgressIndicator());
                          }
                          final token = tokenSnapshot.data!.data();
                          if (token == null) {
                            return Center(child: Text(s.noTokenYet));
                          }
                          final tokenNo =
                              (token['tokenNo'] as num?)?.toInt() ?? 0;
                          final status =
                              (token['status'] ?? 'waiting').toString();
                          final doctorId =
                              (token['doctorId'] ?? '').toString();
                          final dateKey =
                              (token['dateKey'] ?? clinicQDateKey())
                                  .toString();
                          final tokensPerHour =
                              (token['tokensPerHour'] as num?)?.toInt() ?? 10;

                          return StreamBuilder<
                              QuerySnapshot<Map<String, dynamic>>>(
                            stream: FirebaseFirestore.instance
                                .collection('tokens')
                                .where('doctorId', isEqualTo: doctorId)
                                .where('dateKey', isEqualTo: dateKey)
                                .where('status', isEqualTo: 'waiting')
                                .snapshots(),
                            builder: (context, queueSnapshot) {
                              final waitingDocs =
                                  queueSnapshot.data?.docs ?? [];
                              var ahead = 0;
                              for (final doc in waitingDocs) {
                                final data = doc.data();
                                final otherNo =
                                    (data['tokenNo'] as num?)?.toInt() ?? 0;
                                final emergency =
                                    data['isEmergency'] == true;
                                final ownEmergency =
                                    token['isEmergency'] == true;
                                final isAhead = emergency && !ownEmergency
                                    ? true
                                    : emergency == ownEmergency &&
                                        otherNo < tokenNo;
                                if (doc.id != _tokenId && isAhead) {
                                  ahead++;
                                }
                              }
                              final position =
                                  status == 'waiting' ? ahead + 1 : 0;
                              final waitMinutes = tokensPerHour <= 0
                                  ? ahead * 6
                                  : (ahead * 60 / tokensPerHour).ceil();

                              return StreamBuilder<
                                  DocumentSnapshot<Map<String, dynamic>>>(
                                stream: FirebaseFirestore.instance
                                    .collection('queue_state')
                                    .doc('${doctorId}_$dateKey')
                                    .snapshots(),
                                builder: (context, stateSnapshot) {
                                  final state =
                                      stateSnapshot.data?.data() ??
                                          <String, dynamic>{};
                                  final serving =
                                      (state['currentServingNo'] as num?)
                                              ?.toInt() ??
                                          0;
                                  return ListView(
                                    padding: const EdgeInsets.fromLTRB(
                                        22, 16, 22, 28),
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(26),
                                        decoration: BoxDecoration(
                                          gradient: const LinearGradient(
                                            colors: [
                                              Color(0xFF063B4D),
                                              Color(0xFF0E7C86)
                                            ],
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(30),
                                        ),
                                        child: Column(
                                          children: [
                                            Text(
                                              s.yourTokenNumber,
                                              style: const TextStyle(
                                                  color: Color(0xFFD8F3F1),
                                                  fontSize: 16),
                                            ),
                                            const SizedBox(height: 8),
                                            Text(
                                              '$tokenNo',
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 76,
                                                fontWeight: FontWeight.w900,
                                              ),
                                            ),
                                            Text(
                                              '${token['doctorName'] ?? ''} • ${s.room} ${token['room'] ?? ''}',
                                              textAlign: TextAlign.center,
                                              style: const TextStyle(
                                                  color: Colors.white),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 18),
                                      Container(
                                        padding: const EdgeInsets.all(20),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(24),
                                          border: Border.all(color: const Color(0xFFE2E8F0)),
                                        ),
                                        child: Column(
                                          children: [
                                            QrImageView(
                                              data: 'clinicq:$_tokenId',
                                              size: 190,
                                              backgroundColor: Colors.white,
                                            ),
                                            const SizedBox(height: 10),
                                            Text(
                                              s.showQrAtDesk,
                                              textAlign: TextAlign.center,
                                              style: const TextStyle(
                                                color: Color(0xFF64748B),
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 18),
                                      if (status == 'called') ...[
                                        Container(
                                          padding: const EdgeInsets.all(16),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFE0F2F1),
                                            borderRadius:
                                                BorderRadius.circular(18),
                                            border: Border.all(
                                                color:
                                                    const Color(0xFF0E7C86)),
                                          ),
                                          child: Row(
                                            children: [
                                              const Icon(
                                                  Icons.campaign_rounded,
                                                  color: Color(0xFF0E7C86)),
                                              const SizedBox(width: 12),
                                              Expanded(
                                                  child: Text(s.yourTurnNow)),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(height: 18),
                                      ],
                                      if (status == 'waiting' &&
                                          position <=
                                              clinicQAlertThreshold.value) ...[
                                        Container(
                                          padding: const EdgeInsets.all(16),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFFFF7ED),
                                            borderRadius:
                                                BorderRadius.circular(18),
                                            border: Border.all(
                                                color:
                                                    const Color(0xFFFDBA74)),
                                          ),
                                          child: Row(
                                            children: [
                                              const Icon(
                                                  Icons.notifications_active_rounded,
                                                  color: Color(0xFFEA580C)),
                                              const SizedBox(width: 12),
                                              Expanded(
                                                  child: Text(s.yourTurnNear)),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(height: 18),
                                      ],
                                      _infoCard(s.status,
                                          _statusText(s, status),
                                          Icons.info_outline_rounded),
                                      const SizedBox(height: 12),
                                      _infoCard(
                                          s.nowServing,
                                          serving == 0 ? '-' : '$serving',
                                          Icons.play_circle_outline_rounded),
                                      const SizedBox(height: 12),
                                      _infoCard(
                                          s.queuePosition,
                                          status == 'waiting'
                                              ? '$position'
                                              : '-',
                                          Icons.queue_rounded),
                                      const SizedBox(height: 12),
                                      _infoCard(
                                          s.estimatedWait,
                                          status == 'waiting'
                                              ? '$waitMinutes ${s.minutes}'
                                              : '-',
                                          Icons.schedule_rounded),
                                      if (status == 'waiting') ...[
                                        const SizedBox(height: 22),
                                        SizedBox(
                                          height: 54,
                                          child: OutlinedButton.icon(
                                            onPressed: () => _cancel(s),
                                            icon: const Icon(
                                                Icons.cancel_outlined),
                                            label: Text(s.cancelToken),
                                          ),
                                        ),
                                      ],
                                    ],
                                  );
                                },
                              );
                            },
                          );
                        },
                      ),
          ),
        );
      },
    );
  }
}
