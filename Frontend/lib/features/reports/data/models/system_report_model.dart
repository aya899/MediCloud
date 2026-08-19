/// Represents a single system-generated report fetched from the
/// `get_all_system_reports_json` Supabase RPC function.
///
/// JSON shape:
/// ```json
/// {
///   "id": 42,
///   "title": "Weekly Connectivity Audit",
///   "report_type": "weekly_connectivity_audit",
///   "recipient_role": "hospital",
///   "recipient_id": "AINSHAMS-SPEC",
///   "pdf_url": "https://.../report.pdf",
///   "is_read": false,
///   "read_at": null,
///   "report_date": "2026-05-08",
///   "created_at": "2026-05-08T14:30:00Z",
///   "report_to": ["uuid1", "uuid2"]
/// }
/// ```
class SystemReportModel {
  final int id;
  final String title;
  final String reportType;
  final String recipientRole;
  final String recipientId;
  final String pdfUrl;
  final bool isRead;
  final DateTime? readAt;
  final DateTime reportDate;
  final DateTime createdAt;
  final List<String> reportTo;

  const SystemReportModel({
    required this.id,
    required this.title,
    required this.reportType,
    required this.recipientRole,
    required this.recipientId,
    required this.pdfUrl,
    required this.isRead,
    this.readAt,
    required this.reportDate,
    required this.createdAt,
    required this.reportTo,
  });

  // ── JSON Parsing ──────────────────────────────────────────

  factory SystemReportModel.fromJson(Map<String, dynamic> json) {
    return SystemReportModel(
      id: _parseInt(json['id']),
      title: json['title']?.toString() ?? 'Untitled Report',
      reportType: json['report_type']?.toString() ?? 'unknown',
      recipientRole: json['recipient_role']?.toString() ?? 'unknown',
      recipientId: json['recipient_id']?.toString() ?? '',
      pdfUrl: json['pdf_url']?.toString() ?? '',
      isRead: json['is_read'] == true,
      readAt: _parseDateNullable(json['read_at']),
      reportDate: _parseDate(json['report_date']),
      createdAt: _parseDate(json['created_at']),
      reportTo: (json['report_to'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
    );
  }

  // ── Display Helpers ───────────────────────────────────────

  /// Converts snake_case `report_type` to a human-readable Title Case string.
  ///
  /// Example: `"weekly_connectivity_audit"` → `"Weekly Connectivity Audit"`
  String get displayName {
    if (title.isNotEmpty && title != 'Untitled Report') {
      return title;
    }
    if (reportType.isEmpty) return 'Unknown Report';
    return reportType
        .split('_')
        .map((w) => w.isEmpty ? '' : '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }

  /// Formatted date string for card display, e.g. "8 May 2026".
  String get formattedDate {
    const months = [
      '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${reportDate.day} ${months[reportDate.month]} ${reportDate.year}';
  }

  // ── Private Parsing Utilities ─────────────────────────────

  static int _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  static DateTime _parseDate(dynamic value) {
    if (value == null) return DateTime.now();
    if (value is DateTime) return value;
    return DateTime.tryParse(value.toString()) ?? DateTime.now();
  }

  static DateTime? _parseDateNullable(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    return DateTime.tryParse(value.toString());
  }
}
