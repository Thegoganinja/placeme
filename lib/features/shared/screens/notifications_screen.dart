import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          TextButton(
            onPressed: () {},
            child: Text('Mark all read', style: GoogleFonts.poppins(color: AppColors.softGreen, fontSize: 13)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          _buildDateHeader('Today'),
          _buildNotification(
            icon: Icons.check_circle,
            iconColor: AppColors.success,
            title: 'Application Accepted',
            body: 'TechCorp Inc. has accepted your application for Flutter Developer.',
            time: '2 min ago',
            isUnread: true,
          ),
          _buildNotification(
            icon: Icons.work,
            iconColor: AppColors.softGreen,
            title: 'New Job Match',
            body: 'A new job matching your profile: Senior Mobile Developer at StartupX.',
            time: '1 hour ago',
            isUnread: true,
          ),
          _buildNotification(
            icon: Icons.message,
            iconColor: AppColors.primaryPink,
            title: 'New Message',
            body: 'DesignHub sent you a message about the UI Designer position.',
            time: '3 hours ago',
            isUnread: false,
          ),
          _buildDateHeader('Yesterday'),
          _buildNotification(
            icon: Icons.event,
            iconColor: AppColors.info,
            title: 'Interview Scheduled',
            body: 'Your interview with CloudBase is scheduled for March 5, 2026 at 2:00 PM.',
            time: '1 day ago',
            isUnread: false,
          ),
          _buildNotification(
            icon: Icons.star,
            iconColor: AppColors.warning,
            title: 'Profile Viewed',
            body: 'DataFlow viewed your profile 3 times this week.',
            time: '1 day ago',
            isUnread: false,
          ),
          _buildDateHeader('This Week'),
          _buildNotification(
            icon: Icons.trending_up,
            iconColor: AppColors.softGreen,
            title: 'Application Update',
            body: 'Your application for Backend Developer at InnovateTech is under review.',
            time: '3 days ago',
            isUnread: false,
          ),
          _buildNotification(
            icon: Icons.person_add,
            iconColor: AppColors.primaryPink,
            title: 'New Follower',
            body: 'MegaCorp started following your profile.',
            time: '5 days ago',
            isUnread: false,
          ),
        ],
      ),
    );
  }

  Widget _buildDateHeader(String text) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Text(
          text,
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
      );

  Widget _buildNotification({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String body,
    required String time,
    required bool isUnread,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isUnread ? AppColors.softGreen.withOpacity(0.05) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        border: isUnread ? Border.all(color: AppColors.softGreen.withOpacity(0.2)) : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: isUnread ? FontWeight.w600 : FontWeight.w500,
                        ),
                      ),
                    ),
                    if (isUnread)
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(color: AppColors.softGreen, shape: BoxShape.circle),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(body, style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textSecondary, height: 1.4)),
                const SizedBox(height: 6),
                Text(time, style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textSecondary)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
