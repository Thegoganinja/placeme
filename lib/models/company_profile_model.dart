class CompanyProfile {
  final String id;
  final String userId;
  final String companyName;
  final String? industry;
  final String? companySize;
  final String? description;
  final String? website;
  final String? logoUrl;
  final String? location;
  final String? email;
  final String? phone;
  final String? linkedinUrl;
  final String? culture;
  final List<String> benefits;
  final List<String> galleryUrls;
  final DateTime createdAt;
  final DateTime updatedAt;

  CompanyProfile({
    required this.id,
    required this.userId,
    required this.companyName,
    this.industry,
    this.companySize,
    this.description,
    this.website,
    this.logoUrl,
    this.location,
    this.email,
    this.phone,
    this.linkedinUrl,
    this.culture,
    this.benefits = const [],
    this.galleryUrls = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  factory CompanyProfile.fromJson(Map<String, dynamic> json) {
    return CompanyProfile(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      companyName: json['company_name'] as String,
      industry: json['industry'] as String?,
      companySize: json['company_size'] as String?,
      description: json['description'] as String?,
      website: json['website'] as String?,
      logoUrl: json['logo_url'] as String?,
      location: json['location'] as String?,
      email: json['email'] as String?,
      phone: json['phone'] as String?,
      linkedinUrl: json['linkedin_url'] as String?,
      culture: json['culture'] as String?,
      benefits: (json['benefits'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      galleryUrls: (json['gallery_urls'] as List<dynamic>?)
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
      'company_name': companyName,
      'industry': industry,
      'company_size': companySize,
      'description': description,
      'website': website,
      'logo_url': logoUrl,
      'location': location,
      'email': email,
      'phone': phone,
      'linkedin_url': linkedinUrl,
      'culture': culture,
      'benefits': benefits,
      'gallery_urls': galleryUrls,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}
