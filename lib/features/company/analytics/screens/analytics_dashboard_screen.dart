import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';

class AnalyticsDashboardScreen extends StatelessWidget {
  const AnalyticsDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Analytics'),
        actions: [
          DropdownButton<String>(
            value: 'This Month',
            underline: const SizedBox(),
            items: ['This Week', 'This Month', 'This Year']
                .map((s) => DropdownMenuItem(value: s, child: Text(s, style: GoogleFonts.poppins(fontSize: 13))))
                .toList(),
            onChanged: (v) {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Overview cards
            Row(
              children: [
                Expanded(child: _statCard('Total Views', '1,248', Icons.visibility, AppColors.primaryPink, '+12%')),
                const SizedBox(width: 12),
                Expanded(child: _statCard('Applications', '86', Icons.description, AppColors.softGreen, '+23%')),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _statCard('Interviews', '14', Icons.event, AppColors.info, '+5%')),
                const SizedBox(width: 12),
                Expanded(child: _statCard('Hires', '3', Icons.check_circle, AppColors.success, '+50%')),
              ],
            ),
            const SizedBox(height: 24),
            // Applications chart placeholder
            _sectionTitle('Applications Over Time'),
            const SizedBox(height: 12),
            Container(
              height: 200,
              decoration: BoxDecoration(
                color: AppColors.lightGray.withOpacity(0.2),
                borderRadius: BorderRadius.circular(16),
              ),
              child: CustomPaint(
                size: const Size(double.infinity, 200),
                painter: _ChartPainter(),
              ),
            ),
            const SizedBox(height: 24),
            // Top performing jobs
            _sectionTitle('Top Performing Jobs'),
            const SizedBox(height: 12),
            _jobPerformanceCard('Flutter Developer', 42, 12, 3),
            _jobPerformanceCard('UI/UX Designer', 28, 8, 2),
            _jobPerformanceCard('Backend Engineer', 16, 5, 1),
            const SizedBox(height: 24),
            // Source breakdown
            _sectionTitle('Application Sources'),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10)],
              ),
              child: Column(
                children: [
                  _sourceRow('Direct Search', 45, AppColors.softGreen),
                  const SizedBox(height: 12),
                  _sourceRow('Job Boards', 30, AppColors.primaryPink),
                  const SizedBox(height: 12),
                  _sourceRow('Referrals', 15, AppColors.info),
                  const SizedBox(height: 12),
                  _sourceRow('Social Media', 10, AppColors.warning),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Conversion funnel
            _sectionTitle('Conversion Funnel'),
            const SizedBox(height: 12),
            _funnelStep('Applied', 86, 1.0),
            _funnelStep('Screened', 52, 0.60),
            _funnelStep('Interviewed', 14, 0.16),
            _funnelStep('Offered', 5, 0.06),
            _funnelStep('Hired', 3, 0.035),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String t) => Text(
        t,
        style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
      );

  Widget _statCard(String title, String value, IconData icon, Color color, String change) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(10)),
                child: Icon(icon, color: color, size: 18),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(color: AppColors.success.withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
                child: Text(change, style: GoogleFonts.poppins(fontSize: 11, color: AppColors.success, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(value, style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
          Text(title, style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  Widget _jobPerformanceCard(String title, int apps, int interviews, int hires) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8)],
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(title, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500)),
          ),
          _miniStat('Apps', apps, AppColors.softGreen),
          const SizedBox(width: 16),
          _miniStat('Int.', interviews, AppColors.info),
          const SizedBox(width: 16),
          _miniStat('Hired', hires, AppColors.success),
        ],
      ),
    );
  }

  Widget _miniStat(String label, int value, Color color) {
    return Column(
      children: [
        Text('$value', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700, color: color)),
        Text(label, style: GoogleFonts.poppins(fontSize: 10, color: AppColors.textSecondary)),
      ],
    );
  }

  Widget _sourceRow(String source, int percent, Color color) {
    return Row(
      children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3))),
        const SizedBox(width: 10),
        Expanded(child: Text(source, style: GoogleFonts.poppins(fontSize: 13))),
        SizedBox(
          width: 120,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(value: percent / 100, backgroundColor: AppColors.lightGray.withOpacity(0.5), color: color, minHeight: 6),
          ),
        ),
        const SizedBox(width: 10),
        Text('$percent%', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600)),
      ],
    );
  }

  Widget _funnelStep(String text, int count, double fraction) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(width: 80, child: Text(text, style: GoogleFonts.poppins(fontSize: 13))),
          const SizedBox(width: 8),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: fraction,
                minHeight: 24,
                backgroundColor: AppColors.lightGray.withOpacity(0.3),
                color: AppColors.softGreen.withOpacity(0.3 + fraction * 0.7),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text('$count', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _ChartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.softGreen.withOpacity(0.3)
      ..style = PaintingStyle.fill;

    final linePaint = Paint()
      ..color = AppColors.softGreen
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;

    final points = [
      Offset(0, size.height * 0.7),
      Offset(size.width * 0.15, size.height * 0.55),
      Offset(size.width * 0.3, size.height * 0.6),
      Offset(size.width * 0.45, size.height * 0.35),
      Offset(size.width * 0.6, size.height * 0.4),
      Offset(size.width * 0.75, size.height * 0.2),
      Offset(size.width, size.height * 0.25),
    ];

    // Fill area
    final path = Path()..moveTo(0, size.height);
    for (final p in points) {
      path.lineTo(p.dx, p.dy);
    }
    path.lineTo(size.width, size.height);
    path.close();
    canvas.drawPath(path, paint);

    // Line
    final linePath = Path()..moveTo(points[0].dx, points[0].dy);
    for (int i = 1; i < points.length; i++) {
      linePath.lineTo(points[i].dx, points[i].dy);
    }
    canvas.drawPath(linePath, linePaint);

    // Dots
    final dotPaint = Paint()..color = AppColors.softGreen;
    for (final p in points) {
      canvas.drawCircle(p, 4, dotPaint);
      canvas.drawCircle(p, 2, Paint()..color = Colors.white);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
