import 'dart:io'; // QR Code Screen - Lekam Hasaranga (10967152)
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:gal/gal.dart';
import 'package:share_plus/share_plus.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../app_theme.dart';
import 'qr_scanner_screen.dart';

class QrScreen extends StatefulWidget {
  const QrScreen({super.key});

  @override
  State<QrScreen> createState() => _QrScreenState();
}

class _QrScreenState extends State<QrScreen> {
  final GlobalKey _qrKey = GlobalKey();
  bool _isSaving = false;

  Future<Uint8List?> _captureQr() async {
    try {
      final boundary =
          _qrKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return null;
      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      return byteData?.buffer.asUint8List();
    } catch (_) {
      return null;
    }
  }

  Future<void> _downloadQr() async {
    setState(() => _isSaving = true);
    final bytes = await _captureQr();

    if (bytes == null) {
      setState(() => _isSaving = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to capture QR code'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    try {
      final dir = await getTemporaryDirectory();
      final file = File(
        '${dir.path}/serwi_qr_${DateTime.now().millisecondsSinceEpoch}.png',
      );
      await file.writeAsBytes(bytes);
      await Gal.putImage(file.path, album: 'Serwi');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('QR saved to Gallery!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Save failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
    if (mounted) setState(() => _isSaving = false);
  }

  Future<void> _shareQr() async {
    setState(() => _isSaving = true);
    final bytes = await _captureQr();

    if (bytes == null) {
      if (mounted) setState(() => _isSaving = false);
      return;
    }

    try {
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/serwi_qr.png');
      await file.writeAsBytes(bytes);

      // ✅ FIXED: Use SharePlus.instance.share() with ShareParams (new API)
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          text: 'Scan this QR code to order from our restaurant — Serwi',
          subject: 'Restaurant QR Code',
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Share failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
    if (mounted) setState(() => _isSaving = false);
  }

  Future<void> _scanTableQr() async {
    final result = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const QrScannerScreen()),
    );

    // ✅ FIXED: mounted check before using BuildContext across async gap
    if (!mounted) return;

    if (result != null) {
      final uri = Uri.tryParse(result);
      if (uri != null && (uri.scheme == 'http' || uri.scheme == 'https')) {
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        } else {
          if (mounted) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text('Cannot open: $result')));
          }
        }
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Scanned: $result')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final restaurantId = FirebaseAuth.instance.currentUser!.uid;
    final qrUrl = 'https://serwi-app.web.app/order?rid=$restaurantId';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const SizedBox(height: 10),
          const Text(
            'YOUR RESTAURANT QR CODE',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
              color: kGrey,
            ),
          ),
          const SizedBox(height: 28),

          // QR Code Card
          RepaintBoundary(
            key: _qrKey,
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: kWhite,
                border: Border.all(color: const Color(0xFFEEEEEE), width: 2),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 20,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  QrImageView(
                    data: qrUrl,
                    version: QrVersions.auto,
                    size: 220,
                    backgroundColor: kWhite,
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: kBlack,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'SERWI  -  Team 63',
                      style: TextStyle(
                        color: kGrey,
                        fontSize: 11,
                        letterSpacing: 2,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Download
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _isSaving ? null : _downloadQr,
              icon: _isSaving
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(
                        color: kWhite,
                        strokeWidth: 2,
                      ),
                    )
                  : const Icon(Icons.download_outlined),
              label: const Text('DOWNLOAD QR'),
            ),
          ),
          const SizedBox(height: 10),

          // Share
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _isSaving ? null : _shareQr,
              icon: const Icon(Icons.share_outlined),
              label: const Text('SHARE QR'),
            ),
          ),
          const SizedBox(height: 10),

          // Scan
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _scanTableQr,
              icon: const Icon(Icons.qr_code_scanner),
              label: const Text('SCAN TABLE QR → SHOW MENU'),
            ),
          ),
          const SizedBox(height: 24),

          // How It Works
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: kBlack,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'HOW IT WORKS',
                  style: TextStyle(
                    color: kWhite,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    letterSpacing: 1.5,
                  ),
                ),
                SizedBox(height: 12),
                _Step(
                  number: '1',
                  text: 'Print this QR and place it on each table',
                ),
                SizedBox(height: 8),
                _Step(
                  number: '2',
                  text: 'Customer scans the QR code at their table',
                ),
                SizedBox(height: 8),
                _Step(
                  number: '3',
                  text: 'Menu opens in browser — customer selects items',
                ),
                SizedBox(height: 8),
                _Step(
                  number: '4',
                  text:
                      'Customer places order — appears on your dashboard instantly',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  final String number;
  final String text;
  const _Step({required this.number, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 22,
          height: 22,
          decoration: const BoxDecoration(color: kGrey, shape: BoxShape.circle),
          child: Center(
            child: Text(
              number,
              style: const TextStyle(
                color: kBlack,
                fontWeight: FontWeight.bold,
                fontSize: 11,
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(text, style: const TextStyle(color: kGrey, fontSize: 13)),
        ),
      ],
    );
  }
}
