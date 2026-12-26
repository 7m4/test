// دوال مساعدة مشتركة للتحقق من المدخلات.
class Validators {
  Validators._();

  static bool hasValue(String? value) => value?.trim().isNotEmpty ?? false;

  static String? requiredField(String? value) =>
      hasValue(value) ? null : 'هذا الحقل مطلوب';
}
