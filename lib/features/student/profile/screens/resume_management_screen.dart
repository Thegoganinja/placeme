import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../widgets/custom_button.dart';

class ResumeManagementScreen extends StatefulWidget {
  const ResumeManagementScreen({super.key});

  @override
  State<ResumeManagementScreen> createState() => _ResumeManagementScreenState();
}

class _ResumeManagementScreenState extends State<ResumeManagementScreen> {
  final List<_MockResume> _resumes = [
    _MockResume('John_Doe_Resume_2026.pdf', '245 KB', DateTime(2026, 2, 20), true),
    _MockResume('Cover_Letter_TechCorp.pdf', '120 KB', DateTime(2026, 2, 15), false),
    _MockResume('Portfolio_Summary.pdf', '1.2 MB', DateTime(2026, 1, 28), false),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Resume & Documents')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Upload area
            GestureDetector(
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('File picker would open here'),
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                );
              },
              child: Container(
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.softGreen.withOpacity(0.4), width: 2),
                  color: AppColors.softGreen.withOpacity(0.05),
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.softGreen.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.cloud_upload_outlined, size: 32, color: AppColors.softGreen),
                    ),
                    const SizedBox(height: 12),
                    Text('Upload Document',
                        style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Text('PDF, DOC up to 10MB',
                        style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textSecondary)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text('My Documents',
                style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.builder(
                itemCount: _resumes.length,
                itemBuilder: (context, index) {
                  final resume = _resumes[index];
                  return _buildResumeCard(resume);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResumeCard(_MockResume resume) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)],
        border: resume.isPrimary ? Border.all(color: AppColors.softGreen, width: 1.5) : null,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primaryPink.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.description, color: AppColors.primaryPink),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(resume.name,
                          style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500)),
                    ),
                    if (resume.isPrimary)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.softGreen.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text('Primary',
                            style: GoogleFonts.poppins(
                                fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.softGreen)),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${resume.size} • ${resume.date.day}/${resume.date.month}/${resume.date.year}',
                  style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            itemBuilder: (context) => [
              if (!resume.isPrimary)
                const PopupMenuItem(value: 'primary', child: Text('Set as primary')),
              const PopupMenuItem(value: 'download', child: Text('Download')),
              const PopupMenuItem(value: 'delete', child: Text('Delete')),
            ],
            onSelected: (v) {
              if (v == 'primary') {
                setState(() {
                  for (var r in _resumes) {
                    r.isPrimary = false;
                  }
                  resume.isPrimary = true;
                });
              } else if (v == 'delete') {
                setState(() => _resumes.remove(resume));
              }
            },
          ),
        ],
      ),
    );
  }
}

class _MockResume {
  final String name;
  final String size;
  final DateTime date;
  bool isPrimary;
  _MockResume(this.name, this.size, this.date, this.isPrimary);
}
