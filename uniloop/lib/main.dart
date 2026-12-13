import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'auth/campus_access.dart';
import 'core/app_theme.dart';
import 'core/app_routes.dart';
import 'onboarding/intro_page.dart';
import 'onboarding/onboarding_page.dart';
import 'auth/login_page.dart';
import 'auth/university_login_page.dart';
import 'auth/industry_login_page.dart';
import 'auth/university_member_page.dart';
import 'student/dashboard/student_dashboard.dart'; // Updated Import
import 'industry/dashboard/industry_dashboard.dart';
import 'admin/dashboard/admin_dashboard.dart';
import 'alumni_portal/dashboard/alumni_dashboard.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Public client configuration only. Access is enforced by Postgres RLS.
  const url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://eueizmhxhirjiejmjipf.supabase.co',
  );
  const key = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
    defaultValue: 'sb_publishable_y_YQCxo3HMPX4bAGv6e38g_OGqPTItp',
  );
  if (kDebugMode && const bool.fromEnvironment('DEMO_MODE')) {
    runApp(const UniloopApp());
    return;
  }
  if (!validConfig(url, key)) {
    runApp(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: Text('Missing or invalid UniLoop backend configuration.'),
          ),
        ),
      ),
    );
    return;
  }
  await Supabase.initialize(url: url, publishableKey: key);
  runApp(UniloopApp(client: Supabase.instance.client));
}

class UniloopApp extends StatelessWidget {
  const UniloopApp({super.key, this.client});
  final SupabaseClient? client;

  @override
  Widget build(BuildContext context) {
    final backend = client;
    if (backend == null) return buildApp(null);
    return StreamBuilder<AuthState>(
      stream: backend.auth.onAuthStateChange,
      builder: (context, snapshot) => buildApp(backend.auth.currentUser?.id),
    );
  }

  Widget buildApp(String? userId) {
    final backend = client;
    return ValueListenableBuilder<AppThemeSettings>(
      valueListenable: AppTheme.settings,
      builder: (context, settings, _) {
        AppTheme.syncCurrentColors();
        return MaterialApp(
          key: ValueKey(userId),
          title: 'Uniloop',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: settings.mode,
          initialRoute: AppRoutes.intro,
          routes: backend != null
              ? {
                  AppRoutes.intro: (_) => userId == null
                      ? const IntroPage()
                      : CampusAccess(client: backend),
                  AppRoutes.onboarding: (_) => OnboardingPage(),
                  AppRoutes.login: (_) => LoginPage(connected: true),
                  AppRoutes.universityLogin: (_) =>
                      UniversityLoginPage(client: backend),
                  '/explore': (_) => CampusAccess(client: backend),
                }
              : {
                  AppRoutes.intro: (_) => const IntroPage(),
                  AppRoutes.onboarding: (_) => OnboardingPage(),
                  AppRoutes.login: (_) => LoginPage(),
                  AppRoutes.universityMember: (_) => UniversityMemberPage(),
                  AppRoutes.universityLogin: (_) => UniversityLoginPage(),
                  AppRoutes.industryLogin: (_) => IndustryLoginPage(),
                  AppRoutes.studentDashboard: (_) => StudentDashboard(),
                  AppRoutes.industryDashboard: (_) => IndustryDashboard(),
                  AppRoutes.adminDashboard: (_) => AdminDashboard(),
                  AppRoutes.alumniDashboard: (_) => AlumniDashboard(),
                },
        );
      },
    );
  }
}
