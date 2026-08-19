import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/Core/utils/app_router.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../Data/models/patient_report_request_model.dart';

class ReportRequestCard extends StatefulWidget {
  final PatientReportRequestModel request;
  final VoidCallback onCancel;

  const ReportRequestCard({
    super.key,
    required this.request,
    required this.onCancel,
  });

  @override
  State<ReportRequestCard> createState() => _ReportRequestCardState();
}

class _ReportRequestCardState extends State<ReportRequestCard> {
  bool isPdfLoading = false;

  Future<void> _viewPdf() async {
    if (widget.request.reportPdfUrl == null || widget.request.reportPdfUrl!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error: PDF URL is missing or invalid.')),
      );
      return;
    }

    setState(() => isPdfLoading = true);
    try {
      final signedUrl = await Supabase.instance.client.storage
          .from('medical-reports')
          .createSignedUrl(widget.request.reportPdfUrl!, 3600);

      if (mounted) {
        GoRouter.of(context).push(
          AppRouter.kCustomPdfView,
          extra: {
            'pdfUrl': signedUrl,
            'title': 'Full Medical Report',
          },
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load PDF: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => isPdfLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = widget.request.status.toLowerCase();
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  widget.request.hospitalName,
                  style: Styles.textStyle16.copyWith(fontWeight: FontWeight.bold),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              _buildStatusBadge(status),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Requested on: ${DateFormat('MMM dd, yyyy').format(widget.request.requestedAt)}',
            style: Styles.textStyle14.copyWith(color: kGreyColor),
          ),
          const SizedBox(height: 16),
          if (status == 'pending')
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: widget.onCancel,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  side: const BorderSide(color: kErrorColor),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  'Cancel Request',
                  style: Styles.textStyle14.copyWith(color: kErrorColor),
                ),
              ),
            )
          else if (status == 'success' || status == 'sent')
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isPdfLoading ? null : _viewPdf,
                style: ElevatedButton.styleFrom(
                  backgroundColor: kPrimaryColor,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: isPdfLoading 
                  ? const SizedBox(
                      width: 20, 
                      height: 20, 
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                    )
                  : Text(
                      'View Report',
                      style: Styles.textStyle14.copyWith(color: Colors.white),
                    ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    switch (status) {
      case 'success':
      case 'sent':
        color = Colors.green;
        break;
      case 'pending':
        color = Colors.orange;
        break;
      case 'cancelled':
      case 'rejected':
        color = kGreyColor;
        break;
      default:
        color = kPrimaryColor;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status.toUpperCase(),
        style: Styles.textStyle12.copyWith(color: color, fontWeight: FontWeight.bold),
      ),
    );
  }
}
