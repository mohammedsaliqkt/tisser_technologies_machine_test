import '../../../../core/utils/result.dart';
import '../entities/lead.dart';
import '../repositories/leads_repository.dart';

class UpdateLeadUseCase {
  final LeadsRepository repository;

  UpdateLeadUseCase(this.repository);

  Future<Result<Lead>> call(Lead lead) async {
    return await repository.updateLead(lead);
  }
}
