import 'package:equatable/equatable.dart';

abstract class ReportsEvent extends Equatable {
  const ReportsEvent();

  @override
  List<Object> get props => [];
}

class GeneratePdfReport extends ReportsEvent {}

class GenerateCsvReport extends ReportsEvent {}

class ShareReport extends ReportsEvent {
  final String filePath;

  const ShareReport(this.filePath);

  @override
  List<Object> get props => [filePath];
}

class ClearGeneratedReport extends ReportsEvent {}
