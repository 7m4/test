/// Model لقائمة بلاغات المواطن. organizationName نصي وفق تعديل DTO القادم.
import 'package:fix_my_city_ui/core/utilities/getters.dart';

/// status تمثيل نصي محلي لقيمة ReportStatus الرقمية بعد تحويلها للعرض.
/// Model لقائمة بلاغات المواطن. organizationName نصي وفق تعديل DTO القادم.
class UserReportListItem {
  final String id;
  final String trackingNumber;
  final int issueTypeId;
  final String organizationName;
  final String status;
  final DateTime? createdAt;
  const UserReportListItem({
    required this.id,
    required this.trackingNumber,
    required this.issueTypeId,
    required this.organizationName,
    required this.status,
    required this.createdAt,
  });
  factory UserReportListItem.fromJson(Map value) {
    int asInt(dynamic v) =>
        v is num ? v.toInt() : int.tryParse(v?.toString() ?? '') ?? 0;
    return UserReportListItem(
      id: value['id']?.toString() ?? '',
      trackingNumber: value['trackingNumber']?.toString() ?? '',
      issueTypeId: asInt(value['issueType']),
      organizationName: value['organizationName']?.toString() ?? '',
      status: value['status']?.toString() ?? '',
      createdAt: DateTime.tryParse(value['createdAt']?.toString() ?? ''),
    );
  }
  String get statusLabel => Getters.reportStatusLabel(status);
  String get formattedDate {
    final d = createdAt?.toLocal();
    if (d == null) return 'تاريخ غير متاح';
    String two(int v) => v.toString().padLeft(2, '0');
    return '${two(d.day)}/${two(d.month)}/${d.year}  ${two(d.hour)}:${two(d.minute)}';
  }
}
