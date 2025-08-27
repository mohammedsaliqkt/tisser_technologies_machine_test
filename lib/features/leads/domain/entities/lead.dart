import 'package:equatable/equatable.dart';

enum LeadStatus {
  pending,
  inProgress,
  completed,
  cancelled,
}

class Lead extends Equatable {
  final String id;
  final String title;
  final String description;
  final LeadStatus status;
  final DateTime createdDate;
  final DateTime? updatedDate;
  final String? assignedTo;
  final double? value;
  final String? source;

  const Lead({
    required this.id,
    required this.title,
    required this.description,
    required this.status,
    required this.createdDate,
    this.updatedDate,
    this.assignedTo,
    this.value,
    this.source,
  });

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        status,
        createdDate,
        updatedDate,
        assignedTo,
        value,
        source,
      ];

  Lead copyWith({
    String? id,
    String? title,
    String? description,
    LeadStatus? status,
    DateTime? createdDate,
    DateTime? updatedDate,
    String? assignedTo,
    double? value,
    String? source,
  }) {
    return Lead(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      status: status ?? this.status,
      createdDate: createdDate ?? this.createdDate,
      updatedDate: updatedDate ?? this.updatedDate,
      assignedTo: assignedTo ?? this.assignedTo,
      value: value ?? this.value,
      source: source ?? this.source,
    );
  }
}
