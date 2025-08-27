import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/utils/app_logger.dart';
import '../../domain/usecases/get_leads_usecase.dart';
import '../../domain/usecases/create_lead_usecase.dart';
import '../../domain/usecases/update_lead_usecase.dart';
import '../../domain/usecases/delete_lead_usecase.dart';
import '../../domain/usecases/get_lead_by_id_usecase.dart';
import 'leads_event.dart';
import 'leads_state.dart';

class LeadsBloc extends Bloc<LeadsEvent, LeadsState> {
  final GetLeadsUseCase getLeadsUseCase;
  final CreateLeadUseCase createLeadUseCase;
  final UpdateLeadUseCase updateLeadUseCase;
  final DeleteLeadUseCase deleteLeadUseCase;
  final GetLeadByIdUseCase getLeadByIdUseCase;

  LeadsBloc({
    required this.getLeadsUseCase,
    required this.createLeadUseCase,
    required this.updateLeadUseCase,
    required this.deleteLeadUseCase,
    required this.getLeadByIdUseCase,
  }) : super(LeadsInitial()) {
    AppLogger.leads('LeadsBloc initialized');
    on<LoadLeads>(_onLoadLeads);
    on<LoadLeadById>(_onLoadLeadById);
    on<CreateLead>(_onCreateLead);
    on<UpdateLead>(_onUpdateLead);
    on<DeleteLead>(_onDeleteLead);
    on<SearchLeads>(_onSearchLeads);
  }

  Future<void> _onLoadLeads(LoadLeads event, Emitter<LeadsState> emit) async {
    AppLogger.leads('Loading all leads');
    emit(LeadsLoading());

    try {
      final result = await getLeadsUseCase();

      if (result.isSuccess) {
        final leads = result.data!;
        AppLogger.leads('Successfully loaded ${leads.length} leads');
        if (leads.isEmpty) {
          emit(LeadsEmpty());
        } else {
          emit(LeadsLoaded(leads));
        }
      } else {
        final errorMessage = result.failure!.message;
        AppLogger.error('Failed to load leads: $errorMessage');
        emit(LeadsError(errorMessage));
      }
    } catch (e, stackTrace) {
      AppLogger.error('Error loading leads: $e', e, stackTrace);
      emit(LeadsError('Failed to load leads: ${e.toString()}'));
    }
  }

  Future<void> _onLoadLeadById(
    LoadLeadById event,
    Emitter<LeadsState> emit,
  ) async {
    AppLogger.leads('Loading lead by ID: ${event.id}');
    emit(LeadsLoading());

    try {
      final result = await getLeadByIdUseCase(event.id);

      if (result.isSuccess) {
        AppLogger.leads('Successfully loaded lead: ${result.data!.title}');
        emit(LeadLoaded(result.data!));
      } else {
        final errorMessage = result.failure!.message;
        AppLogger.error('Failed to load lead by ID: $errorMessage');
        emit(LeadsError(errorMessage));
      }
    } catch (e, stackTrace) {
      AppLogger.error('Error loading lead by ID: $e', e, stackTrace);
      emit(LeadsError('Failed to load lead: ${e.toString()}'));
    }
  }

  Future<void> _onCreateLead(CreateLead event, Emitter<LeadsState> emit) async {
    AppLogger.leads('Creating new lead: ${event.lead.title}');
    emit(LeadsLoading());

    try {
      final result = await createLeadUseCase(event.lead);

      if (result.isSuccess) {
        AppLogger.leads(
          'Successfully created lead: ${result.data!.title} (ID: ${result.data!.id})',
        );
        emit(LeadCreated(result.data!));
        // Don't auto-reload leads here, let the UI handle navigation first
      } else {
        final errorMessage = result.failure!.message;
        AppLogger.error('Failed to create lead: $errorMessage');
        emit(LeadsError(errorMessage));
      }
    } catch (e, stackTrace) {
      AppLogger.error('Error creating lead: $e', e, stackTrace);
      emit(LeadsError('Failed to create lead: ${e.toString()}'));
    }
  }

  Future<void> _onUpdateLead(UpdateLead event, Emitter<LeadsState> emit) async {
    AppLogger.leads(
      'Updating lead: ${event.lead.title} (ID: ${event.lead.id})',
    );
    emit(LeadsLoading());

    try {
      final result = await updateLeadUseCase(event.lead);

      if (result.isSuccess) {
        AppLogger.leads('Successfully updated lead: ${result.data!.title}');
        emit(LeadUpdated(result.data!));
        // Don't auto-reload leads here, let the UI handle navigation first
      } else {
        final errorMessage = result.failure!.message;
        AppLogger.error('Failed to update lead: $errorMessage');
        emit(LeadsError(errorMessage));
      }
    } catch (e, stackTrace) {
      AppLogger.error('Error updating lead: $e', e, stackTrace);
      emit(LeadsError('Failed to update lead: ${e.toString()}'));
    }
  }

  Future<void> _onDeleteLead(DeleteLead event, Emitter<LeadsState> emit) async {
    AppLogger.leads('Deleting lead with ID: ${event.id}');
    emit(LeadsLoading());

    try {
      final result = await deleteLeadUseCase(event.id);

      if (result.isSuccess) {
        AppLogger.leads('Successfully deleted lead with ID: ${event.id}');
        emit(LeadDeleted(event.id));
        // Don't auto-reload leads here, let the UI handle navigation first
      } else {
        final errorMessage = result.failure!.message;
        AppLogger.error('Failed to delete lead: $errorMessage');
        emit(LeadsError(errorMessage));
      }
    } catch (e, stackTrace) {
      AppLogger.error('Error deleting lead: $e', e, stackTrace);
      emit(LeadsError('Failed to delete lead: ${e.toString()}'));
    }
  }

  Future<void> _onSearchLeads(
    SearchLeads event,
    Emitter<LeadsState> emit,
  ) async {
    emit(LeadsLoading());

    // For now, we'll get all leads and filter them
    // In a real app, this might be a separate search API call
    final result = await getLeadsUseCase();

    if (result.isSuccess) {
      final allLeads = result.data!;
      final filteredLeads = allLeads
          .where(
            (lead) =>
                lead.title.toLowerCase().contains(event.query.toLowerCase()) ||
                lead.description.toLowerCase().contains(
                  event.query.toLowerCase(),
                ),
          )
          .toList();

      if (filteredLeads.isEmpty) {
        emit(LeadsEmpty());
      } else {
        emit(LeadsLoaded(filteredLeads));
      }
    } else {
      emit(LeadsError(result.failure!.message));
    }
  }
}
