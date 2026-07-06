import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../providers/auth_provider.dart';
import '../screens/splash_screen.dart';
import '../screens/onboarding_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/auth/forgot_password_screen.dart';
import '../screens/auth/welcome_screen.dart';
import '../screens/auth/reset_sent_screen.dart';
import '../screens/dashboard/user_dashboard_screen.dart';
import '../screens/dashboard/helpdesk_dashboard_screen.dart';
import '../screens/dashboard/admin_dashboard_screen.dart';
import '../screens/ticket/ticket_list_screen.dart';
import '../screens/ticket/ticket_create_screen.dart';
import '../screens/ticket/ticket_detail_screen.dart';
import '../screens/ticket/ticket_tracking_screen.dart';
import '../screens/notification_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/admin/user_management_screen.dart';

class AppRoutes {
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String welcome = '/welcome';
  static const String resetSent = '/reset-sent';
  static const String dashboard = '/dashboard';
  static const String tickets = '/tickets';
  static const String ticketsCreate = '/tickets/create';
  static const String ticketsDetail = '/tickets/detail';
  static const String ticketsTracking = '/tickets/tracking';
  static const String notifications = '/notifications';
  static const String profile = '/profile';
  static const String settings = '/settings';
  static const String adminUsers = '/admin/users';
}

class AppRouter {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    // 1. Session Check (Sync Supabase Check)
    final session = Supabase.instance.client.auth.currentSession;
    final isLoggedIn = session != null;

    final name = settings.name;

    // 2. Authentication Guards
    // If not logged in, and trying to access private routes, redirect to login
    if (!isLoggedIn &&
        name != AppRoutes.login &&
        name != AppRoutes.register &&
        name != AppRoutes.forgotPassword &&
        name != AppRoutes.splash &&
        name != AppRoutes.onboarding &&
        name != AppRoutes.welcome &&
        name != AppRoutes.resetSent) {
      return MaterialPageRoute(builder: (_) => const LoginScreen());
    }

    // If logged in, and trying to access auth pages, redirect to dashboard
    if (isLoggedIn &&
        (name == AppRoutes.login ||
            name == AppRoutes.register ||
            name == AppRoutes.forgotPassword ||
            name == AppRoutes.onboarding ||
            name == AppRoutes.welcome ||
            name == AppRoutes.resetSent)) {
      return MaterialPageRoute(builder: (_) => const DashboardSelectorScreen());
    }

    // 3. Routing Table
    switch (name) {
      case AppRoutes.splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      
      case AppRoutes.onboarding:
        return MaterialPageRoute(builder: (_) => const OnboardingScreen());
      
      case AppRoutes.login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      
      case AppRoutes.register:
        return MaterialPageRoute(builder: (_) => const RegisterScreen());
      
      case AppRoutes.forgotPassword:
        return MaterialPageRoute(builder: (_) => const ForgotPasswordScreen());
      
      case AppRoutes.welcome:
        return MaterialPageRoute(builder: (_) => const WelcomeScreen());
      
      case AppRoutes.resetSent:
        return MaterialPageRoute(builder: (_) => const ResetSentScreen());
      
      case AppRoutes.dashboard:
        return MaterialPageRoute(builder: (_) => const DashboardSelectorScreen());
      
      case AppRoutes.tickets:
        return MaterialPageRoute(builder: (_) => const TicketListScreen());
      
      case AppRoutes.ticketsCreate:
        return MaterialPageRoute(builder: (_) => const TicketCreateScreen());
      
      case AppRoutes.ticketsDetail:
        final ticketId = settings.arguments as String;
        return MaterialPageRoute(
          builder: (_) => TicketDetailScreen(ticketId: ticketId),
        );
      
      case AppRoutes.ticketsTracking:
        final ticketId = settings.arguments as String;
        return MaterialPageRoute(
          builder: (_) => TicketTrackingScreen(ticketId: ticketId),
        );
      
      case AppRoutes.notifications:
        return MaterialPageRoute(builder: (_) => const NotificationScreen());
      
      case AppRoutes.profile:
        return MaterialPageRoute(builder: (_) => const ProfileScreen());
      
      case AppRoutes.settings:
        return MaterialPageRoute(builder: (_) => const SettingsScreen());
      
      case AppRoutes.adminUsers:
        return MaterialPageRoute(builder: (_) => const UserManagementScreen());

      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text('Route $name tidak ditemukan!'),
            ),
          ),
        );
    }
  }
}

// Helper Widget that decides which Dashboard to render based on the current user's role
class DashboardSelectorScreen extends StatelessWidget {
  const DashboardSelectorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _DashboardSelectorLoader();
  }
}

// Extracted widget to use ConsumerWidget
class _DashboardSelectorLoader extends StatefulWidget {
  const _DashboardSelectorLoader();

  @override
  State<_DashboardSelectorLoader> createState() => _DashboardSelectorLoaderState();
}

class _DashboardSelectorLoaderState extends State<_DashboardSelectorLoader> {
  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, child) {
        final authState = ref.watch(authProvider);

        return authState.when(
          loading: () => const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          ),
          error: (e, _) => Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, color: Colors.red, size: 60),
                    const SizedBox(height: 16),
                    Text('Gagal memuat profil: $e', textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        // Attempt re-fetch
                        ref.read(authProvider.notifier).logout();
                      },
                      child: const Text('Kembali ke Login'),
                    ),
                  ],
                ),
              ),
            ),
          ),
          data: (profile) {
            if (profile == null) {
              // Not logged in or logged out
              return const LoginScreen();
            }
            
            // Render dashboard depending on role
            switch (profile.role) {
              case 'helpdesk':
                return const HelpdeskDashboardScreen();
              case 'admin':
                return const AdminDashboardScreen();
              case 'user':
              default:
                return const UserDashboardScreen();
            }
          },
        );
      },
    );
  }
}
