class JobPosting {
  final String id;
  final String companyId;
  final String companyName;
  final String? companyLogoUrl;
  final String title;
  final String description;
  final String? location;
  final String jobType; // 'full-time', 'part-time', 'internship', 'contract'
  final String experienceLevel; // 'entry', 'mid', 'senior', 'lead'
  final double? salaryMin;
  final double? salaryMax;
  final String? salaryCurrency;
  final List<String> requirements;
  final List<String> skills;
  final List<String> benefits;
  final bool isActive;
  final DateTime? deadline;
  final int applicantCount;
  final int viewCount;
  final DateTime createdAt;
  final DateTime updatedAt;

  JobPosting({
    required this.id,
    required this.companyId,
    required this.companyName,
    this.companyLogoUrl,
    required this.title,
    required this.description,
    this.location,
    required this.jobType,
    required this.experienceLevel,
    this.salaryMin,
    this.salaryMax,
    this.salaryCurrency = 'INR',
    this.requirements = const [],
    this.skills = const [],
    this.benefits = const [],
    this.isActive = true,
    this.deadline,
    this.applicantCount = 0,
    this.viewCount = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  String get salaryRange {
    if (salaryMin == null && salaryMax == null) return 'Not disclosed';
    final currency = salaryCurrency ?? 'INR';
    if (salaryMin != null && salaryMax != null) {
      return '$currency ${_formatSalary(salaryMin!)} - ${_formatSalary(salaryMax!)}';
    }
    if (salaryMin != null) return '$currency ${_formatSalary(salaryMin!)}+';
    return 'Up to $currency ${_formatSalary(salaryMax!)}';
  }

  static String _formatSalary(double salary) {
    if (salary >= 100000) {
      return '${(salary / 100000).toStringAsFixed(1)}L';
    } else if (salary >= 1000) {
      return '${(salary / 1000).toStringAsFixed(0)}K';
    }
    return salary.toStringAsFixed(0);
  }

  factory JobPosting.fromJson(Map<String, dynamic> json) {
    return JobPosting(
      id: json['id'] as String,
      companyId: json['company_id'] as String,
      companyName: json['company_name'] as String? ?? '',
      companyLogoUrl: json['company_logo_url'] as String?,
      title: json['title'] as String,
      description: json['description'] as String,
      location: json['location'] as String?,
      jobType: json['job_type'] as String,
      experienceLevel: json['experience_level'] as String,
      salaryMin: (json['salary_min'] as num?)?.toDouble(),
      salaryMax: (json['salary_max'] as num?)?.toDouble(),
      salaryCurrency: json['salary_currency'] as String? ?? 'INR',
      requirements: (json['requirements'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      skills: (json['skills'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      benefits: (json['benefits'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      isActive: json['is_active'] as bool? ?? true,
      deadline: json['deadline'] != null
          ? DateTime.parse(json['deadline'] as String)
          : null,
      applicantCount: json['applicant_count'] as int? ?? 0,
      viewCount: json['view_count'] as int? ?? 0,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'company_id': companyId,
      'company_name': companyName,
      'company_logo_url': companyLogoUrl,
      'title': title,
      'description': description,
      'location': location,
      'job_type': jobType,
      'experience_level': experienceLevel,
      'salary_min': salaryMin,
      'salary_max': salaryMax,
      'salary_currency': salaryCurrency,
      'requirements': requirements,
      'skills': skills,
      'benefits': benefits,
      'is_active': isActive,
      'deadline': deadline?.toIso8601String(),
      'applicant_count': applicantCount,
      'view_count': viewCount,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}
