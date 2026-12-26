import 'package:fix_my_city_ui/core/utilities/getters.dart';
import 'package:fix_my_city_ui/features/admin/data/models/admin_models.dart';

class AdminRepository {
  const AdminRepository();

  static final List<ReportType> _issues = [
    const ReportType(
      'أضرار الطرق والحفر',
      'ROAD',
      'الحفر وتلف طبقة الإسفلت.',
      id: 1,
    ),
    const ReportType(
      'أضرار الأرصفة',
      'SIDEWALK',
      'تلف الأرصفة وممرات المشاة.',
      id: 2,
    ),
    const ReportType(
      'النظافة العامة',
      'CLEAN',
      'النفايات ومخلفات البناء.',
      id: 3,
    ),
    const ReportType('الإنارة العامة', 'LIGHT', 'أعطال أعمدة الإنارة.', id: 4),
  ];

  static final List<Department> _organizations = [
    Department(
      id: 1,
      name: 'مديرية الأشغال العامة',
      description: 'مسؤولة عن الطرق والأرصفة.',
      manager: 'مدير تجريبي',
      active: true,
      supportedIssuesCount: 2,
      regions: [2],
      issues: _issues.take(2).toList(),
    ),
    Department(
      id: 2,
      name: 'دائرة النظافة والبيئة',
      description: 'مسؤولة عن النظافة العامة.',
      manager: 'مدير تجريبي',
      active: true,
      supportedIssuesCount: 1,
      regions: [2],
      issues: [_issues[2]],
    ),
    Department(
      id: 3,
      name: 'دائرة الكهرباء والإنارة',
      description: 'مسؤولة عن الإنارة العامة.',
      manager: 'مدير تجريبي',
      active: true,
      supportedIssuesCount: 1,
      regions: [2],
      issues: [_issues[3]],
    ),
  ];

  // بيانات تجريبية بإحداثيات تقريبية ومعرفات رقمية.
  // لا تمثل بلاغات حقيقية. ستستبدل بنتيجة استدعاء الـ API.
  static const _reports = <_MockReport>[
    _MockReport(
      id: 'FMC-2026-1042',
      organizationId: 1,
      status: 0,
      title: 'حفرة في الشارع الرئيسي',
      location: 'وسط الزرقاء',
      latitude: 32.0720,
      longitude: 36.0920,
      date: '2026-11-15',
    ),
    _MockReport(
      id: 'FMC-2026-1038',
      organizationId: 2,
      status: 3,
      title: 'تراكم النفايات',
      location: 'وسط الزرقاء',
      latitude: 32.0722,
      longitude: 36.0922,
      date: '2026-11-14',
    ),
    _MockReport(
      id: 'FMC-2026-1021',
      organizationId: 3,
      status: 4,
      title: 'تعطل أعمدة الإنارة',
      location: 'وسط الزرقاء',
      latitude: 32.0724,
      longitude: 36.0924,
      date: '2026-11-13',
    ),
    _MockReport(
      id: 'FMC-2026-1043',
      organizationId: 1,
      status: 1,
      title: 'تلف في الرصيف',
      location: 'وسط الزرقاء',
      latitude: 32.0718,
      longitude: 36.0921,
      date: '2026-11-16',
    ),
    _MockReport(
      id: 'FMC-2026-1044',
      organizationId: 2,
      status: 5,
      title: 'مخلفات بناء',
      location: 'الرصيفة',
      latitude: 32.0180,
      longitude: 36.0460,
      date: '2026-11-15',
    ),
    _MockReport(
      id: 'FMC-2026-1045',
      organizationId: 1,
      status: 3,
      title: 'تشققات في الطريق',
      location: 'الرصيفة',
      latitude: 32.0182,
      longitude: 36.0462,
      date: '2026-11-16',
    ),
    _MockReport(
      id: 'FMC-2026-1046',
      organizationId: 3,
      status: 1,
      title: 'عمود إنارة لا يعمل',
      location: 'الرصيفة',
      latitude: 32.0184,
      longitude: 36.0461,
      date: '2026-11-17',
    ),
    _MockReport(
      id: 'FMC-2026-1047',
      organizationId: 1,
      status: 4,
      title: 'هبوط في الطريق',
      location: 'الهاشمية',
      latitude: 32.1320,
      longitude: 36.1130,
      date: '2026-11-15',
    ),
    _MockReport(
      id: 'FMC-2026-1048',
      organizationId: 2,
      status: 0,
      title: 'حاوية نفايات متضررة',
      location: 'الهاشمية',
      latitude: 32.1322,
      longitude: 36.1131,
      date: '2026-11-17',
    ),
    _MockReport(
      id: 'FMC-2026-1049',
      organizationId: 1,
      status: 3,
      title: 'تضرر حاجز الطريق',
      location: 'الهاشمية',
      latitude: 32.1324,
      longitude: 36.1132,
      date: '2026-11-18',
    ),
    _MockReport(
      id: 'FMC-2026-1050',
      organizationId: 3,
      status: 0,
      title: 'ضعف الإنارة العامة',
      location: 'الأزرق',
      latitude: 31.8330,
      longitude: 36.8260,
      date: '2026-11-18',
    ),
    _MockReport(
      id: 'FMC-2026-1051',
      organizationId: 2,
      status: 4,
      title: 'إزالة مخلفات الطريق',
      location: 'الأزرق',
      latitude: 31.8340,
      longitude: 36.8270,
      date: '2026-11-19',
    ),
  ];

  // محاكاة API البلاغات العامة.
  // جميع الفلاتر تعتمد على المعرفات، وليس النصوص المعروضة في الخريطة.
  Future<List<CityReport>> getReports({
    int page = 1,
    int size = 20,
    int? status,
    int? organizationId,
  }) async {
    if (page < 1 || size < 1) {
      throw ArgumentError('رقم الصفحة وحجمها يجب أن يكونا أكبر من صفر.');
    }

    final filtered = _reports.where((report) {
      return (status == null || report.status == status) &&
          (organizationId == null || report.organizationId == organizationId);
    });

    return filtered.skip((page - 1) * size).take(size).map((report) {
      final organization = _organizations
          .where((item) => item.id == report.organizationId)
          .firstOrNull;

      return CityReport(
        report.id,
        report.title,
        organization?.name ?? 'غير محدد',
        Getters.reportStatusLabel(report.status),
        report.location,
        report.date,
        latitude: report.latitude,
        longitude: report.longitude,
      );
    }).toList();
  }

  Future<List<Department>> getOrganizations({
    int page = 1,
    int size = 20,
    int? region,
  }) async {
    final rows = region == null
        ? _organizations
        : _organizations.where((x) => x.regions.contains(region)).toList();
    return rows.skip((page - 1) * size).take(size).toList();
  }

  Future<Department> getOrganization(Department row) async =>
      _organizations.where((x) => x.id == row.id).firstOrNull ?? row;

  Future<void> createOrganization({
    required String name,
    required String description,
    required List<int> regions,
    required List<int> issueIds,
    String? managerId,
  }) async {
    final issues = _issues.where((x) => issueIds.contains(x.id)).toList();
    final id =
        _organizations.map((x) => x.id).fold<int>(0, (a, b) => a > b ? a : b) +
        1;
    _organizations.add(
      Department(
        id: id,
        name: name.trim(),
        description: description.trim(),
        manager: managerId == null ? 'غير معيّن' : 'مدير تجريبي',
        active: true,
        supportedIssuesCount: issues.length,
        regions: regions,
        issues: issues,
      ),
    );
  }

  Future<void> updateOrganization(
    int id, {
    required String name,
    required String description,
    required List<int> regions,
    required List<int> issueIds,
  }) async {
    final i = _organizations.indexWhere((x) => x.id == id);
    if (i < 0) return;
    final issues = _issues.where((x) => issueIds.contains(x.id)).toList();
    final old = _organizations[i];
    _organizations[i] = Department(
      id: id,
      name: name.trim(),
      description: description.trim(),
      manager: old.manager,
      active: old.active,
      supportedIssuesCount: issues.length,
      regions: regions,
      issues: issues,
    );
  }

  Future<OrganizationManager?> searchUserByNationalId(String nationalId) async {
    // final result = await _api.get(
    //   '/api/Admin/users/search',
    //   query: {'nationalId': nationalId.trim()},
    // );

    // if (result['data'] == null) return null;

    // return OrganizationManager.fromJson(_object(result));
    return null;
  }

  Future<void> setOrganizationStatus(int id, bool active) async {
    final i = _organizations.indexWhere((x) => x.id == id);
    if (i >= 0) _organizations[i] = _organizations[i].withActive(active);
  }

  Future<List<ReportType>> getIssues({int page = 1, int size = 20}) async =>
      _issues.skip((page - 1) * size).take(size).toList();

  Future<List<ReportType>> getAllIssues() async => List.unmodifiable(_issues);

  Future<ReportType> getIssue(int id) async =>
      _issues.where((x) => x.id == id).firstOrNull ??
      (throw StateError('نوع المشكلة غير موجود.'));

  Future<void> createIssue(String name, String code, String description) async {
    final id =
        _issues.map((x) => x.id).fold<int>(0, (a, b) => a > b ? a : b) + 1;
    _issues.add(
      ReportType(name.trim(), code.trim(), description.trim(), id: id),
    );
  }

  Future<void> updateIssue(
    int id,
    String name,
    String code,
    String description,
  ) async {
    final i = _issues.indexWhere((x) => x.id == id);
    if (i >= 0) {
      _issues[i] = ReportType(
        name.trim(),
        code.trim(),
        description.trim(),
        id: id,
      );
    }
  }

  Future<OrganizationManager?> getManager(int id) async =>
      const OrganizationManager(
        'demo-manager',
        'مدير تجريبي',
        '0790000000',
        'manager@fixmycity.local',
      );

  Future<void> addManager(int organizationId, String managerId) async {}
  Future<void> removeManager(int organizationId, String managerId) async {}
}

// نموذج داخلي للبيانات التجريبية يحافظ على رقم الحالة ومعرف المؤسسة.
class _MockReport {
  const _MockReport({
    required this.id,
    required this.organizationId,
    required this.status,
    required this.title,
    required this.location,
    required this.latitude,
    required this.longitude,
    required this.date,
  });

  final String id;
  final int organizationId;
  final int status;
  final String title;
  final String location;
  final double latitude;
  final double longitude;
  final String date;
}
