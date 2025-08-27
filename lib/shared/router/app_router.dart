import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/leads/presentation/pages/dashboard_page.dart';
import '../../features/leads/presentation/pages/leads_list_page.dart';
import '../../features/leads/presentation/pages/lead_detail_page.dart';
import '../../features/leads/presentation/pages/add_edit_lead_page.dart';
import '../../features/reports/presentation/pages/reports_page.dart';

class AppRouter {
  static const String login = '/login';
  static const String register = '/register';
  static const String dashboard = '/dashboard';
  static const String leadsList = '/leads';
  static const String leadDetail = '/leads/:id';
  static const String addLead = '/leads/add';
  static const String editLead = '/leads/:id/edit';
  static const String reports = '/reports';

  static final GoRouter router = GoRouter(
    initialLocation: login,
    routes: [
      GoRoute(
        path: login,
        name: 'login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: register,
        name: 'register',
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: dashboard,
        name: 'dashboard',
        builder: (context, state) => const DashboardPage(),
      ),
      GoRoute(
        path: leadsList,
        name: 'leadsList',
        builder: (context, state) => const LeadsListPage(),
      ),
      GoRoute(
        path: addLead,
        name: 'addLead',
        builder: (context, state) => const AddEditLeadPage(),
      ),
      GoRoute(
        path: '/leads/:id',
        name: 'leadDetail',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return LeadDetailPage(leadId: id);
        },
      ),
      GoRoute(
        path: '/leads/:id/edit',
        name: 'editLead',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return AddEditLeadPage(leadId: id);
        },
      ),
      GoRoute(
        path: reports,
        name: 'reports',
        builder: (context, state) => const ReportsPage(),
      ),
    ],
  );
}
