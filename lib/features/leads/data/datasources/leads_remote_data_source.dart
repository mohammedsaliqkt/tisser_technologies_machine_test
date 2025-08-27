import 'package:dio/dio.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../models/lead_model.dart';

abstract class LeadsRemoteDataSource {
  Future<List<LeadModel>> getLeads();
  Future<LeadModel> getLeadById(String id);
  Future<LeadModel> createLead(LeadModel lead);
  Future<LeadModel> updateLead(LeadModel lead);
  Future<void> deleteLead(String id);
}

class LeadsRemoteDataSourceImpl implements LeadsRemoteDataSource {
  final Dio dio;
  final Uuid uuid = const Uuid();

  LeadsRemoteDataSourceImpl(this.dio);

  @override
  Future<List<LeadModel>> getLeads() async {
    try {
      // Using JSONPlaceholder API posts as mock leads data
      final response = await dio.get(AppConstants.postsEndpoint);
      
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        return data.map((json) => LeadModel.fromJson(json)).toList();
      } else {
        throw ServerException('Failed to fetch leads: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw NetworkException('Network error: ${e.message}');
    } catch (e) {
      throw ServerException('Failed to fetch leads: ${e.toString()}');
    }
  }

  @override
  Future<LeadModel> getLeadById(String id) async {
    try {
      final response = await dio.get('${AppConstants.postsEndpoint}/$id');
      
      if (response.statusCode == 200) {
        return LeadModel.fromJson(response.data);
      } else {
        throw ServerException('Failed to fetch lead: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw NetworkException('Network error: ${e.message}');
    } catch (e) {
      throw ServerException('Failed to fetch lead: ${e.toString()}');
    }
  }

  @override
  Future<LeadModel> createLead(LeadModel lead) async {
    try {
      // Create lead with new ID
      final newLead = lead.copyWith(
        id: uuid.v4(),
        createdDate: DateTime.now(),
      );

      // Mock API call - in real app this would POST to your API
      final response = await dio.post(
        AppConstants.postsEndpoint,
        data: newLead.toJson(),
      );
      
      if (response.statusCode == 201 || response.statusCode == 200) {
        // Return the created lead with the generated ID
        return newLead;
      } else {
        throw ServerException('Failed to create lead: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw NetworkException('Network error: ${e.message}');
    } catch (e) {
      throw ServerException('Failed to create lead: ${e.toString()}');
    }
  }

  @override
  Future<LeadModel> updateLead(LeadModel lead) async {
    try {
      final updatedLead = lead.copyWith(
        updatedDate: DateTime.now(),
      );

      // Mock API call - in real app this would PUT to your API
      final response = await dio.put(
        '${AppConstants.postsEndpoint}/${lead.id}',
        data: updatedLead.toJson(),
      );
      
      if (response.statusCode == 200) {
        return updatedLead;
      } else {
        throw ServerException('Failed to update lead: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw NetworkException('Network error: ${e.message}');
    } catch (e) {
      throw ServerException('Failed to update lead: ${e.toString()}');
    }
  }

  @override
  Future<void> deleteLead(String id) async {
    try {
      // Mock API call - in real app this would DELETE from your API
      final response = await dio.delete('${AppConstants.postsEndpoint}/$id');
      
      if (response.statusCode != 200 && response.statusCode != 204) {
        throw ServerException('Failed to delete lead: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw NetworkException('Network error: ${e.message}');
    } catch (e) {
      throw ServerException('Failed to delete lead: ${e.toString()}');
    }
  }
}
