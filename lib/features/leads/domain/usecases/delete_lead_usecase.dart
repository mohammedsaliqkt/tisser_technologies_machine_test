import '../../../../core/utils/result.dart';
import '../repositories/leads_repository.dart';

class DeleteLeadUseCase {
  final LeadsRepository repository;

  DeleteLeadUseCase(this.repository);

  Future<Result<void>> call(String id) async {
    return await repository.deleteLead(id);
  }
}
