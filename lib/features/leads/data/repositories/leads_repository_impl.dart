import '../../../../core/network/network_info.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/lead.dart';
import '../../domain/repositories/leads_repository.dart';
import '../datasources/leads_local_data_source.dart';
import '../datasources/leads_remote_data_source.dart';
import '../models/lead_model.dart';

class LeadsRepositoryImpl implements LeadsRepository {
  final LeadsRemoteDataSource remoteDataSource;
  final LeadsLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  LeadsRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  @override
  Future<Result<List<Lead>>> getLeads() async {
    if (await networkInfo.isConnected) {
      try {
        final leadModels = await remoteDataSource.getLeads();
        await localDataSource.cacheLeads(leadModels);
        return Success(leadModels);
      } catch (e) {
        try {
          final cachedLeads = await localDataSource.getCachedLeads();
          return Success(cachedLeads);
        } catch (cacheError) {
          return Error(ServerFailure('Failed to get leads: ${e.toString()}'));
        }
      }
    } else {
      try {
        final cachedLeads = await localDataSource.getCachedLeads();
        return Success(cachedLeads);
      } catch (e) {
        return Error(NetworkFailure('No internet connection and no cached data'));
      }
    }
  }

  @override
  Future<Result<Lead>> getLeadById(String id) async {
    if (await networkInfo.isConnected) {
      try {
        final lead = await remoteDataSource.getLeadById(id);
        await localDataSource.cacheLead(lead);
        return Success(lead);
      } catch (e) {
        try {
          final cachedLead = await localDataSource.getCachedLeadById(id);
          if (cachedLead != null) {
            return Success(cachedLead);
          } else {
            return Error(ServerFailure('Lead not found'));
          }
        } catch (cacheError) {
          return Error(ServerFailure('Failed to get lead: ${e.toString()}'));
        }
      }
    } else {
      try {
        final cachedLead = await localDataSource.getCachedLeadById(id);
        if (cachedLead != null) {
          return Success(cachedLead);
        } else {
          return Error(NetworkFailure('No internet connection and lead not found in cache'));
        }
      } catch (e) {
        return Error(NetworkFailure('No internet connection and no cached data'));
      }
    }
  }

  @override
  Future<Result<Lead>> createLead(Lead lead) async {
    if (await networkInfo.isConnected) {
      try {
        final leadModel = LeadModel.fromEntity(lead);
        final createdLead = await remoteDataSource.createLead(leadModel);
        await localDataSource.cacheLead(createdLead);
        return Success(createdLead);
      } catch (e) {
        return Error(ServerFailure('Failed to create lead: ${e.toString()}'));
      }
    } else {
      return Error(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Result<Lead>> updateLead(Lead lead) async {
    if (await networkInfo.isConnected) {
      try {
        final leadModel = LeadModel.fromEntity(lead);
        final updatedLead = await remoteDataSource.updateLead(leadModel);
        await localDataSource.cacheLead(updatedLead);
        return Success(updatedLead);
      } catch (e) {
        return Error(ServerFailure('Failed to update lead: ${e.toString()}'));
      }
    } else {
      return Error(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Result<void>> deleteLead(String id) async {
    if (await networkInfo.isConnected) {
      try {
        await remoteDataSource.deleteLead(id);
        await localDataSource.deleteCachedLead(id);
        return Success(null);
      } catch (e) {
        return Error(ServerFailure('Failed to delete lead: ${e.toString()}'));
      }
    } else {
      return Error(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Result<List<Lead>>> searchLeads(String query) async {
    try {
      final leads = await getLeads();
      if (leads.isSuccess) {
        final filteredLeads = leads.data!.where((lead) =>
            lead.title.toLowerCase().contains(query.toLowerCase()) ||
            lead.description.toLowerCase().contains(query.toLowerCase()) ||
            lead.source?.toLowerCase().contains(query.toLowerCase()) == true ||
            lead.assignedTo?.toLowerCase().contains(query.toLowerCase()) == true
        ).toList();
        return Success(filteredLeads);
      } else {
        return Error(leads.failure!);
      }
    } catch (e) {
      return Error(ServerFailure('Failed to search leads: ${e.toString()}'));
    }
  }
}
