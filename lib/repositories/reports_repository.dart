import 'dart:typed_data';

import 'package:latlong2/latlong.dart';
import 'package:fix_my_city_ui/core/testing/local_report_store.dart';
import 'package:fix_my_city_ui/core/testing/test_data_loader.dart';
import 'package:fix_my_city_ui/features/report_creation/data/models/creation_options.dart';
import 'package:fix_my_city_ui/features/reports/data/models/report_statistics.dart';
import 'package:fix_my_city_ui/features/reports/data/models/user_report_list_item.dart';
export 'package:fix_my_city_ui/features/report_creation/data/models/creation_options.dart';
export 'package:fix_my_city_ui/features/reports/data/models/user_report_list_item.dart';

class ReportRepository {
  const ReportRepository();
  Future<CreationOptions> getCreationOptions(LatLng location) async {
    const orgs = [
      OrganizationOption(1, 'مديرية الأشغال العامة'),
      OrganizationOption(2, 'دائرة النظافة والبيئة'),
      OrganizationOption(3, 'دائرة الكهرباء والإنارة'),
    ];
    const issues = [
      IssueOption(1, 1, 'أضرار الطرق والحفر'),
      IssueOption(2, 1, 'أضرار الأرصفة'),
      IssueOption(3, 2, 'النظافة العامة'),
      IssueOption(4, 3, 'الإنارة العامة'),
    ];
    return const CreationOptions(orgs, issues, 2);
  }

  Future<String> createReport({
    required OrganizationOption organization,
    required IssueOption issue,
    required LatLng location,
    required String description,
    required String imagePath,
  }) async {
    final id = 'FMC-DEMO-${DateTime.now().millisecondsSinceEpoch}';
    LocalReportStore.add({
      'id': id,
      'trackingNumber': id,
      'title': issue.name,
      'category': issue.name,
      'issueType': issue.id,
      'organizationName': organization.name,
      'department': organization.name,
      'location':
          '${location.latitude.toStringAsFixed(5)}, ${location.longitude.toStringAsFixed(5)}',
      'date': DateTime.now().toIso8601String(),
      'createdAt': DateTime.now().toIso8601String(),
      'status': 'قيد المراجعة',
      'description': description,
      'attachments': [
        {'path': imagePath},
      ],
    });
    return id;
  }

  Future<List<UserReportListItem>> getMyReports({
    required int page,
    int size = 10,
  }) async {
    final rows = await _allReports();
    return rows
        .skip((page - 1) * size)
        .take(size)
        .map(
          (r) => UserReportListItem(
            id: r['id'].toString(),
            trackingNumber: (r['trackingNumber'] ?? r['id']).toString(),
            issueTypeId: int.tryParse(r['issueType']?.toString() ?? '') ?? 1,
            organizationName: (r['organizationName'] ?? '').toString(),
            status: r['status']?.toString() ?? 'قيد المراجعة',
            createdAt: DateTime.tryParse(
              (r['createdAt'] ?? r['date'] ?? '').toString(),
            ),
          ),
        )
        .toList();
  }

  Future<Map<String, dynamic>> getDetails(String id) async {
    final rows = await _allReports();
    final r = rows.where((x) => x['id'].toString() == id).firstOrNull;
    if (r == null) throw StateError('البلاغ غير موجود في البيانات التجريبية.');
    return {
      ...r,
      'trackingNumber': r['trackingNumber'] ?? r['id'],
      'issueType': r['category'] ?? r['issueType'] ?? '',
      'organizationName': r['department'] ?? '',
      'attachments': r['attachments'] ?? [],
    };
  }

  Future<List<Map<String, dynamic>>> getHistory(String id) async => [
    {
      'status': 'تم استلام البلاغ',
      'createdAt': '2026-11-15T10:30:00',
      'notes': 'تم تسجيل البلاغ محلياً.',
    },
    {
      'status': 'قيد المراجعة',
      'createdAt': '2026-11-15T11:00:00',
      'notes': 'بانتظار مراجعة الجهة المختصة.',
    },
  ];
  Future<Uint8List> getAttachment(String reportId, String imageName) async =>
      Uint8List(0);
  Future<void> updateStatus(String id, int status, String notes) async {}
  Future<ReportStatistics> getStatistics() async {
    final rows = await _allReports();
    final resolved = rows.where((r) => r['status'] == 'تم الحل').length;
    final rejected = rows.where((r) => r['status'] == 'مرفوض').length;
    final pending = rows.where((r) => r['status'] == 'قيد المراجعة').length;
    return ReportStatistics(
      totalReports: rows.length,
      completedReports: resolved,
      rejectedReports: rejected,
      underreviewReports: pending,
      inprogressReports: rows.length - resolved - rejected - pending,
    );
  }

  Future<List<Map<String, dynamic>>> _allReports() async {
    final samples = await TestDataLoader.loadList('reports.json');
    return [
      ...LocalReportStore.reports,
      ...samples.map(
        (r) => {
          ...r,
          'trackingNumber': r['id'],
          'issueType': 1,
          'organizationName': (r['organizationName'] ?? 'مديرية الأشغال العامة')
              .toString(),
          'createdAt': r['date'],
          'attachments': [],
        },
      ),
    ];
  }
}
