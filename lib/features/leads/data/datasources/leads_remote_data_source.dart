import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/utils/app_logger.dart';
import '../models/lead_model.dart';

abstract class LeadsRemoteDataSource {
  Future<List<LeadModel>> getLeads();
  Future<LeadModel> getLeadById(String id);
  Future<LeadModel> createLead(LeadModel lead);
  Future<LeadModel> updateLead(LeadModel lead);
  Future<void> deleteLead(String id);
  Future<List<LeadModel>> searchLeads(String query);
}

class LeadsRemoteDataSourceImpl implements LeadsRemoteDataSource {
  final FirebaseFirestore firestore;
  final Uuid uuid = const Uuid();

  static const String collectionName = 'leads';

  LeadsRemoteDataSourceImpl(this.firestore);

  @override
  Future<List<LeadModel>> getLeads() async {
    AppLogger.network('Firestore: Fetching all leads');

    try {
      final QuerySnapshot snapshot = await firestore
          .collection(collectionName)
          .orderBy('createdDate', descending: true)
          .get();

      final leads = snapshot.docs
          .map((doc) => LeadModel.fromFirestore(doc))
          .toList();
      AppLogger.database(
        'Firestore: Successfully fetched ${leads.length} leads',
      );
      return leads;
    } on FirebaseException catch (e) {
      AppLogger.error(
        'Firestore Exception while fetching leads: ${e.code} - ${e.message}',
      );
      throw ServerException('Failed to fetch leads: ${e.message}');
    } catch (e) {
      AppLogger.error('Unexpected error while fetching leads: $e');
      throw ServerException('Failed to fetch leads: ${e.toString()}');
    }
  }

  @override
  Future<LeadModel> getLeadById(String id) async {
    try {
      final DocumentSnapshot doc = await firestore
          .collection(collectionName)
          .doc(id)
          .get();

      if (!doc.exists) {
        throw ServerException('Lead not found');
      }

      return LeadModel.fromFirestore(doc);
    } on FirebaseException catch (e) {
      throw ServerException('Failed to fetch lead: ${e.message}');
    } catch (e) {
      throw ServerException('Failed to fetch lead: ${e.toString()}');
    }
  }

  @override
  Future<LeadModel> createLead(LeadModel lead) async {
    AppLogger.network('Firestore: Creating new lead: ${lead.title}');

    try {
      // Generate new ID if not provided
      final id = lead.id.isEmpty ? uuid.v4() : lead.id;
      final leadWithId = lead.copyWith(id: id, createdDate: DateTime.now());

      await firestore
          .collection(collectionName)
          .doc(id)
          .set(leadWithId.toFirestore());

      AppLogger.database('Firestore: Successfully created lead with ID: $id');
      return leadWithId;
    } on FirebaseException catch (e) {
      AppLogger.error(
        'Firestore Exception while creating lead: ${e.code} - ${e.message}',
      );
      throw ServerException('Failed to create lead: ${e.message}');
    } catch (e) {
      AppLogger.error('Unexpected error while creating lead: $e');
      throw ServerException('Failed to create lead: ${e.toString()}');
    }
  }

  @override
  Future<LeadModel> updateLead(LeadModel lead) async {
    try {
      final updatedLead = lead.copyWith(updatedDate: DateTime.now());

      await firestore
          .collection(collectionName)
          .doc(lead.id)
          .update(updatedLead.toFirestore());

      return updatedLead;
    } on FirebaseException catch (e) {
      throw ServerException('Failed to update lead: ${e.message}');
    } catch (e) {
      throw ServerException('Failed to update lead: ${e.toString()}');
    }
  }

  @override
  Future<void> deleteLead(String id) async {
    try {
      await firestore.collection(collectionName).doc(id).delete();
    } on FirebaseException catch (e) {
      throw ServerException('Failed to delete lead: ${e.message}');
    } catch (e) {
      throw ServerException('Failed to delete lead: ${e.toString()}');
    }
  }

  @override
  Future<List<LeadModel>> searchLeads(String query) async {
    try {
      // Search in title and description fields
      final titleResults = await firestore
          .collection(collectionName)
          .where('title', isGreaterThanOrEqualTo: query)
          .where('title', isLessThan: '${query}z')
          .get();

      final descriptionResults = await firestore
          .collection(collectionName)
          .where('description', isGreaterThanOrEqualTo: query)
          .where('description', isLessThan: '${query}z')
          .get();

      // Combine and deduplicate results
      final Set<String> seenIds = {};
      final List<LeadModel> results = [];

      for (final doc in [...titleResults.docs, ...descriptionResults.docs]) {
        if (!seenIds.contains(doc.id)) {
          seenIds.add(doc.id);
          results.add(LeadModel.fromFirestore(doc));
        }
      }

      return results;
    } on FirebaseException catch (e) {
      throw ServerException('Failed to search leads: ${e.message}');
    } catch (e) {
      throw ServerException('Failed to search leads: ${e.toString()}');
    }
  }
}
