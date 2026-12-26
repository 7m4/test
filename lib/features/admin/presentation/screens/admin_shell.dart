// واجهة مدير النظام؛ تنظم التبويبات وتعرض الشاشات الإدارية.
import 'package:fix_my_city_ui/repositories/admin_repository.dart';
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_ui/features/admin/data/models/admin_models.dart';
import 'package:fix_my_city_ui/features/admin/presentation/screens/dashboard_screen.dart';
import 'package:fix_my_city_ui/features/admin/presentation/screens/department_details_screen.dart';
import 'package:fix_my_city_ui/features/admin/presentation/screens/department_form_screen.dart';
import 'package:fix_my_city_ui/features/admin/presentation/screens/departments_screen.dart';
import 'package:fix_my_city_ui/features/admin/presentation/screens/report_type_form_screen.dart';
import 'package:fix_my_city_ui/features/admin/presentation/screens/report_types_screen.dart';
import 'package:fix_my_city_ui/features/admin/presentation/screens/reports_map_screen.dart';
import 'package:fix_my_city_ui/features/home/presentation/screens/profile_screen.dart';
import 'package:fix_my_city_ui/features/reports/presentation/screens/report_details_screen.dart';

class AdminShell extends StatefulWidget {
  const AdminShell({super.key, this.repository = const AdminRepository()});

  final AdminRepository repository;

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _tab = 0;

  final _departments = <Department>[];

  // بيانات الخريطة مستقلة عن بيانات إدارة الأقسام.
  final _mapReports = <CityReport>[];
  int? _mapStatus;
  int? _mapOrganizationId;
  bool _mapLoading = false;
  String? _mapError;
  int _mapRevision = 0;

  int _page = 1;
  bool _hasMore = true;
  bool _loading = true;
  bool _changingStatus = false;
  bool _editing = false;

  String? _error;

  static const _size = 20;
  int _revision = 0;

  bool get _busy => _loading || _changingStatus || _editing;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _openReportDetails(CityReport report) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ReportDetailsScreen(report: {'id': report.id}),
      ),
    );
  }

  // تحميل بلاغات الخريطة من الخادم حسب الفلاتر المختارة.
  Future<void> _loadMapReports() async {
    final revision = ++_mapRevision;
    final status = _mapStatus;
    final organizationId = _mapOrganizationId;

    setState(() {
      _mapLoading = true;
      _mapError = null;
      _mapReports.clear();
    });

    try {
      final reports = <CityReport>[];
      final ids = <String>{};
      int page = 1;

      while (true) {
        final rows = await widget.repository.getReports(
          page: page,
          size: _size,
          status: status,
          organizationId: organizationId,
        );

        if (!mounted || revision != _mapRevision) return;

        final previousCount = reports.length;
        reports.addAll(rows.where((report) => ids.add(report.id)));

        // منع تكرار الطلب بلا نهاية إذا أعاد الخادم الصفحة نفسها.
        if (rows.length < _size || reports.length == previousCount) {
          break;
        }

        page++;
      }

      setState(() {
        _mapReports.addAll(reports);
      });
    } catch (error) {
      if (mounted && revision == _mapRevision) {
        setState(() {
          _mapError = error.toString();
        });

        _showMessage(error.toString());
      }
    } finally {
      if (mounted && revision == _mapRevision) {
        setState(() {
          _mapLoading = false;
        });
      }
    }
  }

  // تحميل الأقسام من الخادم
  Future<void> _load({bool next = false}) async {
    final revision = ++_revision;
    final page = next ? _page + 1 : 1;

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final rows = await widget.repository.getOrganizations(
        page: page,
        size: _size,
      );

      if (!mounted || revision != _revision) return;

      setState(() {
        if (!next) {
          _departments.clear();
        }

        _departments.addAll(rows);
        _page = page;
        _hasMore = rows.length == _size;
      });
    } catch (error) {
      if (mounted && revision == _revision) {
        setState(() {
          _error = error.toString();
        });
      }
    } finally {
      if (mounted && revision == _revision) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  // التنقل بين التبويبات
  void _selectTab(int index) {
    if (_tab == index) return;

    setState(() {
      _tab = index;
    });

    if (index == 2) {
      _loadMapReports();
    }
  }

  // إضافة قسم جديد
  Future<void> _createDepartment() async {
    if (_busy) return;

    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(
        builder: (_) => DepartmentFormScreen(repository: widget.repository),
      ),
    );

    if (mounted && saved == true) {
      await _load();
    }
  }

  // عرض تفاصيل القسم
  Future<void> _openDepartment(Department department) async {
    if (_busy) return;

    await Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => DepartmentDetailsScreen(
          row: department,
          repository: widget.repository,
        ),
      ),
    );

    if (mounted) {
      await _load();
    }
  }

  // تعديل بيانات القسم
  Future<void> _editDepartment(Department department) async {
    if (_busy) return;

    setState(() => _editing = true);

    try {
      final details = await widget.repository.getOrganization(department);

      if (!mounted) return;

      final saved = await Navigator.push<bool>(
        context,
        MaterialPageRoute<bool>(
          builder: (_) => DepartmentFormScreen(
            existing: details,
            repository: widget.repository,
          ),
        ),
      );

      if (mounted && saved == true) {
        await _load();
      }
    } catch (error) {
      if (mounted) {
        _showMessage(error.toString());
      }
    } finally {
      if (mounted) {
        setState(() => _editing = false);
      }
    }
  }

  // تفعيل أو تعطيل القسم
  Future<void> _toggleDepartmentStatus(Department department) async {
    if (_busy) return;

    setState(() => _changingStatus = true);

    final newStatus = !department.active;
    final action = newStatus ? 'تفعيل القسم' : 'تعطيل القسم';

    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(action),
          content: Text('هل أنت متأكد من $action "${department.name}"؟'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('تأكيد'),
            ),
          ],
        ),
      );

      if (!mounted || confirmed != true) return;

      await widget.repository.setOrganizationStatus(department.id, newStatus);

      if (!mounted) return;

      final index = _departments.indexWhere((item) => item.id == department.id);

      if (index != -1) {
        setState(() {
          _departments[index] = _departments[index].withActive(newStatus);
        });
      }

      _showMessage(newStatus ? 'تم تفعيل القسم بنجاح' : 'تم تعطيل القسم بنجاح');
    } catch (error) {
      if (mounted) {
        _showMessage(error.toString());
      }
    } finally {
      if (mounted) {
        setState(() => _changingStatus = false);
      }
    }
  }

  // إضافة نوع بلاغ
  Future<void> _createType() async {
    await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(
        builder: (_) => ReportTypeFormScreen(repository: widget.repository),
      ),
    );
  }

  // عرض أنواع البلاغات
  void _openTypes() {
    Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => ReportTypesScreen(repository: widget.repository),
      ),
    );
  }

  // عرض رسائل النجاح والأخطاء
  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      // الصفحة الرئيسية
      DashboardScreen(
        total: null,
        solved: null,
        departments: _departments,
        onAddDepartment: _busy ? null : _createDepartment,
        onAddType: _createType,
        onOpenTypes: _openTypes,
        onOpenMap: () => _selectTab(2),
        onOpenDepartments: () => _selectTab(1),
      ),

      // إدارة الأقسام
      DepartmentsScreen(
        departments: _departments,
        onAdd: _busy ? null : _createDepartment,
        onOpen: _busy ? null : _openDepartment,
        onEdit: _busy ? null : _editDepartment,
        onToggleStatus: _busy ? null : _toggleDepartmentStatus,
        onRefresh: _busy ? null : () => _load(),
        loading: _loading,
        error: _error,
        onLoadMore:
            !_busy && _error == null && _hasMore && _departments.isNotEmpty
            ? () => _load(next: true)
            : null,
      ),

      // خريطة البلاغات العامة
      ReportsMapScreen(
        reports: _mapReports,
        departments: _departments,
        available: !_mapLoading && _mapError == null,
        onReportTap: _openReportDetails,
        onStatusChanged: (status) {
          _mapStatus = status;
          _loadMapReports();
        },
        onOrganizationChanged: (id) {
          _mapOrganizationId = id;
          _loadMapReports();
        },
      ),

      // الحساب الشخصي
      const ProfileScreen(),
    ];

    return Scaffold(
      body: SafeArea(
        top: false,
        child: IndexedStack(index: _tab, children: pages),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: _selectTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'الرئيسية',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_balance_outlined),
            selectedIcon: Icon(Icons.account_balance),
            label: 'الأقسام',
          ),
          NavigationDestination(
            icon: Icon(Icons.map_outlined),
            selectedIcon: Icon(Icons.map),
            label: 'الخريطة',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'حسابي',
          ),
        ],
      ),
    );
  }
}
