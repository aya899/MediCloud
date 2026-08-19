import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/features/Patient/tracking/presentation/manager/tracking_cubit.dart';
import 'package:medi_cloud_app/features/Patient/tracking/presentation/views/tracking_view.dart';
import 'package:medi_cloud_app/features/Patient/tracking/data/repos/tracking_repo.dart';

class PatientEmergencyTrackingScreen extends StatelessWidget {
  final String eta;
  final String transportId;
  final String? trackingToken;

  const PatientEmergencyTrackingScreen({
    super.key,
    required this.eta,
    required this.transportId,
    this.trackingToken,
  });

  /// Base URL for the public tracking page.
  static const String _trackingBaseUrl = 'https://medicloud-live.vercel.app';

  /// Constructs the full shareable tracking URL.
  String? get _trackingUrl =>
      trackingToken != null ? '$_trackingBaseUrl/track/$trackingToken' : null;

  Future<void> _callEmergency() async {
    final Uri url = Uri.parse('tel:911');
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    }
  }

  void _copyLink(BuildContext context) {
    final url = _trackingUrl;
    if (url == null) return;
    Clipboard.setData(ClipboardData(text: url));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.check_circle_outline, color: Colors.white, size: 20),
            SizedBox(width: 10),
            Text('Link copied!', style: TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
        behavior: SnackBarBehavior.floating,
        backgroundColor: kPrimaryColor,
        shape: RoundedRectangleBorder(
          borderRadius: AppDecorations.borderRadius12,
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _shareLink() {
    final url = _trackingUrl;
    if (url == null) return;
    SharePlus.instance.share(
      ShareParams(text: '🚑 Track the ambulance live:\n$url'),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackgroundColor,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Emergency Tracking',
          style: TextStyle(color: kDarkTextColor, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.close, color: kDarkTextColor),
            onPressed: () {
              GoRouter.of(context).pop();
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(
                Icons.local_hospital_rounded,
                size: 80,
                color: Colors.redAccent,
              ),
              const SizedBox(height: 32),
              const Text(
                "Stay calm, help is on the way.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: kDarkTextColor,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                "Arriving in approx. $eta",
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: kPrimaryColor,
                ),
              ),
              const SizedBox(height: 48),

              // Simple Progress Indicator
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildStep("Requested", true),
                  _buildLine(true),
                  _buildStep("En Route", true),
                  _buildLine(false),
                  _buildStep("Arriving", false),
                ],
              ),

              const SizedBox(height: 32),

              // ─── Share Live Tracking Card ───
              if (_trackingUrl != null) _buildShareTrackingCard(context),

              const SizedBox(height: 16),

              // ─── Open Live Map ───
              if (trackingToken != null)
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder:
                            (_) => BlocProvider(
                              create:
                                  (_) => TrackingCubit(
                                    TrackingRepo(),
                                    token: trackingToken!,
                                  )..loadTracking(),
                              child: TrackingView(token: trackingToken!),
                            ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.map, color: Colors.white),
                  label: const Text(
                    "Open Live Map",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kPrimaryColor,
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    shape: RoundedRectangleBorder(
                      borderRadius: AppDecorations.borderRadius12,
                    ),
                  ),
                ),

              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: _callEmergency,
                icon: const Icon(Icons.call, color: Colors.white),
                label: const Text(
                  "Call Emergency / Paramedic",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  shape: RoundedRectangleBorder(
                    borderRadius: AppDecorations.borderRadius12,
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────
  //  SHARE TRACKING CARD  (Uber "Share Trip" style)
  // ─────────────────────────────────────────────────────────
  Widget _buildShareTrackingCard(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            kPrimaryColor.withOpacity(0.08),
            kPrimaryColor.withOpacity(0.03),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kPrimaryColor.withOpacity(0.2), width: 1.5),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header Row ──
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: kPrimaryColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.share_location_rounded,
                  color: kPrimaryColor,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Live Tracking Link',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: kDarkTextColor,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Share with family to track the ambulance',
                      style: TextStyle(
                        fontSize: 13,
                        color: kGreyColor,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // ── Action Buttons ──
          Row(
            children: [
              // Copy Link Button
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _copyLink(context),
                  icon: const Icon(Icons.copy_rounded, size: 18),
                  label: const Text(
                    'Copy Link',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: kPrimaryColor,
                    side: const BorderSide(color: kPrimaryColor, width: 1.5),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Share Button
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _shareLink,
                  icon: const Icon(
                    Icons.share_rounded,
                    size: 18,
                    color: Colors.white,
                  ),
                  label: const Text(
                    'Share',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kPrimaryColor,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStep(String title, bool isActive) {
    return Column(
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isActive ? kPrimaryColor : Colors.grey.shade300,
          ),
          child:
              isActive
                  ? const Icon(Icons.check, size: 16, color: Colors.white)
                  : null,
        ),
        const SizedBox(height: 8),
        Text(
          title,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: isActive ? kPrimaryColor : Colors.grey.shade500,
          ),
        ),
      ],
    );
  }

  Widget _buildLine(bool isActive) {
    return Expanded(
      child: Container(
        height: 4,
        margin: const EdgeInsets.only(bottom: 24),
        color: isActive ? kPrimaryColor : Colors.grey.shade300,
      ),
    );
  }
}
