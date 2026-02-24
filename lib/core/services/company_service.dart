import 'supabase_service.dart';
import '../../models/company_profile_model.dart';

class CompanyService {
  final _client = SupabaseService.client;

  Future<CompanyProfile?> getProfile(String userId) async {
    try {
      final response = await _client
          .from('company_profiles')
          .select()
          .eq('user_id', userId)
          .maybeSingle();
      if (response == null) return null;
      return CompanyProfile.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  Future<void> updateProfile(String userId, Map<String, dynamic> data) async {
    data['updated_at'] = DateTime.now().toIso8601String();
    await _client.from('company_profiles').update(data).eq('user_id', userId);
  }

  Future<void> createProfile(Map<String, dynamic> data) async {
    await _client.from('company_profiles').insert(data);
  }
}
