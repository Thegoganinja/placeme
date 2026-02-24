import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_service.dart';
import '../../models/student_profile_model.dart';

class StudentService {
  final _client = SupabaseService.client;

  Future<StudentProfile?> getProfile(String userId) async {
    try {
      final response = await _client
          .from('student_profiles')
          .select()
          .eq('user_id', userId)
          .maybeSingle();
      if (response == null) return null;
      return StudentProfile.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  Future<void> updateProfile(String userId, Map<String, dynamic> data) async {
    data['updated_at'] = DateTime.now().toIso8601String();
    await _client.from('student_profiles').update(data).eq('user_id', userId);
  }

  Future<List<Education>> getEducations(String profileId) async {
    try {
      final response = await _client
          .from('educations')
          .select()
          .eq('profile_id', profileId)
          .order('start_date', ascending: false);
      return (response as List)
          .map((e) => Education.fromJson(e))
          .toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> addEducation(String profileId, Education edu) async {
    final data = edu.toJson();
    data['profile_id'] = profileId;
    data.remove('id');
    await _client.from('educations').insert(data);
  }

  Future<void> deleteEducation(String id) async {
    await _client.from('educations').delete().eq('id', id);
  }

  Future<List<Experience>> getExperiences(String profileId) async {
    try {
      final response = await _client
          .from('experiences')
          .select()
          .eq('profile_id', profileId)
          .order('start_date', ascending: false);
      return (response as List)
          .map((e) => Experience.fromJson(e))
          .toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> addExperience(String profileId, Experience exp) async {
    final data = exp.toJson();
    data['profile_id'] = profileId;
    data.remove('id');
    await _client.from('experiences').insert(data);
  }

  Future<void> deleteExperience(String id) async {
    await _client.from('experiences').delete().eq('id', id);
  }

  Future<String?> uploadResume(String userId, String filePath, String fileName) async {
    try {
      final path = 'resumes/$userId/$fileName';
      await _client.storage.from('documents').upload(path, File(filePath));
      return _client.storage.from('documents').getPublicUrl(path);
    } catch (e) {
      return null;
    }
  }
}

