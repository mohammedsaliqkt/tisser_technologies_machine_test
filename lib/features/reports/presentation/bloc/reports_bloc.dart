import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/utils/app_logger.dart';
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
    AppLogger.reports('ReportsBloc initialized');
    on<GeneratePdfReport>(_onGeneratePdfReport);
    on<GenerateCsvReport>(_onGenerateCsvReport);
    on<ShareReport>(_onShareReport);
    on<ClearGeneratedReport>(_onClearGeneratedReport);
  }

  Future<void> _onGeneratePdfReport(
    GeneratePdfReport event,
    Emitter<ReportsState> emit,
  ) async {
    AppLogger.reports('Starting PDF report generation');
    emit(ReportsLoading());

    try {
      final result = await generatePdfReportUseCase();

      if (result.isSuccess) {
        AppLogger.reports('PDF report generated successfully: ${result.data!}');
        emit(ReportGenerated(filePath: result.data!, reportType: 'PDF'));
      } else {
        AppLogger.error(
          'PDF report generation failed: ${result.failure!.message}',
        );
        emit(ReportsError(result.failure!.message));
      }
    } catch (e, stackTrace) {
      AppLogger.error('PDF report generation error: $e', e, stackTrace);
      emit(ReportsError('Failed to generate PDF report: ${e.toString()}'));
    }
  }

  Future<void> _onGenerateCsvReport(
    GenerateCsvReport event,
    Emitter<ReportsState> emit,
  ) async {
    AppLogger.reports('Starting CSV report generation');
    emit(ReportsLoading());

    try {
      final result = await generateCsvReportUseCase();

      if (result.isSuccess) {
        AppLogger.reports('CSV report generated successfully: ${result.data!}');
        emit(ReportGenerated(filePath: result.data!, reportType: 'CSV'));
      } else {
        AppLogger.error(
          'CSV report generation failed: ${result.failure!.message}',
        );
        emit(ReportsError(result.failure!.message));
      }
    } catch (e, stackTrace) {
      AppLogger.error('CSV report generation error: $e', e, stackTrace);
      emit(ReportsError('Failed to generate CSV report: ${e.toString()}'));
    }
  }

  Future<void> _onShareReport(
    ShareReport event,
    Emitter<ReportsState> emit,
  ) async {
    AppLogger.reports('Sharing report: ${event.filePath}');
    try {
      await Share.shareXFiles([XFile(event.filePath)]);
      AppLogger.reports('Report shared successfully');
      emit(ReportShared());
    } catch (e, stackTrace) {
      AppLogger.error('Failed to share report: $e', e, stackTrace);
      emit(ReportsError('Failed to share report: ${e.toString()}'));
    }
  }

  void _onClearGeneratedReport(
    ClearGeneratedReport event,
    Emitter<ReportsState> emit,
  ) {
    AppLogger.reports('Clearing generated report');
    emit(ReportsInitial());
  }
}
