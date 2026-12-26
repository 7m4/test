import 'package:shared_preferences/shared_preferences.dart';

class Preferences {
  // المفتاح الذي سنستخدمه لحفظ حالة التعليمات.
  static const String _completedKey = 'hasCompletedOnboarding';

  // التحقق مما إذا كان المستخدم قد أنهى التعليمات سابقاً.
  static Future<bool> hasCompletedOnboarding() async {
    final preferences = await SharedPreferences.getInstance();

    return preferences.getBool(_completedKey) ?? false;
  }

  // حفظ أن المستخدم أنهى التعليمات أو تخطاها.
  static Future<void> completeOnboarding() async {
    final preferences = await SharedPreferences.getInstance();

    await preferences.setBool(_completedKey, true);
  }
}
