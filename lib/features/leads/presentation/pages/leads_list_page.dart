import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../bloc/leads_bloc.dart';
import '../bloc/leads_event.dart';
import '../bloc/leads_state.dart';
import '../../domain/entities/lead.dart';
import '../../../../shared/widgets/common_widgets.dart' as widgets;
import '../../../../core/constants/app_constants.dart';
import '../../../../shared/router/app_router.dart';

class LeadsListPage extends StatefulWidget {
  const LeadsListPage({super.key});

  @override
  State<LeadsListPage> createState() => _LeadsListPageState();
}

class _LeadsListPageState extends State<LeadsListPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<LeadsBloc>().add(LoadLeads());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Leads'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                hintText: 'Search leads...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                // Implement search functionality
              },
            ),
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          context.read<LeadsBloc>().add(RefreshLeads());
        },
        child: BlocBuilder<LeadsBloc, LeadsState>(
          builder: (context, state) {
            if (state is LeadsLoading) {
              return const widgets.LoadingWidget(message: 'Loading leads...');
            } else if (state is LeadsLoaded) {
              if (state.leads.isEmpty) {
                return const widgets.EmptyStateWidget(
                  title: 'No leads yet',
                  subtitle: 'Create your first lead to get started',
                  icon: Icons.business_center_outlined,
                );
              }
              return _buildLeadsList(state.leads);
            } else if (state is LeadsError) {
              return widgets.ErrorWidget(
                message: state.message,
                onRetry: () => context.read<LeadsBloc>().add(LoadLeads()),
              );
            }
            return const Center(child: Text('Welcome to Leads'));
          },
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

  Widget _buildLeadsList(List<Lead> leads) {
    return ListView.builder(
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: leads.length,
      itemBuilder: (context, index) {
        final lead = leads[index];
        return _buildLeadCard(lead);
      },
    );
  }

  Widget _buildLeadCard(Lead lead) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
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
          style: AppTextStyles.bodyText1.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              lead.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.bodyText2,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Created: ${_formatDate(lead.createdDate)}',
              style: AppTextStyles.caption,
            ),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              _getStatusText(lead.status),
              style: AppTextStyles.caption.copyWith(
                color: _getStatusColor(lead.status),
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: AppColors.grey,
            ),
          ],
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
        BottomNavigationBarItem(
          icon: Icon(Icons.analytics),
          label: 'Reports',
        ),
      ],
      currentIndex: 1,
      onTap: (index) {
        switch (index) {
          case 0:
            context.go(AppRouter.dashboard);
            break;
          case 1:
            // Already on leads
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

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
