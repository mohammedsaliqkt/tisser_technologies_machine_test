import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../bloc/leads_bloc.dart';
import '../bloc/leads_event.dart';
import '../bloc/leads_state.dart';
import '../../domain/entities/lead.dart';
import '../../../../shared/widgets/common_widgets.dart' as widgets;
import '../../../../core/constants/app_constants.dart';

class AddEditLeadPage extends StatefulWidget {
  final String? leadId;

  const AddEditLeadPage({super.key, this.leadId});

  bool get isEditing => leadId != null;

  @override
  State<AddEditLeadPage> createState() => _AddEditLeadPageState();
}

class _AddEditLeadPageState extends State<AddEditLeadPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _assignedToController = TextEditingController();
  final _valueController = TextEditingController();
  final _sourceController = TextEditingController();
  
  LeadStatus _selectedStatus = LeadStatus.pending;
  bool _isLoading = false;
  Lead? _existingLead;

  @override
  void initState() {
    super.initState();
    if (widget.isEditing) {
      context.read<LeadsBloc>().add(LoadLeadById(widget.leadId!));
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _assignedToController.dispose();
    _valueController.dispose();
    _sourceController.dispose();
    super.dispose();
  }

  void _populateFields(Lead lead) {
    _existingLead = lead;
    _titleController.text = lead.title;
    _descriptionController.text = lead.description;
    _assignedToController.text = lead.assignedTo ?? '';
    _valueController.text = lead.value?.toString() ?? '';
    _sourceController.text = lead.source ?? '';
    _selectedStatus = lead.status;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Edit Lead' : 'Add New Lead'),
        actions: [
          if (widget.isEditing)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () => _showDeleteDialog(),
            ),
        ],
      ),
      body: BlocListener<LeadsBloc, LeadsState>(
        listener: (context, state) {
          if (state is LeadLoaded && widget.isEditing && _existingLead == null) {
            _populateFields(state.lead);
          } else if (state is LeadCreated || state is LeadUpdated || state is LeadDeleted) {
            context.pop();
          } else if (state is LeadsError) {
            _showErrorSnackBar(state.message);
          }
        },
        child: BlocBuilder<LeadsBloc, LeadsState>(
          builder: (context, state) {
            if (state is LeadsLoading && widget.isEditing && _existingLead == null) {
              return const widgets.LoadingWidget(message: 'Loading lead...');
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Title Field
                    TextFormField(
                      controller: _titleController,
                      decoration: const InputDecoration(
                        labelText: 'Lead Title *',
                        hintText: 'Enter lead title',
                        prefixIcon: Icon(Icons.title),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter a title';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: AppSpacing.md),

                    // Description Field
                    TextFormField(
                      controller: _descriptionController,
                      decoration: const InputDecoration(
                        labelText: 'Description *',
                        hintText: 'Enter lead description',
                        prefixIcon: Icon(Icons.description),
                      ),
                      maxLines: 3,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter a description';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: AppSpacing.md),

                    // Status Dropdown
                    DropdownButtonFormField<LeadStatus>(
                      value: _selectedStatus,
                      decoration: const InputDecoration(
                        labelText: 'Status',
                        prefixIcon: Icon(Icons.flag),
                      ),
                      items: LeadStatus.values.map((status) {
                        return DropdownMenuItem(
                          value: status,
                          child: Row(
                            children: [
                              Icon(
                                _getStatusIcon(status),
                                color: _getStatusColor(status),
                                size: 20,
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Text(_getStatusText(status)),
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: (LeadStatus? value) {
                        if (value != null) {
                          setState(() {
                            _selectedStatus = value;
                          });
                        }
                      },
                    ),

                    const SizedBox(height: AppSpacing.md),

                    // Assigned To Field
                    TextFormField(
                      controller: _assignedToController,
                      decoration: const InputDecoration(
                        labelText: 'Assigned To',
                        hintText: 'Enter assignee name',
                        prefixIcon: Icon(Icons.person),
                      ),
                    ),

                    const SizedBox(height: AppSpacing.md),

                    // Value Field
                    TextFormField(
                      controller: _valueController,
                      decoration: const InputDecoration(
                        labelText: 'Lead Value',
                        hintText: 'Enter monetary value',
                        prefixIcon: Icon(Icons.attach_money),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value != null && value.isNotEmpty) {
                          final double? parsedValue = double.tryParse(value);
                          if (parsedValue == null || parsedValue < 0) {
                            return 'Please enter a valid positive number';
                          }
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: AppSpacing.md),

                    // Source Field
                    TextFormField(
                      controller: _sourceController,
                      decoration: const InputDecoration(
                        labelText: 'Lead Source',
                        hintText: 'e.g., Website, Referral, Cold Call',
                        prefixIcon: Icon(Icons.source),
                      ),
                    ),

                    const SizedBox(height: AppSpacing.xl),

                    // Required fields note
                    Text(
                      '* Required fields',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.grey,
                      ),
                    ),

                    const SizedBox(height: AppSpacing.md),

                    // Save Button
                    widgets.CustomButton(
                      text: widget.isEditing ? 'Update Lead' : 'Create Lead',
                      isLoading: _isLoading,
                      onPressed: _saveLead,
                    ),

                    if (widget.isEditing) ...[
                      const SizedBox(height: AppSpacing.md),
                      widgets.CustomButton(
                        text: 'Delete Lead',
                        isOutlined: true,
                        backgroundColor: AppColors.error,
                        textColor: AppColors.error,
                        onPressed: () => _showDeleteDialog(),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _saveLead() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final lead = Lead(
      id: widget.isEditing ? _existingLead!.id : DateTime.now().millisecondsSinceEpoch.toString(),
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      status: _selectedStatus,
      createdDate: widget.isEditing ? _existingLead!.createdDate : DateTime.now(),
      updatedDate: DateTime.now(),
      assignedTo: _assignedToController.text.trim().isEmpty ? null : _assignedToController.text.trim(),
      value: _valueController.text.trim().isEmpty ? null : double.tryParse(_valueController.text.trim()),
      source: _sourceController.text.trim().isEmpty ? null : _sourceController.text.trim(),
    );

    if (widget.isEditing) {
      context.read<LeadsBloc>().add(UpdateLead(lead));
    } else {
      context.read<LeadsBloc>().add(CreateLead(lead));
    }

    setState(() {
      _isLoading = false;
    });
  }

  void _showDeleteDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Lead'),
        content: const Text('Are you sure you want to delete this lead? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              context.read<LeadsBloc>().add(DeleteLead(widget.leadId!));
              context.pop(); // Go back to previous page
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

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.error,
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
}
