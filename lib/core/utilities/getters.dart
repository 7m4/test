import 'package:fix_my_city_ui/core/theme/app_colors.dart';
import 'package:flutter/widgets.dart';

/// Centralized display values and conversions used by the UI.
class Getters {
  Getters._();

  static (Color, Color) getChipColorByStatusId(int status) => switch (status) {
    0 => (AppColors.warning, AppColors.warningLight),
    1 => (AppColors.primary, AppColors.primaryLight),
    3 => (AppColors.primary, AppColors.primaryLight),
    4 => (AppColors.success, AppColors.successLight),
    5 => (AppColors.error, AppColors.errorLight),
    _ => (AppColors.white, AppColors.hint),
  };

  static (Color, Color) reportStatusColors(dynamic status) {
    final label = reportStatusLabel(status);
    final id = reportStatusId(label);
    return getChipColorByStatusId(id ?? -1);
  }

  /// Converts backend enum values or known labels into the Arabic UI label.
  static String reportStatusLabel(dynamic status) {
    final value = status?.toString().trim().toLowerCase() ?? '';

    return switch (value) {
      '0' ||
      'underreview' ||
      'قيد المراجعة' ||
      'بانتظار الموافقة' => 'قيد المراجعة',
      '1' || 'new' || 'جديد' => 'جديد',
      '3' || 'inprogress' || 'قيد التنفيذ' || 'قيد العمل' => 'قيد التنفيذ',
      '4' || 'resolved' || 'تم الحل' => 'تم الحل',
      '5' || 'rejected' || 'مرفوض' => 'مرفوض',
      '' => 'غير معروف',
      _ => status.toString(),
    };
  }

  /// Converts a UI status label to the backend ReportStatus enum value.
  static int? reportStatusId(String status) => switch (status.trim()) {
    'قيد المراجعة' || 'بانتظار الموافقة' => 0,
    'جديد' => 1,
    'قيد التنفيذ' || 'قيد العمل' => 3,
    'تم الحل' => 4,
    'مرفوض' => 5,
    _ => null,
  };
}
