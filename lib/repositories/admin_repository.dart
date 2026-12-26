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
    if (i >= 0)
      _issues[i] = ReportType(
        name.trim(),
        code.trim(),
        description.trim(),
        id: id,
      );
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
