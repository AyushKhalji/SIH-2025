import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:typed_data';

class SupabaseService {
  // Get Supabase client instance
  final supabase = Supabase.instance.client;

  // Insert beneficiary data
  Future<Map<String, dynamic>?> insertBeneficiary({
    required String applicationId,
    required String fullName,
    required String dateOfBirth,
    required String gender,
    required String phone,
    String? email,
    required String address,
    required String city,
    required String state,
    required String pincode,
    required String scheme,
    String? photoUrl,
    String? aadhaarUrl,  // ADD
    String? panUrl,      // ADD
    String? voterIdUrl,  // ADD
    String? rationCardUrl,  // ADD
  }) async {
    try {
      final response = await supabase.from('beneficiaries').insert({
        'application_id': applicationId,
        'full_name': fullName,
        'date_of_birth': dateOfBirth,
        'gender': gender,
        'phone': phone,
        'email': email,
        'address': address,
        'city': city,
        'state': state,
        'pincode': pincode,
        'scheme': scheme,
        'photo_url': photoUrl,
        'aadhaar_url': aadhaarUrl,      // ADD
        'pan_url': panUrl,              // ADD
        'voter_id_url': voterIdUrl,     // ADD
        'ration_card_url': rationCardUrl,  // ADD
        'status': 'pending',
      }).select().single();

      return response;
    } catch (e) {
      print('Error inserting beneficiary: $e');
      return null;
    }
  }

  // Get all beneficiaries
  Future<List<Map<String, dynamic>>> getAllBeneficiaries() async {
    try {
      final response = await supabase
          .from('beneficiaries')
          .select()
          .order('created_at', ascending: false);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('Error fetching beneficiaries: $e');
      return [];
    }
  }

  // Search beneficiary by application ID
  Future<Map<String, dynamic>?> getBeneficiaryByAppId(String appId) async {
    try {
      final response = await supabase
          .from('beneficiaries')
          .select()
          .eq('application_id', appId)
          .single();

      return response;
    } catch (e) {
      print('Error fetching beneficiary: $e');
      return null;
    }
  }
  // Update beneficiary status
Future<void> updateBeneficiaryStatus(String id, String newStatus) async {
  try {
    await supabase
        .from('beneficiaries')
        .update({'status': newStatus})
        .eq('id', id);
  } catch (e) {
    print('Error updating status: $e');
    rethrow;
  }
}
// Upload photo to Supabase Storage
Future<String?> uploadPhoto(Uint8List fileBytes, String fileName) async {
  try {
    // Create unique filename with timestamp
    final uniqueFileName = '${DateTime.now().millisecondsSinceEpoch}_$fileName';
    
    // Upload to Supabase Storage
    await supabase.storage
        .from('beneficiary_photos')
        .uploadBinary(uniqueFileName, fileBytes);
    
    // Get public URL
    final photoUrl = supabase.storage
        .from('beneficiary_photos')
        .getPublicUrl(uniqueFileName);
    
    print('Photo uploaded successfully: $photoUrl');
    return photoUrl;
  } catch (e) {
    print('Error uploading photo: $e');
    return null;
  }
}
// Upload document to Supabase Storage
Future<String?> uploadDocument(Uint8List fileBytes, String fileName, String documentType) async {
  try {
    final uniqueFileName = '${DateTime.now().millisecondsSinceEpoch}_${documentType}_$fileName';
    
    await supabase.storage
        .from('beneficiary_documents')
        .uploadBinary(uniqueFileName, fileBytes);
    
    final documentUrl = supabase.storage
        .from('beneficiary_documents')
        .getPublicUrl(uniqueFileName);
    
    print('Document uploaded successfully: $documentUrl');
    return documentUrl;
  } catch (e) {
    print('Error uploading document: $e');
    return null;
  }
}
}