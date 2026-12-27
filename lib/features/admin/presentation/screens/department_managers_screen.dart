// عرض مسؤول المؤسسة والبحث عن مسؤول جديد وإدارة تعيينه.
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_ui/core/theme/app_colors.dart';
import 'package:fix_my_city_ui/core/theme/app_spacing.dart';
import 'package:fix_my_city_ui/core/widgets/app_bar.dart';
import 'package:fix_my_city_ui/features/admin/data/models/admin_models.dart';
import 'package:fix_my_city_ui/repositories/admin_repository.dart';

class DepartmentManagersScreen extends StatefulWidget {
  const DepartmentManagersScreen({
    super.key,
    required this.department,
    this.repository = const AdminRepository(),
  });

  final Department department;
  final AdminRepository repository;

  @override
  State<DepartmentManagersScreen> createState() =>
      _DepartmentManagersScreenState();
}

class _DepartmentManagersScreenState extends State<DepartmentManagersScreen> {
  final _nationalIdController = TextEditingController();
  late Future<List<OrganizationManager>> _managers;
  OrganizationManager? _searchedManager;
  bool _searching = false;
  bool _saving = false;
  String? _searchError;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  @override
  void dispose() {
    _nationalIdController.dispose();
    super.dispose();
  }

  void _reload() {
    _managers = widget.repository.getManagers(widget.department.id);
  }

  Future<void> _searchManager() async {
    final nationalId = _nationalIdController.text.trim();
    if (!RegExp(r'^\d{9}$').hasMatch(nationalId)) {
      setState(() {
        _searchedManager = null;
        _searchError = 'أدخل الرقم الوطني المكوّن من 9 أرقام.';
      });
      return;
    }

    setState(() {
      _searching = true;
      _searchedManager = null;
      _searchError = null;
    });

    try {
      final manager =
          await widget.repository.searchManagerByNationalId(nationalId);
      if (!mounted) return;
      setState(() {
        _searchedManager = manager;
        if (manager == null) {
          _searchError = 'لم يتم العثور على مستخدم بهذه البيانات.';
        }
      });
    } catch (error) {
      if (mounted) setState(() => _searchError = error.toString());
    } finally {
      if (mounted) setState(() => _searching = false);
    }
  }

  Future<void> _assignManager() async {
    final manager = _searchedManager;
    if (manager == null || _saving) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد تعيين المسؤول'),
        content: Text(
          'هل تريد تعيين ${manager.fullName} مسؤولاً لهذه المؤسسة؟',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('تأكيد التعيين'),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true || _saving) return;
    setState(() => _saving = true);

    try {
      final currentManager =
          await widget.repository.getManager(widget.department.id);
      if (currentManager != null) {
        if (!mounted) return;
        setState(() {
          _searchedManager = null;
          _nationalIdController.clear();
          _reload();
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('يوجد مسؤول معيّن لهذه المؤسسة بالفعل.'),
          ),
        );
        return;
      }

      await widget.repository.addManager(widget.department.id, manager.userId);
      if (!mounted) return;
      setState(() {
        _searchedManager = null;
        _searchError = null;
        _nationalIdController.clear();
        _reload();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم تعيين المسؤول بنجاح.')),
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.toString())),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _remove(OrganizationManager manager) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إلغاء تعيين المسؤول'),
        content: Text(
          'هل تريد إلغاء تعيين ${manager.fullName} من هذه المؤسسة؟',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('تأكيد'),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true || _saving) return;
    setState(() => _saving = true);
    try {
      await widget.repository.removeManager(widget.department.id, manager.userId);
      if (!mounted) return;
      setState(() {
        _searchedManager = null;
        _reload();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم إلغاء تعيين المسؤول.')),
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.toString())),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _buildSearchForm() => Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'تعيين مسؤول جديد',
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: AppColors.navy,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              const Text(
                'ابحث باستخدام الرقم الوطني للمستخدم، ثم راجع اسمه قبل تأكيد التعيين.',
                textAlign: TextAlign.right,
                style: TextStyle(color: AppColors.text, height: 1.5),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _nationalIdController,
                enabled: !_searching && !_saving,
                keyboardType: TextInputType.number,
                textDirection: TextDirection.ltr,
                textAlign: TextAlign.right,
                maxLength: 9,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(9),
                ],
                decoration: const InputDecoration(
                  labelText: 'الرقم الوطني',
                  hintText: 'أدخل 9 أرقام',
                  counterText: '',
                  border: OutlineInputBorder(),
                ),
                onChanged: (_) {
                  if (_searchError != null || _searchedManager != null) {
                    setState(() {
                      _searchError = null;
                      _searchedManager = null;
                    });
                  }
                },
                onSubmitted: (_) => _searchManager(),
              ),
              if (_searchError != null) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  _searchError!,
                  textAlign: TextAlign.right,
                  style: const TextStyle(color: AppColors.error),
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              FilledButton.icon(
                onPressed: _searching || _saving ? null : _searchManager,
                icon: _searching
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.search),
                label: Text(_searching ? 'جارٍ البحث...' : 'بحث عن المستخدم'),
              ),
              if (_searchedManager != null) ...[
                const SizedBox(height: AppSpacing.md),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'المستخدم الذي تم العثور عليه',
                        textAlign: TextAlign.right,
                        style: TextStyle(color: AppColors.text),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        _searchedManager!.fullName,
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          color: AppColors.navy,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      FilledButton.icon(
                        onPressed: _saving ? null : _assignManager,
                        icon: const Icon(Icons.person_add_alt_1),
                        label: const Text('تأكيد تعيين المسؤول'),
                      ),
                    ],
                  ),
                ),
              ],
              if (_saving) ...[
                const SizedBox(height: AppSpacing.md),
                const LinearProgressIndicator(),
              ],
            ],
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppHeader(title: 'مسؤول المؤسسة'),
      body: FutureBuilder<List<OrganizationManager>>(
        future: _managers,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(snapshot.error.toString()),
                  TextButton(
                    onPressed: () => setState(_reload),
                    child: const Text('إعادة المحاولة'),
                  ),
                ],
              ),
            );
          }

          final managers = snapshot.data ?? const <OrganizationManager>[];
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.page),
            children: [
              Text(
                widget.department.name,
                textAlign: TextAlign.right,
                style: const TextStyle(
                  color: AppColors.navy,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              if (managers.isEmpty) ...[
                const _ManagerMessage(
                  message: 'لم يتم تعيين مسؤول لهذه المؤسسة بعد.',
                ),
                const SizedBox(height: AppSpacing.md),
                _buildSearchForm(),
              ] else ...[
                for (final manager in managers)
                  Card(
                    margin: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            manager.fullName,
                            textAlign: TextAlign.right,
                            style: const TextStyle(
                              color: AppColors.navy,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (manager.phoneNumber != null) ...[
                            const SizedBox(height: AppSpacing.xs),
                            Text(manager.phoneNumber!, textAlign: TextAlign.right),
                          ],
                          if (manager.email != null) ...[
                            const SizedBox(height: AppSpacing.xs),
                            Text(manager.email!, textAlign: TextAlign.right),
                          ],
                          const SizedBox(height: AppSpacing.md),
                          OutlinedButton.icon(
                            onPressed: _saving ? null : () => _remove(manager),
                            icon: const Icon(Icons.person_remove_outlined),
                            label: const Text('إلغاء تعيين المسؤول'),
                          ),
                        ],
                      ),
                    ),
                  ),
                if (_saving) const LinearProgressIndicator(),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _ManagerMessage extends StatelessWidget {
  const _ManagerMessage({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Text(
          message,
          textAlign: TextAlign.right,
          style: const TextStyle(color: AppColors.text, height: 1.5),
        ),
      );
}
