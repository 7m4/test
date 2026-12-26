// نقطة دخول نسخة العرض المحلية من FixMyCity.
import 'package:fix_my_city_ui/core/storage/preferences.dart';
import 'package:fix_my_city_ui/features/authentication/presentation/screens/login_screen.dart';
import 'package:fix_my_city_ui/features/onboarding/presentation/screens/splash_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_ui/core/theme/app_theme.dart';
import 'package:fix_my_city_ui/features/onboarding/presentation/screens/welcome_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const FixMyCityApp());
}

class FixMyCityApp extends StatefulWidget {
  const FixMyCityApp({super.key});

  @override
  State<FixMyCityApp> createState() => _FixMyCityAppState();
}

class _FixMyCityAppState extends State<FixMyCityApp> {
  late final Future<bool> _onboardingFuture;

  @override
  void initState() {
    super.initState();
    _onboardingFuture = Preferences.hasCompletedOnboarding();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FixMyCity',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      locale: const Locale('ar', 'JO'),
      supportedLocales: const [Locale('ar', 'JO')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child ?? const SizedBox.shrink(),
      ),
      home: FutureBuilder<bool>(
        future: _onboardingFuture,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const WelcomeScreen();
          }

          if (snapshot.connectionState != ConnectionState.done) {
            return const SplashScreen();
          }

          if (snapshot.data == true) {
            return const LoginScreen();
          }

          return const WelcomeScreen();
        },
      ),
    );
  }
}
