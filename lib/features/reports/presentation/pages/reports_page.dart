import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:open_file/open_file.dart';
import '../bloc/reports_bloc.dart';
import '../bloc/reports_event.dart';
import '../bloc/reports_state.dart';
import '../../../../shared/widgets/common_widgets.dart' as widgets;
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/app_logger.dart';

class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key});

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            AppLogger.navigation('Back button pressed on reports page');
            // Use context.go instead of context.pop for more reliable navigation
            if (context.canPop()) {
              context.pop();
            } else {
              // Fallback to dashboard if nothing to pop
              context.go('/dashboard');
            }
          },
        ),
      ),
      body: BlocListener<ReportsBloc, ReportsState>(
        listener: (context, state) {
          if (state is ReportGenerated) {
            _showSuccessSnackBar(
              '${state.reportType} report generated successfully!',
            );
            // Auto-show the generated report options
          } else if (state is ReportsError) {
            _showErrorSnackBar(state.message);
          } else if (state is ReportShared) {
            _showSuccessSnackBar('Report shared successfully!');
          }
        },
        child: BlocBuilder<ReportsBloc, ReportsState>(
          builder: (context, state) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Show generated report section if available
                  if (state is ReportGenerated) ...[
                    _buildGeneratedReportCard(state),
                    const SizedBox(height: AppSpacing.lg),
                  ],

                  // Page Header
                  Text(
                    'Generate Reports',
                    style: AppTextStyles.headline2,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Export your leads data in PDF or CSV format',
                    style: AppTextStyles.bodyText2.copyWith(
                      color: AppColors.grey,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: AppSpacing.xl),

                  // PDF Report Card
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(AppSpacing.md),
                                decoration: BoxDecoration(
                                  color: AppColors.error.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(
                                    AppBorderRadius.md,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.picture_as_pdf,
                                  color: AppColors.error,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'PDF Report',
                                      style: AppTextStyles.headline3,
                                    ),
                                    const SizedBox(height: AppSpacing.xs),
                                    Text(
                                      'Generate a detailed PDF report with lead information, charts, and statistics.',
                                      style: AppTextStyles.caption.copyWith(
                                        color: AppColors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          widgets.CustomButton(
                            text: state is ReportsLoading
                                ? 'Generating...'
                                : 'Generate PDF Report',
                            onPressed: state is ReportsLoading
                                ? null
                                : () => _generatePdfReport(),
                            isLoading: state is ReportsLoading,
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: AppSpacing.md),

                  // CSV Report Card
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(AppSpacing.md),
                                decoration: BoxDecoration(
                                  color: AppColors.success.withValues(
                                    alpha: 0.1,
                                  ),
                                  borderRadius: BorderRadius.circular(
                                    AppBorderRadius.md,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.table_chart,
                                  color: AppColors.success,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'CSV Export',
                                      style: AppTextStyles.headline3,
                                    ),
                                    const SizedBox(height: AppSpacing.xs),
                                    Text(
                                      'Export leads data in CSV format for use in spreadsheet applications.',
                                      style: AppTextStyles.caption.copyWith(
                                        color: AppColors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          widgets.CustomButton(
                            text: state is ReportsLoading
                                ? 'Exporting...'
                                : 'Export CSV',
                            onPressed: state is ReportsLoading
                                ? null
                                : () => _generateCsvReport(),
                            isLoading: state is ReportsLoading,
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: AppSpacing.xl),

                  // Statistics Card
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Report Information',
                            style: AppTextStyles.headline3,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          _buildInfoRow(
                            Icons.info,
                            'Data Source',
                            'All leads from local and remote storage',
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          _buildInfoRow(
                            Icons.schedule,
                            'Generated',
                            'Real-time data at the time of generation',
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          _buildInfoRow(
                            Icons.folder,
                            'Storage Location',
                            'Downloads folder on your device',
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          _buildInfoRow(
                            Icons.share,
                            'Sharing',
                            'Reports can be shared directly from the app',
                          ),
                        ],
                      ),
                    ),
                  ),

                  if (state is ReportsError) ...[
                    const SizedBox(height: AppSpacing.md),
                    Card(
                      color: AppColors.error.withValues(alpha: 0.1),
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Row(
                          children: [
                            const Icon(Icons.error, color: AppColors.error),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Text(
                                state.message,
                                style: AppTextStyles.bodyText2.copyWith(
                                  color: AppColors.error,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String title, String description) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: AppColors.grey),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTextStyles.bodyText2.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                description,
                style: AppTextStyles.caption.copyWith(color: AppColors.grey),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildGeneratedReportCard(ReportGenerated state) {
    final fileName = state.filePath.split('/').last;
    final isCSV = state.reportType == 'CSV';

    return Card(
      color: AppColors.success.withValues(alpha: 0.05),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.success.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppBorderRadius.md),
                  ),
                  child: Icon(
                    isCSV ? Icons.table_chart : Icons.picture_as_pdf,
                    color: AppColors.success,
                    size: 24,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${state.reportType} Report Generated!',
                        style: AppTextStyles.headline3.copyWith(
                          color: AppColors.success,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        fileName,
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.grey,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Generated on ${DateTime.now().toString().split('.')[0]}',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Expanded(
                  child: widgets.CustomButton(
                    text: 'Open File',
                    onPressed: () => _openGeneratedReport(state.filePath),
                    backgroundColor: AppColors.success,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: widgets.CustomButton(
                    text: 'Share',
                    isOutlined: true,
                    onPressed: () => _shareReport(state.filePath),
                    textColor: AppColors.success,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            widgets.CustomButton(
              text: 'Generate New Report',
              isOutlined: true,
              onPressed: () => _clearGeneratedReport(),
              textColor: AppColors.grey,
            ),
          ],
        ),
      ),
    );
  }

  void _generatePdfReport() {
    AppLogger.reports('User requested PDF report generation');
    context.read<ReportsBloc>().add(GeneratePdfReport());
  }

  void _generateCsvReport() {
    AppLogger.reports('User requested CSV report generation');
    context.read<ReportsBloc>().add(GenerateCsvReport());
  }

  void _openGeneratedReport(String filePath) async {
    try {
      AppLogger.reports('Opening generated report: $filePath');
      final result = await OpenFile.open(filePath);

      if (result.type != ResultType.done) {
        AppLogger.error('Failed to open file: ${result.message}');
        _showErrorSnackBar('Unable to open file: ${result.message}');
      } else {
        AppLogger.reports('Successfully opened report file');
      }
    } catch (e) {
      AppLogger.error('Error opening file: $e');
      _showErrorSnackBar('Error opening file: ${e.toString()}');
    }
  }

  void _shareReport(String filePath) {
    AppLogger.reports('User requested to share report: $filePath');
    context.read<ReportsBloc>().add(ShareReport(filePath));
  }

  void _clearGeneratedReport() {
    AppLogger.reports('User requested to clear generated report');
    context.read<ReportsBloc>().add(ClearGeneratedReport());
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: AppSpacing.sm),
            Text(message),
          ],
        ),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error, color: Colors.white),
            const SizedBox(width: AppSpacing.sm),
            Text(message),
          ],
        ),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
