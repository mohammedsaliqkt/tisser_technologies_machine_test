import 'dart:io';
import 'package:path_provider/path_provider.dart';

import '../../../../core/utils/result.dart';
import '../../../../core/error/failures.dart';
import '../../../leads/domain/repositories/leads_repository.dart';

class GenerateCsvReportUseCase {
  final LeadsRepository leadsRepository;

  GenerateCsvReportUseCase(this.leadsRepository);

  Future<Result<String>> call() async {
    try {
      // First get the leads
      final leadsResult = await leadsRepository.getLeads();
      if (leadsResult.isError) {
        return Error(leadsResult.failure!);
      }

      final leads = leadsResult.data!;
      final csv = StringBuffer();

      // Add header
      csv.writeln(
        'Title,Description,Status,Value,Source,Created Date,Assigned To',
      );

      // Add data rows
      for (final lead in leads) {
        csv.writeln(
          [
            lead.title,
            lead.description.replaceAll(
              ',',
              ';',
            ), // Replace commas with semicolons to avoid CSV issues
            lead.status.name,
            lead.value?.toString() ?? '',
            lead.source ?? '',
            lead.createdDate.toIso8601String(),
            lead.assignedTo ?? '',
          ].join(','),
        );
      }

      final directory = await getApplicationDocumentsDirectory();
      final file = File(
        '${directory.path}/leads_report_${DateTime.now().millisecondsSinceEpoch}.csv',
      );
      await file.writeAsString(csv.toString());

      return Success(file.path);
    } catch (e) {
      return Error(
        ServerFailure('Failed to generate CSV report: ${e.toString()}'),
      );
    }
  }
}
