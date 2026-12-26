// قواعد التحقق الخاصة بإجراءات البلاغات.
import 'package:fix_my_city_application/core/utilities/validators.dart';
class ReportActionRules {
  ReportActionRules._();
  static bool requiresRejectionReason(String status) => status == 'مرفوض';
  static bool validStatusReason(String status, String reason) =>
      !requiresRejectionReason(status) || Validators.hasValue(reason);
  static bool validTransferReason(String reason) => Validators.hasValue(reason);
}
