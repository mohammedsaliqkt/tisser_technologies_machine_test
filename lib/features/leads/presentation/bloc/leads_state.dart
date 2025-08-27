import 'package:equatable/equatable.dart';
import '../../domain/entities/lead.dart';

abstract class LeadsState extends Equatable {
  const LeadsState();

  @override
  List<Object?> get props => [];
}

class LeadsInitial extends LeadsState {}

class LeadsLoading extends LeadsState {}

class LeadsLoaded extends LeadsState {
  final List<Lead> leads;

  const LeadsLoaded(this.leads);

  @override
  List<Object> get props => [leads];
}

class LeadLoaded extends LeadsState {
  final Lead lead;

  const LeadLoaded(this.lead);

  @override
  List<Object> get props => [lead];
}

class LeadCreated extends LeadsState {
  final Lead lead;

  const LeadCreated(this.lead);

  @override
  List<Object> get props => [lead];
}

class LeadUpdated extends LeadsState {
  final Lead lead;

  const LeadUpdated(this.lead);

  @override
  List<Object> get props => [lead];
}

class LeadDeleted extends LeadsState {
  final String id;

  const LeadDeleted(this.id);

  @override
  List<Object> get props => [id];
}

class LeadsError extends LeadsState {
  final String message;

  const LeadsError(this.message);

  @override
  List<Object> get props => [message];
}

class LeadsEmpty extends LeadsState {}
