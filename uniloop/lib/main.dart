import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'auth/campus_access.dart';
import 'auth/email_access.dart';
import 'auth/university_login_page.dart';
import 'core/app_theme.dart';
import 'core/app_routes.dart';
import 'onboarding/intro_page.dart'
    if (dart.library.js_interop) 'onboarding/intro_web.dart';
import 'onboarding/onboarding_page.dart';
import 'auth/industry_login_page.dart';
import 'student/dashboard/student_dashboard.dart'; // Updated Import
import 'student/portfolio/portfolio.dart';
import 'student/portfolio/portfolio_view.dart';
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
      stream: backend.auth.onAuthStateChange.where(
        (state) => state.event != AuthChangeEvent.tokenRefreshed,
      ),
      builder: (context, snapshot) => buildApp(
        backend.auth.currentUser?.id,
        recovering:
            snapshot.data?.event == AuthChangeEvent.passwordRecovery &&
            snapshot.data?.fromBroadcast == false,
      ),
    );
  }

  Widget buildApp(String? userId, {bool recovering = false}) {
    final backend = client;
    Widget landing(BuildContext _) => backend != null && userId != null
        ? recovering
              ? EmailAccessPage(client: backend, recovery: true)
              : CampusAccess(client: backend)
        : const IntroPage();

    Route<dynamic>? portfolioRoute(RouteSettings settings) {
      final handle = profileRoute(settings.name);
      if (backend == null || handle == null || recovering) return null;
      return MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => SharedPortfolioPage(client: backend, handle: handle),
      );
    }

    return ValueListenableBuilder<AppThemeSettings>(
      valueListenable: AppTheme.settings,
      builder: (context, settings, _) {
        AppTheme.syncCurrentColors();
        return MaterialApp(
          key: ValueKey((userId, recovering)),
          title: 'Uniloop',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: settings.mode,
          initialRoute: AppRoutes.intro,
          onGenerateRoute: portfolioRoute,
          onGenerateInitialRoutes: (route) => [
            portfolioRoute(RouteSettings(name: route)) ??
                MaterialPageRoute<void>(
                  settings: const RouteSettings(name: AppRoutes.intro),
                  builder: landing,
                ),
          ],
          routes: {
            AppRoutes.intro: landing,
            AppRoutes.onboarding: (_) => OnboardingPage(client: backend),
            // Keep the named routes useful for deep links and older callers.
            // The current onboarding UI is the sign-in/access entry point.
            AppRoutes.login: (_) => OnboardingPage(client: backend),
            AppRoutes.universityLogin: (_) =>
                UniversityLoginPage(client: backend),
            AppRoutes.universityMember: (_) =>
                UniversityLoginPage(client: backend),
            AppRoutes.explore: (_) => backend == null
                ? const Scaffold(
                    appBar: null,
                    body: SafeArea(
                      child: Column(
                        children: [
                          Align(
                            alignment: Alignment.centerLeft,
                            child: BackButton(),
                          ),
                          ListTile(
                            title: Text('IIT Indore'),
                            subtitle: Text('Offline preview'),
                          ),
                        ],
                      ),
                    ),
                  )
                : CampusAccess(client: backend),
            AppRoutes.industryLogin: (_) => IndustryLoginPage(),
            AppRoutes.industryDashboard: (_) => IndustryDashboard(),
            if (backend == null) ...{
              AppRoutes.studentDashboard: (_) => StudentDashboard(),
              AppRoutes.adminDashboard: (_) => AdminDashboard(),
              AppRoutes.alumniDashboard: (_) => AlumniDashboard(),
            },
          },
        );
      },
    );
  }
}
