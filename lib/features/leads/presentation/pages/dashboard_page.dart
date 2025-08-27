import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../bloc/leads_bloc.dart';
import '../bloc/leads_event.dart';
import '../bloc/leads_state.dart';
import '../../domain/entities/lead.dart';
import '../../../../shared/widgets/common_widgets.dart' as widgets;
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../../shared/router/app_router.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../auth/presentation/bloc/auth_state.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  @override
  void initState() {
    super.initState();
    AppLogger.ui('DashboardPage initialized');
    AppLogger.leads('Loading leads for dashboard');
    context.read<LeadsBloc>().add(LoadLeads());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Refresh leads when returning to dashboard
    final modalRoute = ModalRoute.of(context);
    if (modalRoute != null && modalRoute.isCurrent) {
      AppLogger.leads('Dashboard became current route, refreshing leads');
      context.read<LeadsBloc>().add(LoadLeads());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              AppLogger.ui('Logout button pressed');
              _showLogoutDialog();
            },
          ),
        ],
      ),
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthUnauthenticated) {
            AppLogger.navigation('User unauthenticated, navigating to login');
            context.go(AppRouter.login);
          }
        },
        child: RefreshIndicator(
          onRefresh: () async {
            AppLogger.ui('Dashboard pull-to-refresh triggered');
            context.read<LeadsBloc>().add(RefreshLeads());
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Welcome Section
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Row(
                      children: [
                        const CircleAvatar(
                          radius: 30,
                          backgroundColor: AppColors.primary,
                          child: Icon(
                            Icons.person,
                            color: AppColors.onPrimary,
                            size: 30,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Welcome back!',
                                style: AppTextStyles.headline3,
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                'Manage your leads efficiently',
                                style: AppTextStyles.bodyText2.copyWith(
                                  color: AppColors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: AppSpacing.lg),

                // Statistics Section
                BlocBuilder<LeadsBloc, LeadsState>(
                  builder: (context, state) {
                    if (state is LeadsLoaded) {
                      return _buildStatisticsSection(state.leads);
                    }
                    return _buildStatisticsSection([]);
                  },
                ),

                const SizedBox(height: AppSpacing.lg),

                // Quick Actions Section
                Text('Quick Actions', style: AppTextStyles.headline3),
                const SizedBox(height: AppSpacing.md),
                _buildQuickActions(),

                const SizedBox(height: AppSpacing.lg),

                // Recent Leads Section
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Recent Leads', style: AppTextStyles.headline3),
                    TextButton(
                      onPressed: () => context.go(AppRouter.leadsList),
                      child: const Text('View All'),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                BlocBuilder<LeadsBloc, LeadsState>(
                  builder: (context, state) {
                    if (state is LeadsLoading) {
                      return const widgets.LoadingWidget(
                        message: 'Loading leads...',
                      );
                    } else if (state is LeadsLoaded) {
                      final recentLeads = state.leads.take(3).toList();
                      return _buildRecentLeads(recentLeads);
                    } else if (state is LeadsError) {
                      return widgets.ErrorWidget(
                        message: state.message,
                        onRetry: () =>
                            context.read<LeadsBloc>().add(LoadLeads()),
                      );
                    }
                    return const widgets.EmptyStateWidget(
                      title: 'No leads yet',
                      subtitle: 'Create your first lead to get started',
                      icon: Icons.business_center_outlined,
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.go(AppRouter.addLead),
        tooltip: 'Add Lead',
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  Widget _buildStatisticsSection(List<Lead> leads) {
    final totalLeads = leads.length;
    final pendingLeads = leads
        .where((lead) => lead.status == LeadStatus.pending)
        .length;
    final inProgressLeads = leads
        .where((lead) => lead.status == LeadStatus.inProgress)
        .length;
    final completedLeads = leads
        .where((lead) => lead.status == LeadStatus.completed)
        .length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Overview', style: AppTextStyles.headline3),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'Total Leads',
                totalLeads.toString(),
                AppColors.primary,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: _buildStatCard(
                'Pending',
                pendingLeads.toString(),
                AppColors.warning,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'In Progress',
                inProgressLeads.toString(),
                AppColors.info,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: _buildStatCard(
                'Completed',
                completedLeads.toString(),
                AppColors.success,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          children: [
            Text(
              value,
              style: AppTextStyles.headline2.copyWith(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              title,
              style: AppTextStyles.caption,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    return Row(
      children: [
        Expanded(
          child: _buildActionCard(
            'Add Lead',
            Icons.add_business,
            AppColors.primary,
            () => context.go(AppRouter.addLead),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: _buildActionCard(
            'View All',
            Icons.list,
            AppColors.secondary,
            () => context.go(AppRouter.leadsList),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: _buildActionCard(
            'Reports',
            Icons.analytics,
            AppColors.info,
            () => context.go(AppRouter.reports),
          ),
        ),
      ],
    );
  }

  Widget _buildActionCard(
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppBorderRadius.md),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            children: [
              Icon(icon, size: 32, color: color),
              const SizedBox(height: AppSpacing.sm),
              Text(
                title,
                style: AppTextStyles.bodyText2.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecentLeads(List<Lead> leads) {
    if (leads.isEmpty) {
      return const widgets.EmptyStateWidget(
        title: 'No leads yet',
        subtitle: 'Create your first lead to get started',
        icon: Icons.business_center_outlined,
      );
    }

    return Column(children: leads.map((lead) => _buildLeadCard(lead)).toList());
  }

  Widget _buildLeadCard(Lead lead) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _getStatusColor(lead.status),
          child: Icon(
            _getStatusIcon(lead.status),
            color: AppColors.onPrimary,
            size: 20,
          ),
        ),
        title: Text(
          lead.title,
          style: AppTextStyles.bodyText1.copyWith(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          lead.description,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.bodyText2,
        ),
        trailing: Text(
          _getStatusText(lead.status),
          style: AppTextStyles.caption.copyWith(
            color: _getStatusColor(lead.status),
            fontWeight: FontWeight.w600,
          ),
        ),
        onTap: () => context.go('/leads/${lead.id}'),
      ),
    );
  }

  Widget _buildBottomNavigationBar() {
    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.dashboard),
          label: 'Dashboard',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.business_center),
          label: 'Leads',
        ),
        BottomNavigationBarItem(icon: Icon(Icons.analytics), label: 'Reports'),
      ],
      currentIndex: 0,
      onTap: (index) {
        switch (index) {
          case 0:
            // Already on dashboard
            break;
          case 1:
            context.go(AppRouter.leadsList);
            break;
          case 2:
            context.go(AppRouter.reports);
            break;
        }
      },
    );
  }

  Color _getStatusColor(LeadStatus status) {
    switch (status) {
      case LeadStatus.pending:
        return AppColors.warning;
      case LeadStatus.inProgress:
        return AppColors.info;
      case LeadStatus.completed:
        return AppColors.success;
      case LeadStatus.cancelled:
        return AppColors.error;
    }
  }

  IconData _getStatusIcon(LeadStatus status) {
    switch (status) {
      case LeadStatus.pending:
        return Icons.pending;
      case LeadStatus.inProgress:
        return Icons.work;
      case LeadStatus.completed:
        return Icons.check_circle;
      case LeadStatus.cancelled:
        return Icons.cancel;
    }
  }

  String _getStatusText(LeadStatus status) {
    switch (status) {
      case LeadStatus.pending:
        return 'Pending';
      case LeadStatus.inProgress:
        return 'In Progress';
      case LeadStatus.completed:
        return 'Completed';
      case LeadStatus.cancelled:
        return 'Cancelled';
    }
  }

  void _showLogoutDialog() {
    AppLogger.ui('Logout confirmation dialog opened');
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () {
              AppLogger.ui('Logout cancelled by user');
              Navigator.of(context).pop();
            },
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              AppLogger.auth('User confirmed logout');
              Navigator.of(context).pop();
              context.read<AuthBloc>().add(LogoutRequested());
            },
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}
