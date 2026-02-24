import 'supabase_service.dart';
import '../../models/application_model.dart';

class ApplicationService {
  final _client = SupabaseService.client;

  Future<void> applyToJob({
    required String jobId,
    required String studentId,
    required String jobTitle,
    required String companyName,
    required String studentName,
    String? companyLogoUrl,
    String? resumeUrl,
    String? coverLetter,
  }) async {
    await _client.from('applications').insert({
      'job_id': jobId,
      'student_id': studentId,
      'job_title': jobTitle,
      'company_name': companyName,
      'student_name': studentName,
      'company_logo_url': companyLogoUrl,
      'resume_url': resumeUrl,
      'cover_letter': coverLetter,
      'status': 'pending',
      'applied_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
    });
  }

  // Alias used by ApplicationsScreen
  Future<List<Application>> getUserApplications(String userId) async {
    return getStudentApplications(userId);
  }

  Future<List<Application>> getAllApplications() async {
    try {
      final response = await _client
          .from('applications')
          .select()
          .order('applied_at', ascending: false);
      return (response as List).map((e) => Application.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<List<Application>> getStudentApplications(String studentId) async {
    try {
      final response = await _client
          .from('applications')
          .select()
          .eq('student_id', studentId)
          .order('applied_at', ascending: false);
      return (response as List).map((e) => Application.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<List<Application>> getJobApplications(String jobId) async {
    try {
      final response = await _client
          .from('applications')
          .select()
          .eq('job_id', jobId)
          .order('applied_at', ascending: false);
      return (response as List).map((e) => Application.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<List<Application>> getCompanyApplications(String companyId) async {
    try {
      final response = await _client
          .from('applications')
          .select('*, job_postings!inner(company_id)')
          .eq('job_postings.company_id', companyId)
          .order('applied_at', ascending: false);
      return (response as List).map((e) => Application.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> updateApplicationStatus(String applicationId, String status) async {
    await _client.from('applications').update({
      'status': status,
      'updated_at': DateTime.now().toIso8601String(),
    }).eq('id', applicationId);
  }

  Future<bool> hasApplied(String studentId, String jobId) async {
    try {
      final response = await _client
          .from('applications')
          .select('id')
          .eq('student_id', studentId)
          .eq('job_id', jobId)
          .maybeSingle();
      return response != null;
    } catch (e) {
      return false;
    }
  }
}
