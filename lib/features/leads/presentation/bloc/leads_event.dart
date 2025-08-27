import 'package:equatable/equatable.dart';
import '../../domain/entities/lead.dart';

abstract class LeadsEvent extends Equatable {
  const LeadsEvent();

  @override
  List<Object> get props => [];
}

class LoadLeads extends LeadsEvent {}

class LoadLeadById extends LeadsEvent {
  final String id;

  const LoadLeadById(this.id);

  @override
  List<Object> get props => [id];
}

class CreateLead extends LeadsEvent {
  final Lead lead;

  const CreateLead(this.lead);

  @override
  List<Object> get props => [lead];
}

class UpdateLead extends LeadsEvent {
  final Lead lead;

  const UpdateLead(this.lead);

  @override
  List<Object> get props => [lead];
}

class DeleteLead extends LeadsEvent {
  final String id;

  const DeleteLead(this.id);

  @override
  List<Object> get props => [id];
}

class SearchLeads extends LeadsEvent {
  final String query;

  const SearchLeads(this.query);

  @override
  List<Object> get props => [query];
}

class RefreshLeads extends LeadsEvent {}
