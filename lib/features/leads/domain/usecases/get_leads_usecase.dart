import '../../../../core/utils/result.dart';
import '../entities/lead.dart';
import '../repositories/leads_repository.dart';

class GetLeadsUseCase {
  final LeadsRepository repository;

  GetLeadsUseCase(this.repository);

  Future<Result<List<Lead>>> call() async {
    return await repository.getLeads();
  }
}
