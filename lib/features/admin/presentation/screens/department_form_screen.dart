// نموذج إنشاء أو تعديل الجهة؛ يرسل الداتا بعد التحقق منها.
import 'package:fix_my_city_ui/features/admin/presentation/screens/department_managers_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_ui/core/theme/app_colors.dart';
import 'package:fix_my_city_ui/core/theme/app_spacing.dart';
import 'package:fix_my_city_ui/core/widgets/app_bar.dart';
import 'package:fix_my_city_ui/core/widgets/app_button.dart';
import 'package:fix_my_city_ui/features/admin/data/models/admin_models.dart';
import 'package:fix_my_city_ui/repositories/admin_repository.dart';
import 'package:fix_my_city_ui/features/admin/logic/admin_form_rules.dart';

class DepartmentFormScreen extends StatefulWidget {
  const DepartmentFormScreen({
    super.key,
    this.existing,
    this.repository = const AdminRepository(),
  });
  final Department? existing;
  final AdminRepository repository;

  @override
  State<DepartmentFormScreen> createState() => _DepartmentFormScreenState();
}

class _DepartmentFormScreenState extends State<DepartmentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _description;
  OrganizationManager? _selectedManager;
  late final Set<int> _regions;
  late final Set<int> _issueIds;
  late Future<List<ReportType>> _types;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _name = TextEditingController(text: existing?.name ?? '');
    _description = TextEditingController(text: existing?.description ?? '');
    _regions = {...?existing?.regions};
    _issueIds = {...?existing?.issues.map((issue) => issue.id)};
    _types = widget.repository.getAllIssues();
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _openManagers() async {
    final managers = await Navigator.push<List<OrganizationManager>>(
      context,
      MaterialPageRoute(
        builder: (_) => DepartmentManagersScreen(
          department: widget.existing,
          repository: widget.repository,
          selectedManager: _selectedManager,
          searchUser: widget.repository.searchUserByNationalId,
        ),
      ),
    );

    if (!mounted || managers == null) return;

    setState(() {
      _selectedManager = managers.isEmpty ? null : managers.first;
    });
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    if (_regions.isEmpty || _issueIds.isEmpty) {
      setState(() => _error = 'اختر محافظة واحدة ونوع بلاغ واحد على الأقل.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final existing = widget.existing;
      if (existing == null) {
        await widget.repository.createOrganization(
          name: _name.text,
          description: _description.text,
          regions: _regions.toList()..sort(),
          issueIds: _issueIds.toList()..sort(),
          managerId: _selectedManager?.userId,
        );
      } else {
        await widget.repository.updateOrganization(
          existing.id,
          name: _name.text,
          description: _description.text,
          regions: _regions.toList()..sort(),
          issueIds: _issueIds.toList()..sort(),
        );
      }
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppHeader(
      title: widget.existing == null ? 'إضافة قسم جديد' : 'تعديل القسم',
    ),
    body: FutureBuilder<List<ReportType>>(
      future: _types,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done)
          return const Center(child: CircularProgressIndicator());
        if (snapshot.hasError || !snapshot.hasData) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(snapshot.error?.toString() ?? 'تعذر تحميل أنواع البلاغات'),
                TextButton(
                  onPressed: () =>
                      setState(() => _types = widget.repository.getAllIssues()),
                  child: const Text('إعادة المحاولة'),
                ),
              ],
            ),
          );
        }
        final types = snapshot.data!;
        return Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.gap18),
            children: [
              Text(
                widget.existing == null
                    ? 'أضف قسماً وحدد نطاق عمله'
                    : 'حدّث بيانات القسم وأنواع البلاغات',
                style: const TextStyle(color: AppColors.text),
              ),
              const SizedBox(height: AppSpacing.gap18),
              TextFormField(
                controller: _name,
                enabled: !_saving,
                maxLength: widget.existing == null ? 100 : 150,
                decoration: const InputDecoration(labelText: 'اسم القسم'),
                validator: AdminFormRules.requiredField,
              ),
              const SizedBox(height: AppSpacing.gap10),
              TextFormField(
                controller: _description,
                enabled: !_saving,
                maxLines: 3,
                maxLength: 500,
                decoration: const InputDecoration(labelText: 'وصف القسم'),
                validator: AdminFormRules.requiredField,
              ),
              const SizedBox(height: AppSpacing.gap10),
              const Text(
                'المحافظات التي يغطيها القسم',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Wrap(
                spacing: AppSpacing.gap7,
                children: [
                  for (final region in regionNames.entries)
                    FilterChip(
                      label: Text(region.value),
                      selected: _regions.contains(region.key),
                      onSelected: _saving
                          ? null
                          : (selected) => setState(() {
                              if (selected) {
                                _regions.add(region.key);
                              } else {
                                _regions.remove(region.key);
                              }
                            }),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.gap18),

              const Text(
                'مسؤولو القسم',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: AppSpacing.gap10),

              OutlinedButton.icon(
                onPressed: _saving ? null : _openManagers,
                icon: const Icon(Icons.manage_accounts_outlined),
                label: const Text('إدارة المسؤولين'),
              ),

              if (widget.existing == null && _selectedManager != null)
                Text(_selectedManager!.fullName),
              const SizedBox(height: AppSpacing.gap18),
              const Text(
                'أنواع البلاغات التابعة للقسم',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              if (types.isEmpty)
                const Text('أضف نوع بلاغ أولاً من شاشة إدارة أنواع البلاغات.')
              else
                Wrap(
                  spacing: AppSpacing.gap7,
                  children: [
                    for (final type in types)
                      FilterChip(
                        label: Text(type.name),
                        selected: _issueIds.contains(type.id),
                        onSelected: _saving
                            ? null
                            : (selected) => setState(() {
                                if (selected) {
                                  _issueIds.add(type.id);
                                } else {
                                  _issueIds.remove(type.id);
                                }
                              }),
                      ),
                  ],
                ),
              if (_error != null)
                Text(_error!, style: const TextStyle(color: AppColors.error)),
              const SizedBox(height: AppSpacing.lg),
              AppButton(
                onPressed: _saving || types.isEmpty ? null : _save,
                isLoading: _saving,
                label: widget.existing == null
                    ? 'إضافة القسم'
                    : 'حفظ التعديلات',
              ),
            ],
          ),
        );
      },
    ),
  );
}
