import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/utils/result.dart';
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
    on<LoadLeads>(_onLoadLeads);
    on<LoadLeadById>(_onLoadLeadById);
    on<CreateLead>(_onCreateLead);
    on<UpdateLead>(_onUpdateLead);
    on<DeleteLead>(_onDeleteLead);
    on<SearchLeads>(_onSearchLeads);
  }

  Future<void> _onLoadLeads(
    LoadLeads event,
    Emitter<LeadsState> emit,
  ) async {
    emit(LeadsLoading());
    
    final result = await getLeadsUseCase();
    
    if (result.isSuccess) {
      final leads = result.data!;
      if (leads.isEmpty) {
        emit(LeadsEmpty());
      } else {
        emit(LeadsLoaded(leads));
      }
    } else {
      emit(LeadsError(result.failure!.message));
    }
  }

  Future<void> _onLoadLeadById(
    LoadLeadById event,
    Emitter<LeadsState> emit,
  ) async {
    emit(LeadsLoading());
    
    final result = await getLeadByIdUseCase(event.id);
    
    if (result.isSuccess) {
      emit(LeadLoaded(result.data!));
    } else {
      emit(LeadsError(result.failure!.message));
    }
  }

  Future<void> _onCreateLead(
    CreateLead event,
    Emitter<LeadsState> emit,
  ) async {
    emit(LeadsLoading());
    
    final result = await createLeadUseCase(event.lead);
    
    if (result.isSuccess) {
      emit(LeadCreated(result.data!));
      // Reload all leads after creation
      add(LoadLeads());
    } else {
      emit(LeadsError(result.failure!.message));
    }
  }

  Future<void> _onUpdateLead(
    UpdateLead event,
    Emitter<LeadsState> emit,
  ) async {
    emit(LeadsLoading());
    
    final result = await updateLeadUseCase(event.lead);
    
    if (result.isSuccess) {
      emit(LeadUpdated(result.data!));
      // Reload all leads after update
      add(LoadLeads());
    } else {
      emit(LeadsError(result.failure!.message));
    }
  }

  Future<void> _onDeleteLead(
    DeleteLead event,
    Emitter<LeadsState> emit,
  ) async {
    emit(LeadsLoading());
    
    final result = await deleteLeadUseCase(event.id);
    
    if (result.isSuccess) {
      emit(LeadDeleted(event.id));
      // Reload all leads after deletion
      add(LoadLeads());
    } else {
      emit(LeadsError(result.failure!.message));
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
      final filteredLeads = allLeads.where((lead) =>
        lead.title.toLowerCase().contains(event.query.toLowerCase()) ||
        lead.description.toLowerCase().contains(event.query.toLowerCase())
      ).toList();
      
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
