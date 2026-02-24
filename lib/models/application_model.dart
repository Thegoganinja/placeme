class Application {
  final String id;
  final String jobId;
  final String studentId;
  final String jobTitle;
  final String companyName;
  final String? companyLogoUrl;
  final String studentName;
  final String? resumeUrl;
  final String? coverLetter;
  final String status; // 'pending', 'reviewed', 'shortlisted', 'rejected', 'hired'
  final DateTime appliedAt;
  final DateTime updatedAt;

  Application({
    required this.id,
    required this.jobId,
    required this.studentId,
    required this.jobTitle,
    required this.companyName,
    this.companyLogoUrl,
    required this.studentName,
    this.resumeUrl,
    this.coverLetter,
    this.status = 'pending',
    required this.appliedAt,
    required this.updatedAt,
  });

  factory Application.fromJson(Map<String, dynamic> json) {
    return Application(
      id: json['id'] as String,
      jobId: json['job_id'] as String,
      studentId: json['student_id'] as String,
      jobTitle: json['job_title'] as String? ?? '',
      companyName: json['company_name'] as String? ?? '',
      companyLogoUrl: json['company_logo_url'] as String?,
      studentName: json['student_name'] as String? ?? '',
      resumeUrl: json['resume_url'] as String?,
      coverLetter: json['cover_letter'] as String?,
      status: json['status'] as String? ?? 'pending',
      appliedAt: DateTime.parse(json['applied_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'job_id': jobId,
      'student_id': studentId,
      'job_title': jobTitle,
      'company_name': companyName,
      'company_logo_url': companyLogoUrl,
      'student_name': studentName,
      'resume_url': resumeUrl,
      'cover_letter': coverLetter,
      'status': status,
      'applied_at': appliedAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  String get statusLabel {
    switch (status) {
      case 'pending':
        return 'Pending';
      case 'reviewed':
        return 'Reviewed';
      case 'shortlisted':
        return 'Shortlisted';
      case 'rejected':
        return 'Rejected';
      case 'hired':
        return 'Hired';
      default:
        return 'Unknown';
    }
  }
}
