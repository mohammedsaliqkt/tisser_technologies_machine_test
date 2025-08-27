import '../../domain/entities/lead.dart';

class LeadModel extends Lead {
  const LeadModel({
    required super.id,
    required super.title,
    required super.description,
    required super.status,
    required super.createdDate,
    super.updatedDate,
    super.assignedTo,
    super.value,
    super.source,
  });

  factory LeadModel.fromEntity(Lead lead) {
    return LeadModel(
      id: lead.id,
      title: lead.title,
      description: lead.description,
      status: lead.status,
      createdDate: lead.createdDate,
      updatedDate: lead.updatedDate,
      assignedTo: lead.assignedTo,
      value: lead.value,
      source: lead.source,
    );
  }

  Lead toEntity() {
    return Lead(
      id: id,
      title: title,
      description: description,
      status: status,
      createdDate: createdDate,
      updatedDate: updatedDate,
      assignedTo: assignedTo,
      value: value,
      source: source,
    );
  }

  factory LeadModel.fromJson(Map<String, dynamic> json) {
    return LeadModel(
      id: json['id']?.toString() ?? '',
      title: json['title'] ?? '',
      description: json['body'] ?? '', // JSONPlaceholder uses 'body' instead of 'description'
      status: _parseStatus(json['status']),
      createdDate: DateTime.now(), // JSONPlaceholder doesn't have dates, so use current time
      updatedDate: json['updatedDate'] != null ? DateTime.parse(json['updatedDate']) : null,
      assignedTo: json['assignedTo'],
      value: json['value']?.toDouble(),
      source: json['source'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'body': description, // JSONPlaceholder uses 'body'
      'status': status.toString().split('.').last,
      'createdDate': createdDate.toIso8601String(),
      'updatedDate': updatedDate?.toIso8601String(),
      'assignedTo': assignedTo,
      'value': value,
      'source': source,
    };
  }

  static LeadStatus _parseStatus(dynamic status) {
    if (status == null) return LeadStatus.pending;
    
    switch (status.toString().toLowerCase()) {
      case 'inprogress':
      case 'in_progress':
        return LeadStatus.inProgress;
      case 'completed':
        return LeadStatus.completed;
      case 'cancelled':
        return LeadStatus.cancelled;
      default:
        return LeadStatus.pending;
    }
  }

  @override
  LeadModel copyWith({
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
    return LeadModel(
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
