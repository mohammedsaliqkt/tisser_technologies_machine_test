import '../../../../core/utils/result.dart';
import '../entities/lead.dart';

abstract class LeadsRepository {
  Future<Result<List<Lead>>> getLeads();
  Future<Result<Lead>> getLeadById(String id);
  Future<Result<Lead>> createLead(Lead lead);
  Future<Result<Lead>> updateLead(Lead lead);
  Future<Result<void>> deleteLead(String id);
  Future<Result<List<Lead>>> searchLeads(String query);
}
