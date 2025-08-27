import 'package:equatable/equatable.dart';

abstract class ReportsState extends Equatable {
  const ReportsState();

  @override
  List<Object?> get props => [];
}

class ReportsInitial extends ReportsState {}

class ReportsLoading extends ReportsState {}

class ReportGenerated extends ReportsState {
  final String filePath;
  final String reportType;

  const ReportGenerated({
    required this.filePath,
    required this.reportType,
  });

  @override
  List<Object> get props => [filePath, reportType];
}

class ReportShared extends ReportsState {}

class ReportsError extends ReportsState {
  final String message;

  const ReportsError(this.message);

  @override
  List<Object> get props => [message];
}
