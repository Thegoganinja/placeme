import 'supabase_service.dart';

class BookmarkService {
  final _client = SupabaseService.client;

  Future<void> bookmarkJob(String userId, String jobId) async {
    await _client.from('bookmarks').upsert({
      'user_id': userId,
      'job_id': jobId,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Future<void> removeBookmark(String userId, String jobId) async {
    await _client
        .from('bookmarks')
        .delete()
        .eq('user_id', userId)
        .eq('job_id', jobId);
  }

  Future<bool> isBookmarked(String userId, String jobId) async {
    try {
      final response = await _client
          .from('bookmarks')
          .select('id')
          .eq('user_id', userId)
          .eq('job_id', jobId)
          .maybeSingle();
      return response != null;
    } catch (e) {
      return false;
    }
  }

  Future<List<String>> getBookmarkedJobIds(String userId) async {
    try {
      final response = await _client
          .from('bookmarks')
          .select('job_id')
          .eq('user_id', userId);
      return (response as List).map((e) => e['job_id'] as String).toList();
    } catch (e) {
      return [];
    }
  }
}
