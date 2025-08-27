import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../bloc/leads_bloc.dart';
import '../bloc/leads_event.dart';
import '../bloc/leads_state.dart';
import '../../domain/entities/lead.dart';
import '../../../../shared/widgets/common_widgets.dart' as widgets;
import '../../../../core/constants/app_constants.dart';

class LeadDetailPage extends StatefulWidget {
  final String leadId;

  const LeadDetailPage({super.key, required this.leadId});

  @override
  State<LeadDetailPage> createState() => _LeadDetailPageState();
}

class _LeadDetailPageState extends State<LeadDetailPage> {
  @override
  void initState() {
    super.initState();
    context.read<LeadsBloc>().add(LoadLeadById(widget.leadId));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Refresh lead when returning from edit page
    final modalRoute = ModalRoute.of(context);
    if (modalRoute != null && modalRoute.isCurrent) {
      context.read<LeadsBloc>().add(LoadLeadById(widget.leadId));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lead Details'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            // Always go back to dashboard from lead detail
            context.go('/dashboard');
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => context.go('/leads/${widget.leadId}/edit'),
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () => _showDeleteDialog(),
          ),
        ],
      ),
      body: BlocListener<LeadsBloc, LeadsState>(
        listener: (context, state) {
          if (state is LeadDeleted) {
            // Show success message and navigate back to dashboard
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Lead deleted successfully!'),
                backgroundColor: AppColors.success,
              ),
            );
            Future.delayed(const Duration(milliseconds: 500), () {
              if (mounted && context.mounted) {
                context.go('/dashboard');
              }
            });
          } else if (state is LeadsError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
              ),
            );
          }
        },
        child: BlocBuilder<LeadsBloc, LeadsState>(
          builder: (context, state) {
            if (state is LeadsLoading) {
              return const widgets.LoadingWidget(message: 'Loading lead...');
            } else if (state is LeadLoaded) {
              return _buildLeadDetails(state.lead);
            } else if (state is LeadsError) {
              return widgets.ErrorWidget(
                message: state.message,
                onRetry: () =>
                    context.read<LeadsBloc>().add(LoadLeadById(widget.leadId)),
              );
            }
            return const Center(child: Text('Lead not found'));
          },
        ),
      ),
    );
  }

  Widget _buildLeadDetails(Lead lead) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Status Badge
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: _getStatusColor(lead.status).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppBorderRadius.lg),
              border: Border.all(color: _getStatusColor(lead.status)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _getStatusIcon(lead.status),
                  color: _getStatusColor(lead.status),
                  size: 20,
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  _getStatusText(lead.status),
                  style: AppTextStyles.bodyText2.copyWith(
                    color: _getStatusColor(lead.status),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.lg),

          // Main Details Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Lead Information', style: AppTextStyles.headline3),
                  const SizedBox(height: AppSpacing.md),
                  _buildDetailRow('Title', lead.title),
                  _buildDetailRow('Description', lead.description),
                  _buildDetailRow('ID', lead.id),
                  if (lead.assignedTo != null)
                    _buildDetailRow('Assigned To', lead.assignedTo!),
                  if (lead.value != null)
                    _buildDetailRow(
                      'Value',
                      '\$${lead.value!.toStringAsFixed(2)}',
                    ),
                  if (lead.source != null)
                    _buildDetailRow('Source', lead.source!),
                ],
              ),
            ),
          ),

          const SizedBox(height: AppSpacing.md),

          // Timestamps Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Timeline', style: AppTextStyles.headline3),
                  const SizedBox(height: AppSpacing.md),
                  _buildDetailRow('Created', _formatDateTime(lead.createdDate)),
                  if (lead.updatedDate != null)
                    _buildDetailRow(
                      'Last Updated',
                      _formatDateTime(lead.updatedDate!),
                    ),
                ],
              ),
            ),
          ),

          const SizedBox(height: AppSpacing.xl),

          // Action Buttons
          Column(
            children: [
              widgets.CustomButton(
                text: 'Edit Lead',
                onPressed: () => context.go('/leads/${widget.leadId}/edit'),
              ),
              const SizedBox(height: AppSpacing.md),
              widgets.CustomButton(
                text: 'Delete Lead',
                isOutlined: true,
                backgroundColor: AppColors.error,
                textColor: AppColors.error,
                onPressed: () => _showDeleteDialog(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: AppTextStyles.bodyText2.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.grey,
              ),
            ),
          ),
          Expanded(child: Text(value, style: AppTextStyles.bodyText1)),
        ],
      ),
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

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} at ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  void _showDeleteDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Lead'),
        content: const Text(
          'Are you sure you want to delete this lead? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop(); // Close dialog
              context.read<LeadsBloc>().add(DeleteLead(widget.leadId));
              // Navigation will be handled by BlocListener
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }
}
