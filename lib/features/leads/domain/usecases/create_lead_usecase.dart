import '../../../../core/utils/result.dart';
import '../entities/lead.dart';
import '../repositories/leads_repository.dart';

class CreateLeadUseCase {
  final LeadsRepository repository;

  CreateLeadUseCase(this.repository);

  Future<Result<Lead>> call(Lead lead) async {
    return await repository.createLead(lead);
  }
}
