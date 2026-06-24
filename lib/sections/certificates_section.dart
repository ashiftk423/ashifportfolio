import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/portfolio_models.dart';
import '../models/portfolio_display_mode.dart';
import '../services/portfolio_data_service.dart';
import '../widgets/custom_loader.dart';
import '../widgets/infinite_wheel_carousel.dart';
import '../widgets/maintenance_public_layer.dart';
import '../widgets/portfolio_detail_dialog.dart';

class CertificatesSection extends StatefulWidget {
  const CertificatesSection({super.key});

  @override
  State<CertificatesSection> createState() => _CertificatesSectionState();
}

class _CertificatesSectionState extends State<CertificatesSection> {
  PortfolioDisplayMode? _layoutOverride;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<ProfileInfo>(
      stream: PortfolioDataService.instance.getProfileInfo(),
      builder: (context, profileSnap) {
        final defaultLayout = profileSnap.data?.certificatesDisplayMode ?? PortfolioDisplayMode.grid;
        final layout = _layoutOverride ?? defaultLayout;

        return StreamBuilder<List<Certificate>>(
          stream: PortfolioDataService.instance.getCertificates(),
          builder: (context, snap) {
            if (!snap.hasData) {
              return const SizedBox(height: 200, child: CustomLoader(text: 'Loading certificates...'));
            }
            final certs = snap.data!;

            final screenWidth = MediaQuery.of(context).size.width;
            final isDesktop = screenWidth > 800;
            final isMobile = screenWidth < 600;

            if (certs.isEmpty) {
              return Container(
                padding: EdgeInsets.symmetric(
                  horizontal: isDesktop ? 100 : 24,
                  vertical: 60,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      'Certificates',
                      style: GoogleFonts.poppins(
                        fontSize: isDesktop ? 40 : (isMobile ? 28 : 32),
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.2),
                    const SizedBox(height: 10),
                    Container(width: 60, height: 4, color: const Color(0xFF38BDF8)).animate().scaleX(delay: 200.ms),
                    const SizedBox(height: 24),
                    const MaintenanceEmptySectionFiller(
                      caption: 'Certificates section coming back shortly.',
                      imageLeadingOnWide: false,
                    ),
                  ],
                ),
              );
            }

            return Container(
              padding: EdgeInsets.symmetric(
                horizontal: isDesktop ? 100 : 24,
                vertical: 60,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    'Certificates',
                    style: GoogleFonts.poppins(
                      fontSize: isDesktop ? 40 : (isMobile ? 28 : 32),
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.2),
                  const SizedBox(height: 10),
                  Container(width: 60, height: 4, color: const Color(0xFF38BDF8)).animate().scaleX(delay: 200.ms),
                  const SizedBox(height: 20),
                  SectionLayoutToggle(
                    mode: layout,
                    onChanged: (m) => setState(() => _layoutOverride = m),
                  ).animate().fadeIn(delay: 280.ms),
                  const SizedBox(height: 36),
                  if (layout == PortfolioDisplayMode.wheel)
                    InfiniteWheelCarousel(
                      itemCount: certs.length,
                      height: isMobile ? 400 : 440,
                      itemBuilder: (context, i) => _CertificateCard(
                        cert: certs[i],
                        index: i,
                        inWheel: true,
                      ),
                    )
                  else
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: isDesktop ? 3 : (screenWidth > 600 ? 2 : 1),
                        childAspectRatio: isDesktop ? 0.82 : (screenWidth > 600 ? 0.78 : 0.72),
                        crossAxisSpacing: 24,
                        mainAxisSpacing: 24,
                      ),
                      itemCount: certs.length,
                      itemBuilder: (context, i) => _CertificateCard(cert: certs[i], index: i),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _CertificateCard extends StatefulWidget {
  final Certificate cert;
  final int index;
  final bool inWheel;

  const _CertificateCard({
    required this.cert,
    required this.index,
    this.inWheel = false,
  });

  @override
  State<_CertificateCard> createState() => _CertificateCardState();
}

class _CertificateCardState extends State<_CertificateCard> {
  bool _isHovered = false;

  void _openDetails() {
    showPortfolioDetailDialog(
      context,
      PortfolioDetailSpec.fromCertificate(widget.cert),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.sizeOf(context).width < 600;
    final cardWidth = widget.inWheel ? (isMobile ? 280.0 : 320.0) : null;
    final cardHeight = widget.inWheel ? (isMobile ? 380.0 : 420.0) : null;

    final card = MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: _openDetails,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: cardWidth,
          height: cardHeight,
          transform: Matrix4.identity()..scale(_isHovered ? 1.03 : 1.0),
          decoration: BoxDecoration(
            color: const Color(0xFF1E293B),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _isHovered ? const Color(0xFF38BDF8) : Colors.white10),
            boxShadow: _isHovered
                ? [BoxShadow(color: const Color(0xFF38BDF8).withValues(alpha: 0.2), blurRadius: 20, spreadRadius: 2)]
                : [],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
                  child: CertificateThumbnail(imageUrl: widget.cert.imageUrl),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  border: Border(top: BorderSide(color: Colors.white10)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.cert.title,
                      style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${widget.cert.issuer} • ${widget.cert.date}',
                      style: GoogleFonts.poppins(color: const Color(0xFF38BDF8), fontSize: 12),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ).animate().fadeIn(delay: Duration(milliseconds: 100 * widget.index)).slideY(begin: 0.1),
    );

    return card;
  }
}