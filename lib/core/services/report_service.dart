import 'supabase_client.dart';
import '../models/models.dart';

class ReportService {
  // ── Fetch reports ─────────────────────────────────────────────────────────

  /// Admin: all reports. Faculty/Student: only their own scope.
  static Future<List<Report>> fetchAll({String? scopeRole}) async {
    var query = sb.from('reports').select();

    if (scopeRole != null && scopeRole != 'admin') {
      query = query.eq('scope_role', scopeRole);
    }

    final data = await query.order('created_at', ascending: false);
    return data.map((r) => Report.fromMap(r)).toList();
  }

  // ── Create report record ──────────────────────────────────────────────────

  /// Inserts a new report row (status = 'Processing').
  /// Returns the created report with its generated id.
  static Future<Report> create({
    required String name,
    required String reportType,
    required String dateRange,
    required String format,
    required Map<String, dynamic> metrics,
    required String scopeRole,
    required String generatedByUuid,
  }) async {
    final report = Report(
      name: name,
      reportType: reportType,
      dateRange: dateRange,
      format: format,
      status: 'Processing',
      metrics: metrics,
      scopeRole: scopeRole,
      generatedByUuid: generatedByUuid,
    );

    final data = await sb
        .from('reports')
        .insert(report.toMap())
        .select()
        .single();
    return Report.fromMap(data);
  }

  /// Mark a report as Ready (call after file is generated / uploaded).
  static Future<void> markReady({
    required int reportId,
    required String fileUrl,
  }) async {
    await sb
        .from('reports')
        .update({'status': 'Ready', 'file_url': fileUrl})
        .eq('report_id', reportId);
  }

  // ── Delete ────────────────────────────────────────────────────────────────

  static Future<void> delete(int reportId) async {
    await sb.from('reports').delete().eq('report_id', reportId);
  }
}

// ── Certificates ──────────────────────────────────────────────────────────────

class CertificateService {
  static Future<Certificate> create({
    required String recipientId,
    required String awardType,
    required String issuedBy,
    String? fileUrl,
  }) async {
    final cert = Certificate(
      recipientId: recipientId,
      awardType: awardType,
      issuedBy: issuedBy,
      fileUrl: fileUrl,
    );

    final data = await sb
        .from('certificates')
        .insert(cert.toMap())
        .select()
        .single();
    return Certificate.fromMap(data);
  }

  static Future<List<Certificate>> fetchForUser(String userUuid) async {
    final data = await sb
        .from('certificates')
        .select()
        .eq('recipient_id', userUuid)
        .order('created_at', ascending: false);
    return (data as List)
        .map((r) => Certificate.fromMap(r as Map<String, dynamic>))
        .toList();
  }
}
