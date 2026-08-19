import 'dart:async';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:medi_cloud_app/constant.dart';

class QrDisplayView extends StatefulWidget {
  final String reportTitle;
  final String shareId; // 🚀 استقبال الـ shareId
  final String rawToken;
  final String expiresAtString;

  const QrDisplayView({
    super.key,
    required this.reportTitle,
    required this.shareId,
    required this.rawToken,
    required this.expiresAtString,
  });

  @override
  State<QrDisplayView> createState() => _QrDisplayViewState();
}

class _QrDisplayViewState extends State<QrDisplayView> {
  Timer? _timer;
  Duration _timeLeft = const Duration(minutes: 30);
  late String _deepLink;

  @override
  void initState() {
    super.initState();
    // 🚀 توحيد الدومين مع الواتساب عشان اللينك يكون شغال في كل حتة
    _deepLink =
        "https://medicloud-live.vercel.app/report?share_id=${widget.shareId}&token=${widget.rawToken}"; // 👈 التعديل تم هنا

    _calculateTimeLeft();

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _calculateTimeLeft();
    });
  }

  void _calculateTimeLeft() {
    try {
      final DateTime expiresAt =
          DateTime.parse(widget.expiresAtString).toLocal();
      final DateTime now = DateTime.now();

      final difference = expiresAt.difference(now);

      if (difference.isNegative) {
        _timer?.cancel();
        if (mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                "Session expired. Please generate a new access code.",
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
      } else {
        setState(() {
          _timeLeft = difference;
        });
      }
    } catch (e) {
      // Fallback
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    String minutes = _timeLeft.inMinutes
        .remainder(60)
        .toString()
        .padLeft(2, '0');
    String seconds = _timeLeft.inSeconds
        .remainder(60)
        .toString()
        .padLeft(2, '0');

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: kPrimaryColor),
        title: const Text(
          "Secure Access",
          style: TextStyle(color: kPrimaryColor, fontWeight: FontWeight.w900),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                widget.reportTitle,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xff1A4B61),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              const Text(
                "Present this QR Code to the authorized secondary device. Scan it using the app scanner while logged into the same account to view the report securely.",
                style: TextStyle(fontSize: 14, color: Colors.grey, height: 1.5),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 40),

              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 20,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: QrImageView(
                  data: _deepLink,
                  version: QrVersions.auto,
                  size: 250.0,
                  backgroundColor: Colors.white,
                  eyeStyle: const QrEyeStyle(
                    eyeShape: QrEyeShape.square,
                    color: Color(0xff1A4B61),
                  ),
                  dataModuleStyle: const QrDataModuleStyle(
                    dataModuleShape: QrDataModuleShape.square,
                    color: kPrimaryColor,
                  ),
                ),
              ),

              const SizedBox(height: 40),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.timer, color: Colors.red),
                    const SizedBox(width: 10),
                    Text(
                      "Expires in: $minutes:$seconds",
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
