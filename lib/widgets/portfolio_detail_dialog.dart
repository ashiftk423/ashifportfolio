import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/portfolio_models.dart';
import 'keyboard_scroll_shortcuts.dart';
import 'maintenance_public_layer.dart';
import 'project_screenshot_presenter.dart';

enum PortfolioDetailImageMode {
  /// Framed project screenshots with carousel.
  projectGallery,

  /// Full certificate visible — no crop; pinch-zoom in popup.
  certificateDocument,
}

class PortfolioDetailSpec {
  final String title;
  final String? subtitle;
  final String description;
  final List<String> imageUrls;
  final PortfolioDetailImageMode imageMode;
  final String? actionLabel;
  final String? actionUrl;

  const PortfolioDetailSpec({
    required this.title,
    this.subtitle,
    this.description = '',
    this.imageUrls = const [],
    this.imageMode = PortfolioDetailImageMode.projectGallery,
    this.actionLabel,
    this.actionUrl,
  });

  factory PortfolioDetailSpec.fromProject(Project project) {
    final link = project.link?.trim();
    return PortfolioDetailSpec(
      title: project.heading,
      description: project.description,
      imageUrls: project.images,
      imageMode: PortfolioDetailImageMode.projectGallery,
      actionLabel: link != null && link.isNotEmpty ? 'Open Project' : null,
      actionUrl: link,
    );
  }

  factory PortfolioDetailSpec.fromCertificate(Certificate certificate) {
    final link = certificate.link.trim();
    return PortfolioDetailSpec(
      title: certificate.title,
      subtitle: '${certificate.issuer} • ${certificate.date}',
      imageUrls: certificate.imageUrl.isNotEmpty ? [certificate.imageUrl] : const [],
      imageMode: PortfolioDetailImageMode.certificateDocument,
      actionLabel: link.isNotEmpty ? 'Verify Certificate' : null,
      actionUrl: link.isNotEmpty ? link : null,
    );
  }

  bool get hasAction => actionLabel != null && actionUrl != null && actionUrl!.isNotEmpty;
}

Future<void> showPortfolioDetailDialog(
  BuildContext context,
  PortfolioDetailSpec spec,
) {
  return showDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.72),
    builder: (_) => PortfolioDetailDialog(spec: spec),
  );
}

class PortfolioDetailDialog extends StatefulWidget {
  final PortfolioDetailSpec spec;

  const PortfolioDetailDialog({super.key, required this.spec});

  @override
  State<PortfolioDetailDialog> createState() => _PortfolioDetailDialogState();
}

class _PortfolioDetailDialogState extends State<PortfolioDetailDialog> {
  late final Future<List<ScreenshotKind>>? _kindsFuture;
  final _scrollController = ScrollController();

  PortfolioDetailSpec get spec => widget.spec;

  @override
  void initState() {
    super.initState();
    if (spec.imageMode == PortfolioDetailImageMode.projectGallery && spec.imageUrls.isNotEmpty) {
      _kindsFuture = loadKindsForUrls(spec.imageUrls);
    } else {
      _kindsFuture = null;
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _openActionUrl() async {
    final url = spec.actionUrl;
    if (url == null || url.isEmpty) return;
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final dialogWidth = width < 900 ? width * 0.92 : 860.0;
    final certMode = spec.imageMode == PortfolioDetailImageMode.certificateDocument;
    final mediaHeight = certMode ? (width < 600 ? 360.0 : 440.0) : 320.0;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      backgroundColor: const Color(0xFF0F172A),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        width: dialogWidth,
        constraints: BoxConstraints(maxHeight: certMode ? 860 : 780),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white12),
        ),
        child: Column(
          children: [
            SizedBox(
              height: mediaHeight,
              child: _DetailMediaPanel(
                spec: spec,
                kindsFuture: _kindsFuture,
              ),
            ),
            Expanded(
              child: KeyboardScrollShortcuts(
                controller: _scrollController,
                child: SingleChildScrollView(
                  controller: _scrollController,
                  padding: const EdgeInsets.fromLTRB(22, 20, 22, 22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  spec.title,
                                  style: GoogleFonts.poppins(
                                    color: const Color(0xFF38BDF8),
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                if (spec.subtitle != null && spec.subtitle!.isNotEmpty) ...[
                                  const SizedBox(height: 6),
                                  Text(
                                    spec.subtitle!,
                                    style: GoogleFonts.poppins(
                                      color: Colors.white54,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close_rounded, color: Colors.white70),
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                        ],
                      ),
                      if (spec.description.trim().isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Text(
                          spec.description,
                          style: GoogleFonts.poppins(
                            color: Colors.white70,
                            fontSize: 14,
                            height: 1.75,
                          ),
                        ),
                      ],
                      if (certMode && spec.imageUrls.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Text(
                          'Pinch or scroll to inspect every corner of the certificate.',
                          style: GoogleFonts.poppins(
                            color: Colors.white38,
                            fontSize: 12,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                      if (spec.hasAction) ...[
                        const SizedBox(height: 20),
                        GestureDetector(
                          onTap: _openActionUrl,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF38BDF8), Color(0xFFA855F7)],
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.open_in_new_rounded, color: Colors.white, size: 16),
                                const SizedBox(width: 8),
                                Text(
                                  spec.actionLabel!,
                                  style: GoogleFonts.poppins(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailMediaPanel extends StatelessWidget {
  final PortfolioDetailSpec spec;
  final Future<List<ScreenshotKind>>? kindsFuture;

  const _DetailMediaPanel({
    required this.spec,
    required this.kindsFuture,
  });

  @override
  Widget build(BuildContext context) {
    if (spec.imageUrls.isEmpty) {
      return const MenAtWorkCardPlaceholder();
    }

    if (spec.imageMode == PortfolioDetailImageMode.certificateDocument) {
      return _CertificateDocumentViewer(url: spec.imageUrls.first);
    }

    return FutureBuilder<List<ScreenshotKind>>(
      future: kindsFuture,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done || !snap.hasData) {
          return const Center(
            child: SizedBox(
              width: 32,
              height: 32,
              child: CircularProgressIndicator(
                strokeWidth: 2.8,
                color: Color(0xFF38BDF8),
              ),
            ),
          );
        }
        final viewport = MediaQuery.sizeOf(context).width;
        final slides = buildSlideSpecs(spec.imageUrls, snap.data!, viewport);
        return _ProjectSlideCarousel(slides: slides);
      },
    );
  }
}

/// Shows the full certificate — [BoxFit.contain] + pinch zoom, never cropped.
class _CertificateDocumentViewer extends StatelessWidget {
  final String url;

  const _CertificateDocumentViewer({required this.url});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Color(0xFF0F172A),
        borderRadius: BorderRadius.vertical(top: Radius.circular(19)),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(19)),
        child: InteractiveViewer(
          minScale: 0.6,
          maxScale: 5,
          panEnabled: true,
          scaleEnabled: true,
          boundaryMargin: const EdgeInsets.all(24),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Image.network(
                url,
                fit: BoxFit.contain,
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;
                  return const SizedBox(
                    width: 36,
                    height: 36,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.8,
                      color: Color(0xFF38BDF8),
                    ),
                  );
                },
                errorBuilder: (_, __, ___) => const MenAtWorkCardPlaceholder(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Thumbnail for certificate cards — full document visible, never cropped.
class CertificateThumbnail extends StatelessWidget {
  final String? imageUrl;

  const CertificateThumbnail({super.key, required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    if (imageUrl == null || imageUrl!.isEmpty) {
      return const MenAtWorkCardPlaceholder();
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(
          child: Image.network(
            imageUrl!,
            fit: BoxFit.cover,
            alignment: Alignment.center,
            errorBuilder: (_, __, ___) => const ColoredBox(color: Color(0xFF0F172A)),
          ),
        ),
        Positioned.fill(
          child: ImageFiltered(
            imageFilter: ui.ImageFilter.blur(sigmaX: 24, sigmaY: 24),
            child: Image.network(
              imageUrl!,
              fit: BoxFit.cover,
              alignment: Alignment.center,
              errorBuilder: (_, __, ___) => const SizedBox.shrink(),
            ),
          ),
        ),
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFF0F172A).withValues(alpha: 0.25),
                  const Color(0xFF0F172A).withValues(alpha: 0.55),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(10),
          child: Image.network(
            imageUrl!,
            fit: BoxFit.contain,
            width: double.infinity,
            height: double.infinity,
            loadingBuilder: (context, child, progress) {
              if (progress == null) return child;
              return const Center(
                child: SizedBox(
                  width: 28,
                  height: 28,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: Color(0xFF38BDF8),
                  ),
                ),
              );
            },
            errorBuilder: (_, __, ___) => const MenAtWorkCardPlaceholder(),
          ),
        ),
      ],
    );
  }
}

class _ProjectSlideCarousel extends StatefulWidget {
  final List<ScreenshotSlideSpec> slides;

  const _ProjectSlideCarousel({required this.slides});

  @override
  State<_ProjectSlideCarousel> createState() => _ProjectSlideCarouselState();
}

class _ProjectSlideCarouselState extends State<_ProjectSlideCarousel> {
  late final PageController _controller;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _controller = PageController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _go(int delta) {
    if (widget.slides.length <= 1) return;
    final next = (_index + delta + widget.slides.length) % widget.slides.length;
    _controller.animateToPage(
      next,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.slides.isEmpty) return const SizedBox.shrink();

    return Stack(
      children: [
        PageView.builder(
          controller: _controller,
          itemCount: widget.slides.length,
          onPageChanged: (i) => setState(() => _index = i),
          itemBuilder: (context, i) => ProjectScreenshotSlide(spec: widget.slides[i]),
        ),
        if (widget.slides.length > 1) ...[
          Positioned(
            left: 12,
            top: 0,
            bottom: 0,
            child: Center(
              child: _CarouselNavButton(
                icon: Icons.chevron_left_rounded,
                onTap: () => _go(-1),
              ),
            ),
          ),
          Positioned(
            right: 12,
            top: 0,
            bottom: 0,
            child: Center(
              child: _CarouselNavButton(
                icon: Icons.chevron_right_rounded,
                onTap: () => _go(1),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 10,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(widget.slides.length, (i) {
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: i == _index ? 16 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(3),
                    color: i == _index ? const Color(0xFF38BDF8) : Colors.white38,
                  ),
                );
              }),
            ),
          ),
        ],
      ],
    );
  }
}

class _CarouselNavButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _CarouselNavButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withValues(alpha: 0.35),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: 30,
          height: 30,
          alignment: Alignment.center,
          child: Icon(icon, color: Colors.white, size: 20),
        ),
      ),
    );
  }
}
