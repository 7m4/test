import 'package:fix_my_city_ui/core/utilities/getters.dart';
import 'package:fix_my_city_ui/features/employee/data/employee_reports_data.dart';

class OrganizationReportRepository {
  const OrganizationReportRepository();
  Future<List<Map<String, dynamic>>> list({
    int page = 1,
    int size = 20,
    int? status,
    List<int>? issueTypeIds,
  }) async {
    var rows = EmployeeReportsData.reports.map(_toMap).toList();

    // الفلترة حسب حالة البلاغ
    if (status != null) {
      rows = rows.where((r) => r['statusCode'] == status).toList();
    }

    // الفلترة حسب أنواع البلاغات المحددة
    if (issueTypeIds != null && issueTypeIds.isNotEmpty) {
      rows = rows
          .where((r) => issueTypeIds.contains(r['issueTypeId']))
          .toList();
    }

    // تقسيم النتائج إلى صفحات
    return rows.skip((page - 1) * size).take(size).toList();
  }

  Future<Map<String, dynamic>> details(String id) async => _toMap(_find(id));
  Future<List<Map<String, dynamic>>> history(String id) async {
    final r = _find(id);
    return [
      {
        'newStatus': 0,
        'actionDate': '2026-11-15T10:30:00',
        'updateNotes': 'تم تسجيل البلاغ محلياً.',
      },
      {
        'newStatus': 1,
        'actionDate': '2026-11-15T11:00:00',
        'updateNotes': 'تمت الموافقة على البلاغ.',
      },
    ];
  }

  Future<List<Map<String, dynamic>>> duplicates(String id) async {
    final r = _find(id);
    return r.possibleDuplicateIds
        .map(
          (x) =>
              EmployeeReportsData.reports.where((v) => v.id == x).firstOrNull,
        )
        .whereType<SampleReport>()
        .map(_toMap)
        .toList();
  }

  Future<void> review(String id, String parentId, bool duplicate) async =>
      _find(id).actionHistory.add(
        duplicate
            ? 'تم تأكيد البلاغ المكرر مع $parentId.'
            : 'تم رفض اقتراح التكرار مع $parentId.',
      );
  Future<void> unlink(String id, String notes) async =>
      _find(id).actionHistory.add('تم فك الربط: ${notes.trim()}');
  Future<void> updateStatus(String id, int status, String notes) async {
    final r = _find(id);
    r.status = Getters.reportStatusLabel(status);
    r.lastUpdated = 'تم التحديث محلياً';
    r.actionHistory.add('تم تحديث الحالة إلى ${r.status}. ${notes.trim()}');
  }

  Future<void> transfer(
    String id,
    int organizationId,
    int issueTypeId,
    String notes,
  ) async {
    final r = _find(id);
    r.department = organizationId == 2
        ? 'قسم النظافة'
        : 'مديرية الأشغال العامة';
    r.actionHistory.add('تم تحويل البلاغ محلياً. ${notes.trim()}');
  }

  SampleReport _find(String id) =>
      EmployeeReportsData.reports.where((r) => r.id == id).firstOrNull ??
      (throw StateError('البلاغ غير موجود في البيانات التجريبية.'));
  Map<String, dynamic> _toMap(SampleReport r) => {
    'id': r.id,
    'trackingNumber': r.trackingNumber ?? r.id,
    'title': r.title,
    'description': r.description,
    'location': r.location,
    'area': r.area,
    'landmark': r.landmark,
    'date': r.date,
    'issueType': r.category,
    'issueTypeName': r.category,
    'issueTypeId': 1,
    'organizationName': r.department,
    'department': r.department,
    'status': r.status,
    'statusCode': _statusCode(r.status),
    'attachments': [],
  };
  int _statusCode(String status) => Getters.reportStatusId(status) ?? 0;
}
