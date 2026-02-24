import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../models/job_posting_model.dart';
import '../../../../widgets/custom_button.dart';

class JobDetailScreen extends StatefulWidget {
  final JobPosting job;
  final bool hasApplied;
  final bool isBookmarked;
  final VoidCallback? onApply;
  final VoidCallback? onBookmark;

  const JobDetailScreen({
    super.key,
    required this.job,
    this.hasApplied = false,
    this.isBookmarked = false,
    this.onApply,
    this.onBookmark,
  });

  @override
  State<JobDetailScreen> createState() => _JobDetailScreenState();
}

class _JobDetailScreenState extends State<JobDetailScreen> {
  late bool _isBookmarked;

  @override
  void initState() {
    super.initState();
    _isBookmarked = widget.isBookmarked;
  }

  @override
  Widget build(BuildContext context) {
    final job = widget.job;
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // App bar with gradient
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.primaryPink, AppColors.softGreen],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 40),
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(Icons.business, size: 32, color: AppColors.darkGray),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        job.companyName,
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            actions: [
              IconButton(
                icon: Icon(
                  _isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                  color: Colors.white,
                ),
                onPressed: () {
                  setState(() => _isBookmarked = !_isBookmarked);
                  widget.onBookmark?.call();
                },
              ),
              IconButton(
                icon: const Icon(Icons.share, color: Colors.white),
                onPressed: () {},
              ),
            ],
          ),
          // Content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title & info
                  Text(
                    job.title,
                    style: GoogleFonts.poppins(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      _infoChip(Icons.location_on_outlined, job.location ?? 'Remote'),
                      _infoChip(Icons.work_outline, job.jobType),
                      _infoChip(Icons.trending_up, job.experienceLevel),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Salary
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.softGreen.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.currency_rupee, color: AppColors.softGreen),
                        const SizedBox(width: 8),
                        Text(
                          job.salaryRange,
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.softGreen,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${job.applicantCount} applicants',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Description
                  _sectionTitle('Job Description'),
                  const SizedBox(height: 8),
                  Text(
                    job.description,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: AppColors.textPrimary,
                      height: 1.6,
                    ),
                  ),
                  if (job.requirements.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    _sectionTitle('Requirements'),
                    const SizedBox(height: 8),
                    ...job.requirements.map((r) => Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Padding(
                                padding: EdgeInsets.only(top: 6),
                                child: Icon(Icons.circle, size: 6, color: AppColors.softGreen),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(r,
                                    style: GoogleFonts.poppins(fontSize: 14, height: 1.5)),
                              ),
                            ],
                          ),
                        )),
                  ],
                  if (job.skills.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    _sectionTitle('Skills'),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: job.skills
                          .map((s) => Chip(
                                label: Text(s),
                                backgroundColor: AppColors.lightPeach,
                              ))
                          .toList(),
                    ),
                  ],
                  if (job.benefits.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    _sectionTitle('Benefits'),
                    const SizedBox(height: 8),
                    ...job.benefits.map((b) => Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            children: [
                              const Icon(Icons.check_circle, size: 18, color: AppColors.softGreen),
                              const SizedBox(width: 10),
                              Text(b, style: GoogleFonts.poppins(fontSize: 14)),
                            ],
                          ),
                        )),
                  ],
                  if (job.deadline != null) ...[
                    const SizedBox(height: 24),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.warning.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.schedule, color: AppColors.warning, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            'Deadline: ${_formatDate(job.deadline!)}',
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: AppColors.warning,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomSheet: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.surface,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: CustomButton(
          text: widget.hasApplied ? AppStrings.applied : AppStrings.apply,
          onPressed: widget.hasApplied ? null : widget.onApply,
          backgroundColor: widget.hasApplied ? AppColors.lightGray : null,
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) => Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      );

  Widget _infoChip(IconData icon, String text) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.lightPeach,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: AppColors.textSecondary),
            const SizedBox(width: 4),
            Text(text, style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textSecondary)),
          ],
        ),
      );

  String _formatDate(DateTime date) =>
      '${date.day}/${date.month}/${date.year}';
}
