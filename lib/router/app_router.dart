import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../features/authentication/screens/login_screen.dart';
import '../features/authentication/screens/register_screen.dart';
import '../features/authentication/screens/role_selection_screen.dart';
import '../features/authentication/services/auth_service.dart';
import '../features/shared/screens/splash_screen.dart';
import '../features/shared/screens/student_home_shell.dart';
import '../features/shared/screens/company_home_shell.dart';
import '../features/shared/screens/notifications_screen.dart';
import '../features/student/profile/screens/edit_student_profile_screen.dart';
import '../features/student/profile/screens/resume_management_screen.dart';
import '../features/student/jobsearch/screens/bookmarked_jobs_screen.dart';
import '../features/company/jobposting/screens/create_job_screen.dart';
import '../features/company/profile/screens/edit_company_profile_screen.dart';
import '../features/company/analytics/screens/analytics_dashboard_screen.dart';
import '../core/services/supabase_service.dart';

class AppRouter {
  static final AuthService _authService = AuthService();

  /// Determine where to send user based on auth state + profile role
  static Future<String> _getInitialRoute() async {
    final user = _authService.currentUser;
    if (user == null) return '/login';

    try {
      final profile = await SupabaseService.client
          .from('profiles')
          .select('role')
          .eq('id', user.id)
          .maybeSingle();

      if (profile == null) return '/role-selection';

      final role = profile['role'] as String?;
      if (role == 'company') return '/company-home';
      return '/student-home';
    } catch (e) {
      return '/login';
    }
  }

  static final GoRouter router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => SplashScreen(
          onComplete: () async {
            final route = await _getInitialRoute();
            if (context.mounted) context.go(route);
          },
        ),
      ),
      GoRoute(
        path: '/login',
        pageBuilder: (context, state) => CustomTransitionPage(
          child: LoginScreen(
            onRegisterTap: () => context.go('/register'),
            onLogin: (email, password) async {
              try {
                await _authService.signIn(email: email, password: password);
                final user = _authService.currentUser;
                if (user != null && context.mounted) {
                  final profile = await SupabaseService.client
                      .from('profiles')
                      .select('role')
                      .eq('id', user.id)
                      .maybeSingle();

                  if (context.mounted) {
                    final role = profile?['role'] as String?;
                    if (role == 'company') {
                      context.go('/company-home');
                    } else {
                      context.go('/student-home');
                    }
                  }
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Login failed: ${e.toString().replaceAll('AuthException', '').replaceAll('Exception: ', '')}'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
          ),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      ),
      GoRoute(
        path: '/register',
        pageBuilder: (context, state) => CustomTransitionPage(
          child: RegisterScreen(
            onLoginTap: () => context.go('/login'),
            onRegister: (name, email, password) async {
              try {
                await _authService.signUp(
                  email: email,
                  password: password,
                  fullName: name,
                  role: 'student',
                );
                if (context.mounted) {
                  context.go('/role-selection');
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Registration failed: ${e.toString().replaceAll('AuthException', '').replaceAll('Exception: ', '')}'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
          ),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      ),
      GoRoute(
        path: '/role-selection',
        pageBuilder: (context, state) => CustomTransitionPage(
          child: RoleSelectionScreen(
            onRoleSelected: (role) async {
              final user = _authService.currentUser;
              if (user != null) {
                try {
                  await SupabaseService.client
                      .from('profiles')
                      .update({'role': role})
                      .eq('id', user.id);
                } catch (_) {}
              }

              if (context.mounted) {
                if (role == 'student') {
                  context.go('/student-home');
                } else {
                  context.go('/company-home');
                }
              }
            },
          ),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      ),
      // Student routes
      GoRoute(
        path: '/student-home',
        pageBuilder: (context, state) => CustomTransitionPage(
          child: StudentHomeShell(
            onLogout: () async {
              await _authService.signOut();
              if (context.mounted) context.go('/login');
            },
          ),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      ),
      GoRoute(
        path: '/edit-student-profile',
        builder: (context, state) => const EditStudentProfileScreen(),
      ),
      GoRoute(
        path: '/resume-management',
        builder: (context, state) => const ResumeManagementScreen(),
      ),
      GoRoute(
        path: '/bookmarked-jobs',
        builder: (context, state) => const BookmarkedJobsScreen(),
      ),
      // Company routes
      GoRoute(
        path: '/company-home',
        pageBuilder: (context, state) => CustomTransitionPage(
          child: CompanyHomeShell(
            onLogout: () async {
              await _authService.signOut();
              if (context.mounted) context.go('/login');
            },
          ),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      ),
      GoRoute(
        path: '/create-job',
        builder: (context, state) => const CreateJobScreen(),
      ),
      GoRoute(
        path: '/edit-company-profile',
        builder: (context, state) => const EditCompanyProfileScreen(),
      ),
      GoRoute(
        path: '/analytics',
        builder: (context, state) => const AnalyticsDashboardScreen(),
      ),
      // Shared routes
      GoRoute(
        path: '/notifications',
        builder: (context, state) => const NotificationsScreen(),
      ),
    ],
  );
}
