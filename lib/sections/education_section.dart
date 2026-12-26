import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/portfolio_models.dart';
import '../services/portfolio_data_service.dart';
import '../widgets/custom_loader.dart';

class EducationSection extends StatelessWidget {
  const EducationSection({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Education>>(
      stream: PortfolioDataService.instance.getEducation(),
      builder: (context, snap) {
        if (!snap.hasData) {
          return const SizedBox(height: 160, child: CustomLoader(text: 'Loading education...'));
        }
        final items = snap.data!;
        if (items.isEmpty) return const SizedBox.shrink();

        final screenWidth = MediaQuery.of(context).size.width;
        final isDesktop = screenWidth > 800;
        final isMobile = screenWidth < 600;

        return Container(
          padding: EdgeInsets.symmetric(
            horizontal: isDesktop ? 100 : 24,
            vertical: 60,
          ),
          child: Column(
            children: [
              Text(
                'Education',
                style: GoogleFonts.poppins(
                  fontSize: isDesktop ? 40 : (isMobile ? 28 : 32),
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.2),
              const SizedBox(height: 10),
              Container(width: 60, height: 4, color: const Color(0xFF38BDF8))
                  .animate()
                  .scaleX(delay: 200.ms),
              const SizedBox(height: 40),
              ...items.asMap().entries.map((entry) {
                final item = entry.value;
                return Container(
                  width: double.infinity,
                  margin: EdgeInsets.only(
                    bottom: 16,
                    left: isDesktop ? 40 : 0,
                    right: isDesktop ? 40 : 0,
                  ),
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E293B),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white10),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.degree,
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        item.institution,
                        style: GoogleFonts.poppins(
                          color: const Color(0xFF38BDF8),
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        [
                          if (item.duration.isNotEmpty) item.duration,
                          if (item.detail.isNotEmpty) item.detail,
                          if (item.location.isNotEmpty) item.location,
                        ].join('  •  '),
                        style: GoogleFonts.poppins(color: Colors.white54, fontSize: 13),
                      ),
                    ],
                  ),
                ).animate().fadeIn(delay: Duration(milliseconds: 120 * entry.key)).slideY(begin: 0.08);
              }),
            ],
          ),
        );
      },
    );
  }
}
