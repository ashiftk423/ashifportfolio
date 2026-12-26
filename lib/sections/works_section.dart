import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/portfolio_models.dart';
import '../services/portfolio_data_service.dart';
import '../widgets/custom_loader.dart';
import '../widgets/project_screenshot_presenter.dart';
import '../widgets/maintenance_public_layer.dart';
import '../widgets/portfolio_detail_dialog.dart';
import '../widgets/infinite_wheel_carousel.dart';
import '../widgets/portfolio_network_image.dart';
import '../widgets/project_cover_fallback.dart';
import '../models/portfolio_display_mode.dart';

class WorksSection extends StatefulWidget {
  const WorksSection({super.key});

  @override
  State<WorksSection> createState() => _WorksSectionState();
}

class _WorksSectionState extends State<WorksSection> {
  PortfolioDisplayMode? _layoutOverride;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<ProfileInfo>(
      stream: PortfolioDataService.instance.getProfileInfo(),
      builder: (context, profileSnap) {
        final defaultLayout = profileSnap.data?.projectsDisplayMode ?? PortfolioDisplayMode.grid;
        final layout = _layoutOverride ?? defaultLayout;

        return StreamBuilder<List<Project>>(
          stream: PortfolioDataService.instance.getProjects(),
          builder: (context, snap) {
            if (!snap.hasData) {
              return const SizedBox(height: 300, child: CustomLoader(text: 'Loading projects...'));
            }
            final projects = snap.data!;

            final screenWidth = MediaQuery.of(context).size.width;
            final isMobile = screenWidth < 600;

            return Column(
              children: [
                ShaderMask(
                  shaderCallback: (bounds) => const LinearGradient(
                    colors: [Color(0xFF38BDF8), Color(0xFFA855F7)],
                  ).createShader(bounds),
                  child: Text(
                    "My Masterpieces",
                    style: GoogleFonts.poppins(
                      fontSize: isMobile ? 28 : 36,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ).animate().fadeIn(duration: 800.ms).slideX(begin: 0.3),

                const SizedBox(height: 12),
                Text(
                  'A showcase of my best work',
                  style: GoogleFonts.poppins(color: Colors.white54, fontSize: 14),
                ).animate().fadeIn(delay: 200.ms),

                if (projects.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  SectionLayoutToggle(
                    mode: layout,
                    onChanged: (m) => setState(() => _layoutOverride = m),
                  ).animate().fadeIn(delay: 280.ms),
                ],

                const SizedBox(height: 36),

                if (projects.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    child: Column(
                      children: [
                        Text(
                          'No projects yet. Add some from the Admin Dashboard!',
                          style: GoogleFonts.poppins(color: Colors.white54, fontSize: 15),
                          textAlign: TextAlign.center,
                        ),
                        const MaintenanceEmptySectionFiller(
                          caption: 'Site polish in progress — projects will shine here soon.',
                        ),
                      ],
                    ),
                  )
                else if (layout == PortfolioDisplayMode.wheel)
                  InfiniteWheelCarousel(
                    itemCount: projects.length,
                    height: isMobile ? 520 : 580,
                    itemBuilder: (context, i) => WorkCard(
                      project: projects[i],
                      index: i,
                      inWheel: true,
                    ),
                  )
                else
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40.0),
                    child: Wrap(
                      spacing: isMobile ? 20 : 40,
                      runSpacing: isMobile ? 20 : 40,
                      alignment: WrapAlignment.center,
                      children: projects.asMap().entries.map((entry) {
                        return WorkCard(
                          project: entry.value,
                          index: entry.key,
                        );
                      }).toList(),
                    ),
                  ),
              ],
            );
          },
        );
      },
    );
  }
}

class WorkCard extends StatefulWidget {
  final Project project;
  final int index;
  final bool inWheel;

  const WorkCard({
    super.key,
    required this.project,
    required this.index,
    this.inWheel = false,
  });

  @override
  State<WorkCard> createState() => _WorkCardState();
}

class _WorkCardState extends State<WorkCard> {
  int _currentImageIndex = 0;
  Timer? _timer;
  late final PageController _pageController;
  bool _isHovered = false;
  bool _isExpanded = false;
  List<ScreenshotKind> _imageKinds = const [];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    if (widget.project.images.isNotEmpty) {
      _imageKinds = List.filled(widget.project.images.length, ScreenshotKind.tablet);
      PortfolioImageCache.warmUrls(widget.project.images);
    }
    if (widget.project.images.length > 1) _startTimer();
    _loadImageKinds();
  }

  @override
  void didUpdateWidget(covariant WorkCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.project.images.join('|') == widget.project.images.join('|')) return;
    _timer?.cancel();
    _timer = null;
    _currentImageIndex = 0;
    if (_pageController.hasClients) {
      _pageController.jumpToPage(0);
    }
    _imageKinds = widget.project.images.isEmpty
        ? const []
        : List.filled(widget.project.images.length, ScreenshotKind.tablet);
    if (widget.project.images.isNotEmpty) {
      PortfolioImageCache.warmUrls(widget.project.images);
      _loadImageKinds();
    }
    if (widget.project.images.length > 1) _startTimer();
  }

  Future<void> _loadImageKinds() async {
    if (widget.project.images.isEmpty) return;
    final kinds = await loadKindsForUrls(widget.project.images);
    if (mounted) setState(() => _imageKinds = kinds);
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (mounted && widget.project.images.isNotEmpty) {
        _goToImage((_currentImageIndex + 1) % widget.project.images.length);
      }
    });
  }

  void _goToImage(int index) {
    if (widget.project.images.isEmpty) return;
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
    );
  }

  void _goNext() {
    if (widget.project.images.length <= 1) return;
    final nextIndex = (_currentImageIndex + 1) % widget.project.images.length;
    _goToImage(nextIndex);
  }

  void _goPrevious() {
    if (widget.project.images.length <= 1) return;
    final previousIndex = (_currentImageIndex - 1 + widget.project.images.length) % widget.project.images.length;
    _goToImage(previousIndex);
  }

  Future<void> _openDetailsPopup() async {
    await showPortfolioDetailDialog(
      context,
      PortfolioDetailSpec.fromProject(widget.project),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    final hasLink = widget.project.link != null && widget.project.link!.isNotEmpty;
    final hasLongText = widget.project.description.trim().length > 180;
    final collapsedHeight = isMobile ? 470.0 : 540.0;
    final expandedHeight = isMobile ? 620.0 : 700.0;
    final cardWidth = widget.inWheel ? (isMobile ? 300.0 : 340.0) : (isMobile ? screenWidth - 48 : 350.0);
    final cardHeight = widget.inWheel ? (isMobile ? 480.0 : 540.0) : (_isExpanded ? expandedHeight : collapsedHeight);

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
          transform: Matrix4.identity()
            ..translate(0.0, _isHovered ? -10.0 : 0.0, 0.0)
            ..scale(_isHovered ? 1.04 : 1.0),
          width: cardWidth,
          height: cardHeight,
          decoration: BoxDecoration(
            color: const Color(0xFF1E293B),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: _isHovered
                    ? const Color(0xFF38BDF8).withValues(alpha: 0.35)
                    : Colors.black26,
                blurRadius: _isHovered ? 40 : 15,
                spreadRadius: _isHovered ? 5 : 0,
                offset: const Offset(0, 10),
              ),
            ],
            border: Border.all(
              color: _isHovered
                  ? const Color(0xFF38BDF8).withValues(alpha: 0.5)
                  : Colors.white10,
              width: 1,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
              // Image Carousel
              if (widget.project.images.isNotEmpty)
                GestureDetector(
                  onTap: _openDetailsPopup,
                  behavior: HitTestBehavior.opaque,
                  child: SizedBox(
                  height: isMobile ? 180 : 220,
                  child: Stack(
                    children: [
                      PageView.builder(
                        controller: _pageController,
                        itemCount: widget.project.images.length,
                        onPageChanged: (index) {
                          setState(() {
                            _currentImageIndex = index;
                          });
                        },
                        itemBuilder: (context, index) {
                          if (widget.project.images.isEmpty || index >= _imageKinds.length) {
                            return const MenAtWorkCardPlaceholder();
                          }
                          return ProjectScreenshotPresenter(
                            imageUrl: widget.project.images[index],
                            kind: _imageKinds[index],
                          );
                        },
                      ),
                      // Image indicators
                      if (widget.project.images.length > 1)
                        Positioned(
                          bottom: 10,
                          left: 0,
                          right: 0,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(widget.project.images.length, (i) {
                              return AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                margin: const EdgeInsets.symmetric(horizontal: 3),
                                width: i == _currentImageIndex ? 18 : 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(3),
                                  color: i == _currentImageIndex
                                      ? const Color(0xFF38BDF8)
                                      : Colors.white38,
                                ),
                              );
                            }),
                          ),
                        ),
                      if (widget.project.images.length > 1)
                        Positioned(
                          left: 10,
                          top: 0,
                          bottom: 0,
                          child: Center(
                            child: _NavButton(
                              icon: Icons.chevron_left_rounded,
                              onTap: () {
                                _goPrevious();
                              },
                            ),
                          ),
                        ),
                      if (widget.project.images.length > 1)
                        Positioned(
                          right: 10,
                          top: 0,
                          bottom: 0,
                          child: Center(
                            child: _NavButton(
                              icon: Icons.chevron_right_rounded,
                              onTap: () {
                                _goNext();
                              },
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                )
              else if (projectCoverAssetFor(widget.project.heading) != null)
                GestureDetector(
                  onTap: _openDetailsPopup,
                  child: ProjectCoverFallback(
                    heading: widget.project.heading,
                    height: isMobile ? 180 : 220,
                  ),
                )
              else
                MenAtWorkCardPlaceholder(height: isMobile ? 180 : 220),

              // Description
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(22.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                    GestureDetector(
                      onTap: _openDetailsPopup,
                      behavior: HitTestBehavior.opaque,
                      child: Text(
                        widget.project.heading,
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF38BDF8),
                          fontSize: 18,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: GestureDetector(
                        onTap: _openDetailsPopup,
                        behavior: HitTestBehavior.opaque,
                        child: _isExpanded
                            ? SingleChildScrollView(
                                child: Text(
                                  widget.project.description,
                                  style: GoogleFonts.poppins(
                                    color: Colors.white70,
                                    height: 1.6,
                                    fontSize: 13,
                                  ),
                                ),
                              )
                            : Align(
                                alignment: Alignment.topLeft,
                                child: Text(
                                  widget.project.description,
                                  maxLines: 6,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.poppins(
                                    color: Colors.white70,
                                    height: 1.6,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                      ),
                    ),
                    if (hasLongText && !widget.inWheel) ...[
                      const SizedBox(height: 6),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton(
                          style: TextButton.styleFrom(
                            foregroundColor: const Color(0xFF38BDF8),
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          onPressed: () => setState(() => _isExpanded = !_isExpanded),
                          child: Text(
                            _isExpanded ? 'Show less (compact card)' : 'Read more',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],

                    // Optional Project Link
                    if (hasLink) ...[
                      const Divider(color: Colors.white10),
                      const SizedBox(height: 10),
                      GestureDetector(
                        onTap: () async {
                          final uri = Uri.parse(widget.project.link!);
                          if (await canLaunchUrl(uri)) await launchUrl(uri, mode: LaunchMode.externalApplication);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF38BDF8), Color(0xFFA855F7)],
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.open_in_new_rounded, color: Colors.white, size: 16),
                              const SizedBox(width: 8),
                              Text(
                                'View Project',
                                style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13),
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
            ],
          ),
        ),
      )
          .animate(delay: Duration(milliseconds: 100 * widget.index))
          .fadeIn(duration: 600.ms)
          .slideY(begin: 0.2, curve: Curves.easeOutQuad),
    );
  }
}

class _NavButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _NavButton({
    required this.icon,
    required this.onTap,
  });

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
