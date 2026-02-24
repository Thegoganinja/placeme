import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';

class BookmarkedJobsScreen extends StatefulWidget {
  const BookmarkedJobsScreen({super.key});

  @override
  State<BookmarkedJobsScreen> createState() => _BookmarkedJobsScreenState();
}

class _BookmarkedJobsScreenState extends State<BookmarkedJobsScreen> {
  final List<_MockBookmark> _bookmarks = [
    _MockBookmark('Flutter Developer', 'TechCorp Inc.', '₹8-12 LPA', 'Bangalore', 'Full-time', true),
    _MockBookmark('UI/UX Designer', 'DesignHub', '₹6-10 LPA', 'Remote', 'Full-time', true),
    _MockBookmark('Mobile Developer', 'StartupX', '₹10-15 LPA', 'Hyderabad', 'Contract', true),
    _MockBookmark('Full Stack Developer', 'CloudBase', '₹12-18 LPA', 'Mumbai', 'Full-time', true),
    _MockBookmark('React Native Dev', 'InnovateTech', '₹9-13 LPA', 'Pune', 'Full-time', true),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Saved Jobs')),
      body: _bookmarks.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.bookmark_border, size: 64, color: AppColors.lightGray),
                  const SizedBox(height: 16),
                  Text('No saved jobs yet',
                      style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
                  const SizedBox(height: 8),
                  Text('Bookmark jobs to view them here',
                      style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textSecondary)),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _bookmarks.length,
              itemBuilder: (context, index) {
                final b = _bookmarks[index];
                return Dismissible(
                  key: Key(b.title + b.company),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                      color: AppColors.error.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.delete_outline, color: AppColors.error),
                  ),
                  onDismissed: (_) => setState(() => _bookmarks.removeAt(index)),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)],
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(colors: [AppColors.primaryPink, AppColors.lightPeach]),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: Text(b.company[0],
                                style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(b.title,
                                  style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600)),
                              Text(b.company,
                                  style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary)),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  _chip(b.salary),
                                  const SizedBox(width: 6),
                                  _chip(b.location),
                                  const SizedBox(width: 6),
                                  _chip(b.type),
                                ],
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.bookmark, color: AppColors.softGreen),
                          onPressed: () => setState(() => _bookmarks.removeAt(index)),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  Widget _chip(String text) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: AppColors.lightPeach.withOpacity(0.5),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(text, style: GoogleFonts.poppins(fontSize: 10, color: AppColors.textSecondary)),
      );
}

class _MockBookmark {
  final String title;
  final String company;
  final String salary;
  final String location;
  final String type;
  bool isSaved;
  _MockBookmark(this.title, this.company, this.salary, this.location, this.type, this.isSaved);
}
