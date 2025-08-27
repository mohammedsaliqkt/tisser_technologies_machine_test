import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/error/exceptions.dart';
import '../models/lead_model.dart';

abstract class LeadsLocalDataSource {
  Future<List<LeadModel>> getCachedLeads();
  Future<void> cacheLeads(List<LeadModel> leads);
  Future<LeadModel?> getCachedLeadById(String id);
  Future<void> cacheLead(LeadModel lead);
  Future<void> deleteCachedLead(String id);
  Future<void> clearCache();
}

class LeadsLocalDataSourceImpl implements LeadsLocalDataSource {
  final SharedPreferences sharedPreferences;
  static const String leadsKey = 'cached_leads';

  LeadsLocalDataSourceImpl(this.sharedPreferences);

  @override
  Future<List<LeadModel>> getCachedLeads() async {
    try {
      final jsonString = sharedPreferences.getString(leadsKey);
      if (jsonString != null) {
        final List<dynamic> jsonList = json.decode(jsonString);
        return jsonList.map((json) => LeadModel.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      throw CacheException('Failed to get cached leads: ${e.toString()}');
    }
  }

  @override
  Future<void> cacheLeads(List<LeadModel> leads) async {
    try {
      final jsonList = leads.map((lead) => lead.toJson()).toList();
      final jsonString = json.encode(jsonList);
      await sharedPreferences.setString(leadsKey, jsonString);
    } catch (e) {
      throw CacheException('Failed to cache leads: ${e.toString()}');
    }
  }

  @override
  Future<LeadModel?> getCachedLeadById(String id) async {
    try {
      final leads = await getCachedLeads();
      for (final lead in leads) {
        if (lead.id == id) {
          return lead;
        }
      }
      return null;
    } catch (e) {
      throw CacheException('Failed to get cached lead by id: ${e.toString()}');
    }
  }

  @override
  Future<void> cacheLead(LeadModel lead) async {
    try {
      final leads = await getCachedLeads();
      
      // Remove existing lead with same id if exists
      leads.removeWhere((existingLead) => existingLead.id == lead.id);
      
      // Add the new/updated lead
      leads.add(lead);
      
      // Cache the updated list
      await cacheLeads(leads);
    } catch (e) {
      throw CacheException('Failed to cache lead: ${e.toString()}');
    }
  }

  @override
  Future<void> deleteCachedLead(String id) async {
    try {
      final leads = await getCachedLeads();
      leads.removeWhere((lead) => lead.id == id);
      await cacheLeads(leads);
    } catch (e) {
      throw CacheException('Failed to delete cached lead: ${e.toString()}');
    }
  }

  @override
  Future<void> clearCache() async {
    try {
      await sharedPreferences.remove(leadsKey);
    } catch (e) {
      throw CacheException('Failed to clear cache: ${e.toString()}');
    }
  }
}
