import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/portfolio_display_mode.dart';

/// Infinite horizontal wheel — snaps each item to center, neighbour cards peek on sides.
class InfiniteWheelCarousel extends StatefulWidget {
  const InfiniteWheelCarousel({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    required this.height,
    this.viewportFraction,
    this.loopMultiplier = 800,
  });

  final int itemCount;
  final Widget Function(BuildContext context, int index) itemBuilder;
  final double height;
  final double? viewportFraction;
  final int loopMultiplier;

  @override
  State<InfiniteWheelCarousel> createState() => _InfiniteWheelCarouselState();
}

class _InfiniteWheelCarouselState extends State<InfiniteWheelCarousel> {
  PageController? _controller;
  int _lastHapticIndex = -1;

  int get _count => widget.itemCount;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _ensureController();
  }

  @override
  void didUpdateWidget(InfiniteWheelCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.itemCount != widget.itemCount) {
      _controller?.dispose();
      _controller = null;
      _lastHapticIndex = -1;
      _ensureController();
    }
  }

  void _ensureController() {
    if (_controller != null || _count == 0) return;
    final width = MediaQuery.sizeOf(context).width;
    final fraction = widget.viewportFraction ?? _defaultViewportFraction(width);
    final mid = _count * widget.loopMultiplier ~/ 2;
    _controller = PageController(viewportFraction: fraction, initialPage: mid);
  }

  /// Smaller center slice on wide screens so neighbour cards peek on both sides.
  static double _defaultViewportFraction(double width) {
    if (width < 600) return 0.84;
    if (width < 900) return 0.68;
    if (width < 1200) return 0.58;
    return 0.50;
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  void _onPageChanged(int page) {
    if (_count == 0) return;
    final real = page % _count;
    if (real != _lastHapticIndex) {
      _lastHapticIndex = real;
      HapticFeedback.selectionClick();
    }

    final mid = _count * widget.loopMultiplier ~/ 2;
    const buffer = 16;
    if (page < _count + buffer || page > _count * widget.loopMultiplier - _count - buffer) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _controller == null || !_controller!.hasClients) return;
        _controller!.jumpToPage(mid + real);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_count == 0) return const SizedBox.shrink();
    _ensureController();
    final controller = _controller!;

    return SizedBox(
      height: widget.height,
      child: PageView.builder(
        controller: controller,
        clipBehavior: Clip.none,
        physics: const BouncingScrollPhysics(),
        onPageChanged: _onPageChanged,
        itemBuilder: (context, page) {
          final index = page % _count;
          return AnimatedBuilder(
            animation: controller,
            builder: (context, child) {
              double delta = 0;
              if (controller.position.haveDimensions) {
                delta = (controller.page! - page).abs();
              }
              final focus = (1 - delta * 0.14).clamp(0.86, 1.0);
              final opacity = (0.78 + (1 - delta) * 0.22).clamp(0.78, 1.0);
              return Center(
                child: Transform.scale(
                  scale: Curves.easeOut.transform(focus),
                  child: Opacity(
                    opacity: opacity,
                    child: child,
                  ),
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: widget.itemBuilder(context, index),
            ),
          );
        },
      ),
    );
  }
}

/// Grid / Wheel segmented control for section headers.
class SectionLayoutToggle extends StatelessWidget {
  const SectionLayoutToggle({
    super.key,
    required this.mode,
    required this.onChanged,
  });

  final PortfolioDisplayMode mode;
  final ValueChanged<PortfolioDisplayMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: PortfolioDisplayMode.values.map((m) {
          final selected = mode == m;
          return Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                if (!selected) {
                  HapticFeedback.lightImpact();
                  onChanged(m);
                }
              },
              borderRadius: BorderRadius.circular(9),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOut,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(9),
                  gradient: selected
                      ? const LinearGradient(colors: [Color(0xFF38BDF8), Color(0xFFA855F7)])
                      : null,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      m.icon,
                      size: 16,
                      color: selected ? Colors.white : Colors.white54,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      m.label,
                      style: TextStyle(
                        color: selected ? Colors.white : Colors.white54,
                        fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
