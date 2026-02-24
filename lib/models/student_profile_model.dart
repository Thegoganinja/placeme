class StudentProfile {
  final String id;
  final String userId;
  final String fullName;
  final String? headline;
  final String? summary;
  final String? phone;
  final String? location;
  final String? avatarUrl;
  final String? linkedinUrl;
  final String? githubUrl;
  final String? portfolioUrl;
  final List<Education> educations;
  final List<Experience> experiences;
  final List<String> skills;
  final List<String> certifications;
  final DateTime createdAt;
  final DateTime updatedAt;

  StudentProfile({
    required this.id,
    required this.userId,
    required this.fullName,
    this.headline,
    this.summary,
    this.phone,
    this.location,
    this.avatarUrl,
    this.linkedinUrl,
    this.githubUrl,
    this.portfolioUrl,
    this.educations = const [],
    this.experiences = const [],
    this.skills = const [],
    this.certifications = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  factory StudentProfile.fromJson(Map<String, dynamic> json) {
    return StudentProfile(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      fullName: json['full_name'] as String,
      headline: json['headline'] as String?,
      summary: json['summary'] as String?,
      phone: json['phone'] as String?,
      location: json['location'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      linkedinUrl: json['linkedin_url'] as String?,
      githubUrl: json['github_url'] as String?,
      portfolioUrl: json['portfolio_url'] as String?,
      educations: (json['educations'] as List<dynamic>?)
              ?.map((e) => Education.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      experiences: (json['experiences'] as List<dynamic>?)
              ?.map((e) => Experience.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      skills: (json['skills'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      certifications: (json['certifications'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'full_name': fullName,
      'headline': headline,
      'summary': summary,
      'phone': phone,
      'location': location,
      'avatar_url': avatarUrl,
      'linkedin_url': linkedinUrl,
      'github_url': githubUrl,
      'portfolio_url': portfolioUrl,
      'skills': skills,
      'certifications': certifications,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}

class Education {
  final String? id;
  final String institution;
  final String degree;
  final String field;
  final double? gpa;
  final DateTime startDate;
  final DateTime? endDate;
  final bool isCurrent;

  Education({
    this.id,
    required this.institution,
    required this.degree,
    required this.field,
    this.gpa,
    required this.startDate,
    this.endDate,
    this.isCurrent = false,
  });

  factory Education.fromJson(Map<String, dynamic> json) {
    return Education(
      id: json['id'] as String?,
      institution: json['institution'] as String,
      degree: json['degree'] as String,
      field: json['field'] as String,
      gpa: (json['gpa'] as num?)?.toDouble(),
      startDate: DateTime.parse(json['start_date'] as String),
      endDate: json['end_date'] != null
          ? DateTime.parse(json['end_date'] as String)
          : null,
      isCurrent: json['is_current'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'institution': institution,
      'degree': degree,
      'field': field,
      'gpa': gpa,
      'start_date': startDate.toIso8601String(),
      'end_date': endDate?.toIso8601String(),
      'is_current': isCurrent,
    };
  }
}

class Experience {
  final String? id;
  final String company;
  final String title;
  final String? description;
  final String? location;
  final DateTime startDate;
  final DateTime? endDate;
  final bool isCurrent;

  Experience({
    this.id,
    required this.company,
    required this.title,
    this.description,
    this.location,
    required this.startDate,
    this.endDate,
    this.isCurrent = false,
  });

  factory Experience.fromJson(Map<String, dynamic> json) {
    return Experience(
      id: json['id'] as String?,
      company: json['company'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      location: json['location'] as String?,
      startDate: DateTime.parse(json['start_date'] as String),
      endDate: json['end_date'] != null
          ? DateTime.parse(json['end_date'] as String)
          : null,
      isCurrent: json['is_current'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'company': company,
      'title': title,
      'description': description,
      'location': location,
      'start_date': startDate.toIso8601String(),
      'end_date': endDate?.toIso8601String(),
      'is_current': isCurrent,
    };
  }
}
