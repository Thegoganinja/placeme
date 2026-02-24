import 'supabase_service.dart';
import '../../models/job_posting_model.dart';

class JobService {
  final _client = SupabaseService.client;

  Future<List<JobPosting>> getAllJobs({
    String? searchQuery,
    String? location,
    String? jobType,
    String? experienceLevel,
    double? minSalary,
    double? maxSalary,
    int limit = 20,
    int offset = 0,
  }) async {
    try {
      var query = _client
          .from('job_postings')
          .select()
          .eq('is_active', true)
          .order('created_at', ascending: false)
          .range(offset, offset + limit - 1);

      final response = await query;
      List<JobPosting> jobs = (response as List)
          .map((e) => JobPosting.fromJson(e))
          .toList();

      // Client-side filtering for search
      if (searchQuery != null && searchQuery.isNotEmpty) {
        final q = searchQuery.toLowerCase();
        jobs = jobs.where((job) =>
            job.title.toLowerCase().contains(q) ||
            job.companyName.toLowerCase().contains(q) ||
            job.skills.any((s) => s.toLowerCase().contains(q))).toList();
      }
      if (location != null && location.isNotEmpty) {
        jobs = jobs.where((j) =>
            j.location?.toLowerCase().contains(location.toLowerCase()) ?? false).toList();
      }
      if (jobType != null && jobType != 'All') {
        jobs = jobs.where((j) =>
            j.jobType.toLowerCase() == jobType.toLowerCase()).toList();
      }
      if (experienceLevel != null && experienceLevel != 'All') {
        jobs = jobs.where((j) =>
            j.experienceLevel.toLowerCase() == experienceLevel.toLowerCase()).toList();
      }

      return jobs;
    } catch (e) {
      return [];
    }
  }

  Future<List<JobPosting>> getCompanyJobs(String companyId) async {
    try {
      final response = await _client
          .from('job_postings')
          .select()
          .eq('company_id', companyId)
          .order('created_at', ascending: false);
      return (response as List).map((e) => JobPosting.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<JobPosting?> getJobById(String jobId) async {
    try {
      final response = await _client
          .from('job_postings')
          .select()
          .eq('id', jobId)
          .single();
      return JobPosting.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  Future<void> createJob(Map<String, dynamic> data) async {
    data['created_at'] = DateTime.now().toIso8601String();
    data['updated_at'] = DateTime.now().toIso8601String();
    await _client.from('job_postings').insert(data);
  }

  Future<void> updateJob(String jobId, Map<String, dynamic> data) async {
    data['updated_at'] = DateTime.now().toIso8601String();
    await _client.from('job_postings').update(data).eq('id', jobId);
  }

  Future<void> deleteJob(String jobId) async {
    await _client.from('job_postings').delete().eq('id', jobId);
  }

  Future<void> toggleJobStatus(String jobId, bool isActive) async {
    await _client.from('job_postings').update({
      'is_active': isActive,
      'updated_at': DateTime.now().toIso8601String(),
    }).eq('id', jobId);
  }
}
