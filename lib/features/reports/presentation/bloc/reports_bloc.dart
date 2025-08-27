import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../core/utils/result.dart';
import '../../domain/usecases/generate_pdf_report_usecase.dart';
import '../../domain/usecases/generate_csv_report_usecase.dart';
import 'reports_event.dart';
import 'reports_state.dart';

class ReportsBloc extends Bloc<ReportsEvent, ReportsState> {
  final GeneratePdfReportUseCase generatePdfReportUseCase;
  final GenerateCsvReportUseCase generateCsvReportUseCase;

  ReportsBloc({
    required this.generatePdfReportUseCase,
    required this.generateCsvReportUseCase,
  }) : super(ReportsInitial()) {
    on<GeneratePdfReport>(_onGeneratePdfReport);
    on<GenerateCsvReport>(_onGenerateCsvReport);
    on<ShareReport>(_onShareReport);
  }

  Future<void> _onGeneratePdfReport(
    GeneratePdfReport event,
    Emitter<ReportsState> emit,
  ) async {
    emit(ReportsLoading());
    
    final result = await generatePdfReportUseCase();
    
    if (result.isSuccess) {
      emit(ReportGenerated(
        filePath: result.data!,
        reportType: 'PDF',
      ));
    } else {
      emit(ReportsError(result.failure!.message));
    }
  }

  Future<void> _onGenerateCsvReport(
    GenerateCsvReport event,
    Emitter<ReportsState> emit,
  ) async {
    emit(ReportsLoading());
    
    final result = await generateCsvReportUseCase();
    
    if (result.isSuccess) {
      emit(ReportGenerated(
        filePath: result.data!,
        reportType: 'CSV',
      ));
    } else {
      emit(ReportsError(result.failure!.message));
    }
  }

  Future<void> _onShareReport(
    ShareReport event,
    Emitter<ReportsState> emit,
  ) async {
    try {
      await Share.shareXFiles([XFile(event.filePath)]);
      emit(ReportShared());
    } catch (e) {
      emit(ReportsError('Failed to share report: ${e.toString()}'));
    }
  }
}
