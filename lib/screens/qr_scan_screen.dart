import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../app_strings.dart';

// Phase 12: Receptionist mareez ka QR code scan karke check-in karta hai.
// QR ke andar sirf 'clinicq:<tokenId>' hota hai, mareez ki maloomat nahi.
class QrScanScreen extends StatefulWidget {
  const QrScanScreen({super.key});

  @override
  State<QrScanScreen> createState() => _QrScanScreenState();
}

class _QrScanScreenState extends State<QrScanScreen> {
  final MobileScannerController _controller = MobileScannerController();
  bool _busy = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _onDetect(BarcodeCapture capture, AppStrings s) async {
    if (_busy) return;
    String? raw;
    for (final barcode in capture.barcodes) {
      if (barcode.rawValue != null && barcode.rawValue!.isNotEmpty) {
        raw = barcode.rawValue;
        break;
      }
    }
    if (raw == null) return;
    _busy = true;
    await _controller.stop();
    if (!mounted) return;

    if (!raw.startsWith('clinicq:')) {
      await _showMessage(s, s.qrNotFound);
      return;
    }
    final tokenId = raw.substring('clinicq:'.length).trim();
    try {
      final doc = await FirebaseFirestore.instance
          .collection('tokens')
          .doc(tokenId)
          .get();
      final token = doc.data();
      if (token != null && token['patientName'] == null) {
        final privateDoc = await FirebaseFirestore.instance
            .collection('token_private')
            .doc(tokenId)
            .get();
        final privateData = privateDoc.data();
        if (privateData != null) {
          token['patientName'] = privateData['patientName'];
          token['phone'] = privateData['phone'];
        }
      }
      if (!mounted) return;
      if (token == null) {
        await _showMessage(s, s.qrNotFound);
        return;
      }
      await _showToken(s, tokenId, token);
    } catch (_) {
      if (mounted) await _showMessage(s, s.somethingWrong);
    }
  }

  Future<void> _showMessage(AppStrings s, String message) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        content: Text(message),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    setState(() => _busy = false);
    await _controller.start();
  }

  Future<void> _showToken(
    AppStrings s,
    String tokenId,
    Map<String, dynamic> token,
  ) async {
    final tokenNo = (token['tokenNo'] as num?)?.toInt() ?? 0;
    final alreadyIn = token['checkedInAt'] != null;
    final checkIn = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('${s.token} $tokenNo'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${s.patient}: ${token['patientName'] ?? ''}'),
            const SizedBox(height: 6),
            Text(
                '${token['doctorName'] ?? ''} • ${s.room} ${token['room'] ?? ''}'),
            const SizedBox(height: 6),
            Text('${s.status}: ${token['status'] ?? ''}'),
            if (alreadyIn) ...[
              const SizedBox(height: 10),
              Text(
                s.alreadyCheckedIn,
                style: const TextStyle(
                  color: Color(0xFF0E7C86),
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(s.cancel),
          ),
          if (!alreadyIn)
            FilledButton.icon(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              icon: const Icon(Icons.how_to_reg_rounded),
              label: Text(s.checkIn),
            ),
        ],
      ),
    );
    if (!mounted) return;
    if (checkIn == true) {
      try {
        await FirebaseFirestore.instance.collection('tokens').doc(tokenId).update({
          'checkedInAt': FieldValue.serverTimestamp(),
        });
        if (!mounted) return;
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(s.checkedIn)));
        Navigator.of(context).pop();
        return;
      } catch (_) {
        if (mounted) await _showMessage(s, s.somethingWrong);
        return;
      }
    }
    setState(() => _busy = false);
    await _controller.start();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: clinicQUrdu,
      builder: (context, urdu, _) {
        final s = AppStrings(urdu);
        return Scaffold(
          appBar: AppBar(title: Text(s.scanQr)),
          body: Stack(
            children: [
              MobileScanner(
                controller: _controller,
                onDetect: (capture) => _onDetect(capture, s),
              ),
              Positioned(
                left: 24,
                right: 24,
                bottom: 36,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.65),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Text(
                    s.scanPatientQr,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
