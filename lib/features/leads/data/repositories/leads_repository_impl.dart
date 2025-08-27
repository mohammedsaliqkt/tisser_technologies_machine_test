import '../../../../core/network/network_info.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/app_logger.dart';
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
    AppLogger.leads('LeadsRepository: Getting all leads');

    if (await networkInfo.isConnected) {
      AppLogger.network('Network connected, fetching leads from remote source');
      try {
        final leadModels = await remoteDataSource.getLeads();
        AppLogger.database('Caching ${leadModels.length} leads locally');
        await localDataSource.cacheLeads(leadModels);
        AppLogger.leads(
          'Successfully retrieved ${leadModels.length} leads from remote',
        );
        return Success(leadModels);
      } catch (e) {
        AppLogger.warning(
          'Remote fetch failed, attempting to load from cache: $e',
        );
        try {
          final cachedLeads = await localDataSource.getCachedLeads();
          AppLogger.leads(
            'Successfully loaded ${cachedLeads.length} leads from cache',
          );
          return Success(cachedLeads);
        } catch (cacheError) {
          AppLogger.error('Both remote and cache failed: $cacheError');
          return Error(ServerFailure('Failed to load leads: ${e.toString()}'));
        }
      }
    } else {
      AppLogger.warning('No internet connection, loading from cache');
      try {
        final cachedLeads = await localDataSource.getCachedLeads();
        AppLogger.leads(
          'Successfully loaded ${cachedLeads.length} leads from cache (offline)',
        );
        return Success(cachedLeads);
      } catch (e) {
        AppLogger.error('Cache load failed while offline: $e');
        return Error(CacheFailure('No internet connection and no cached data'));
      }
    }
  }

  @override
  Future<Result<LeadModel>> getLeadById(String id) async {
    AppLogger.leads('LeadsRepository: Getting lead by ID: $id');

    // Special case: if ID is "add", this means we're creating a new lead
    if (id == 'add') {
      AppLogger.warning(
        'Invalid lead ID "add" - this should be handled by routing',
      );
      return Error(
        ServerFailure(
          'Invalid lead ID. Use proper navigation for creating new leads.',
        ),
      );
    }

    if (await networkInfo.isConnected) {
      AppLogger.network('Network connected, fetching lead from remote source');
      try {
        final lead = await remoteDataSource.getLeadById(id);
        AppLogger.database('Caching lead locally: ${lead.title}');
        await localDataSource.cacheLead(lead);
        AppLogger.leads('Successfully retrieved lead: ${lead.title}');
        return Success(lead);
      } catch (e) {
        AppLogger.warning(
          'Remote fetch failed, attempting to load from cache: $e',
        );
        try {
          final cachedLead = await localDataSource.getCachedLeadById(id);
          if (cachedLead != null) {
            AppLogger.leads(
              'Successfully loaded lead from cache: ${cachedLead.title}',
            );
            return Success(cachedLead);
          } else {
            AppLogger.error('Lead not found in cache');
            return Error(ServerFailure('Lead not found'));
          }
        } catch (cacheError) {
          AppLogger.error('Cache lookup failed: $cacheError');
          return Error(ServerFailure('Lead not found'));
        }
      }
    } else {
      AppLogger.network('No network connection, attempting to load from cache');
      try {
        final cachedLead = await localDataSource.getCachedLeadById(id);
        if (cachedLead != null) {
          AppLogger.leads(
            'Successfully loaded lead from cache: ${cachedLead.title}',
          );
          return Success(cachedLead);
        } else {
          AppLogger.error('Lead not found in cache and no network connection');
          return Error(
            NetworkFailure(
              'No internet connection and lead not available offline',
            ),
          );
        }
      } catch (e) {
        AppLogger.error('Cache lookup failed: $e');
        return Error(CacheFailure('Failed to load cached data'));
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
        final filteredLeads = leads.data!
            .where(
              (lead) =>
                  lead.title.toLowerCase().contains(query.toLowerCase()) ||
                  lead.description.toLowerCase().contains(
                    query.toLowerCase(),
                  ) ||
                  lead.source?.toLowerCase().contains(query.toLowerCase()) ==
                      true ||
                  lead.assignedTo?.toLowerCase().contains(
                        query.toLowerCase(),
                      ) ==
                      true,
            )
            .toList();
        return Success(filteredLeads);
      } else {
        return Error(leads.failure!);
      }
    } catch (e) {
      return Error(ServerFailure('Failed to search leads: ${e.toString()}'));
    }
  }
}
