import '../../../../core/utils/result.dart';
import '../entities/lead.dart';
import '../repositories/leads_repository.dart';

class GetLeadByIdUseCase {
  final LeadsRepository repository;

  GetLeadByIdUseCase(this.repository);

  Future<Result<Lead>> call(String id) async {
    return await repository.getLeadById(id);
  }
}
