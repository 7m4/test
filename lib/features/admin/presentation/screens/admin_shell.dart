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

      // خريطة البلاغات
      // const ReportsMapScreen(
      //   reports: [],
      //   departments: [],
      //   onReportTap: null,
      //   available: false,
      // ),
      ReportsMapScreen(
        reports: [
          // عمان - تجمع 5 بلاغات
          CityReport(
            'FMC-1001',
            'حفرة في الطريق',
            'قسم الطرق',
            'قيد التنفيذ',
            'عمان - الجبيهة',
            '2026/12/26',
            latitude: 32.0250,
            longitude: 35.8750,
          ),
          CityReport(
            'FMC-1002',
            'تراكم النفايات',
            'قسم النظافة',
            'بانتظار الموافقة',
            'عمان - الجبيهة',
            '2026/12/25',
            latitude: 32.0252,
            longitude: 35.8753,
          ),
          CityReport(
            'FMC-1003',
            'عطل في إنارة الشارع',
            'قسم الإنارة',
            'تم الحل',
            'عمان - الجبيهة',
            '2026/12/24',
            latitude: 32.0254,
            longitude: 35.8755,
          ),
          CityReport(
            'FMC-1004',
            'تسرب مياه',
            'قسم المياه',
            'قيد التنفيذ',
            'عمان - الجبيهة',
            '2026/12/23',
            latitude: 32.0256,
            longitude: 35.8752,
          ),
          CityReport(
            'FMC-1005',
            'تلف الرصيف',
            'قسم الطرق',
            'بانتظار الموافقة',
            'عمان - الجبيهة',
            '2026/12/22',
            latitude: 32.0258,
            longitude: 35.8756,
          ),

          // عمان - بلاغ منفرد
          CityReport(
            'FMC-1006',
            'عطل في إنارة الشارع',
            'قسم الإنارة',
            'تم الحل',
            'عمان - عبدون',
            '2026/12/26',
            latitude: 31.9450,
            longitude: 35.8930,
          ),

          // الزرقاء - تجمع 4 بلاغات
          CityReport(
            'FMC-1007',
            'حفرة في الطريق',
            'قسم الطرق',
            'قيد التنفيذ',
            'الزرقاء - وسط المدينة',
            '2026/12/26',
            latitude: 32.0728,
            longitude: 36.0880,
          ),
          CityReport(
            'FMC-1008',
            'تراكم النفايات',
            'قسم النظافة',
            'بانتظار الموافقة',
            'الزرقاء - وسط المدينة',
            '2026/12/25',
            latitude: 32.0730,
            longitude: 36.0882,
          ),
          CityReport(
            'FMC-1009',
            'تسرب مياه',
            'قسم المياه',
            'تم الحل',
            'الزرقاء - وسط المدينة',
            '2026/12/24',
            latitude: 32.0732,
            longitude: 36.0884,
          ),
          CityReport(
            'FMC-1010',
            'تلف إشارة مرورية',
            'قسم الطرق',
            'قيد التنفيذ',
            'الزرقاء - وسط المدينة',
            '2026/12/23',
            latitude: 32.0734,
            longitude: 36.0881,
          ),

          // الزرقاء - بلاغ منفرد
          CityReport(
            'FMC-1011',
            'تراكم النفايات',
            'قسم النظافة',
            'تم الحل',
            'الزرقاء الجديدة',
            '2026/12/26',
            latitude: 32.0920,
            longitude: 36.1000,
          ),

          // إربد - تجمع 4 بلاغات
          CityReport(
            'FMC-1012',
            'حفرة في الطريق',
            'قسم الطرق',
            'بانتظار الموافقة',
            'إربد - شارع الجامعة',
            '2026/12/26',
            latitude: 32.5390,
            longitude: 35.8540,
          ),
          CityReport(
            'FMC-1013',
            'عطل في الإنارة',
            'قسم الإنارة',
            'قيد التنفيذ',
            'إربد - شارع الجامعة',
            '2026/12/25',
            latitude: 32.5392,
            longitude: 35.8542,
          ),
          CityReport(
            'FMC-1014',
            'تسرب مياه',
            'قسم المياه',
            'تم الحل',
            'إربد - شارع الجامعة',
            '2026/12/24',
            latitude: 32.5394,
            longitude: 35.8544,
          ),
          CityReport(
            'FMC-1015',
            'تلف حاوية نفايات',
            'قسم النظافة',
            'بانتظار الموافقة',
            'إربد - شارع الجامعة',
            '2026/12/23',
            latitude: 32.5396,
            longitude: 35.8541,
          ),

          // العقبة - تجمع 3 بلاغات
          CityReport(
            'FMC-1016',
            'تراكم النفايات',
            'قسم النظافة',
            'قيد التنفيذ',
            'العقبة - وسط المدينة',
            '2026/12/26',
            latitude: 29.5267,
            longitude: 35.0078,
          ),
          CityReport(
            'FMC-1017',
            'عطل في الإنارة',
            'قسم الإنارة',
            'تم الحل',
            'العقبة - وسط المدينة',
            '2026/12/25',
            latitude: 29.5269,
            longitude: 35.0080,
          ),
          CityReport(
            'FMC-1018',
            'تلف الرصيف',
            'قسم الطرق',
            'بانتظار الموافقة',
            'العقبة - وسط المدينة',
            '2026/12/24',
            latitude: 29.5271,
            longitude: 35.0082,
          ),

          // السلط - بلاغ منفرد
          CityReport(
            'FMC-1019',
            'تسرب مياه',
            'قسم المياه',
            'قيد التنفيذ',
            'السلط',
            '2026/12/26',
            latitude: 32.0392,
            longitude: 35.7272,
          ),

          // الكرك - بلاغ منفرد
          CityReport(
            'FMC-1020',
            'حفرة في الطريق',
            'قسم الطرق',
            'تم الحل',
            'الكرك',
            '2026/12/26',
            latitude: 31.1853,
            longitude: 35.7048,
          ),
        ],
        departments: _departments,
        onReportTap: _openReportDetails,
        available: true,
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
