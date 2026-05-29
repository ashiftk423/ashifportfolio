import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/portfolio_display_mode.dart';

/// Infinite horizontal wheel — snaps each item to center, side fades, haptics on settle.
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
  static const _bg = Color(0xFF0F172A);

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
    final fraction = widget.viewportFraction ?? (width < 600 ? 0.82 : 0.68);
    final mid = _count * widget.loopMultiplier ~/ 2;
    _controller = PageController(viewportFraction: fraction, initialPage: mid);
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
      child: Stack(
        alignment: Alignment.center,
        children: [
          PageView.builder(
            controller: controller,
            physics: const BouncingScrollPhysics(),
            onPageChanged: _onPageChanged,
            itemBuilder: (context, page) {
              final index = page % _count;
              return AnimatedBuilder(
                animation: controller,
                builder: (context, child) {
                  double focus = 1;
                  if (controller.position.haveDimensions) {
                    final delta = (controller.page! - page).abs();
                    focus = (1 - delta * 0.22).clamp(0.78, 1.0);
                  }
                  return Center(
                    child: Transform.scale(
                      scale: Curves.easeOut.transform(focus),
                      child: Opacity(
                        opacity: (0.45 + focus * 0.55).clamp(0.45, 1.0),
                        child: child,
                      ),
                    ),
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: widget.itemBuilder(context, index),
                ),
              );
            },
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: Row(
                children: [
                  _edgeFade(Alignment.centerLeft),
                  const Expanded(child: SizedBox()),
                  _edgeFade(Alignment.centerRight),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _edgeFade(Alignment align) {
    final begin = align == Alignment.centerLeft ? Alignment.centerLeft : Alignment.centerRight;
    final end = align == Alignment.centerLeft ? Alignment.centerRight : Alignment.centerLeft;
    return Expanded(
      flex: 2,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: begin,
            end: end,
            colors: [
              _bg,
              _bg.withValues(alpha: 0.85),
              _bg.withValues(alpha: 0),
            ],
            stops: const [0, 0.45, 1],
          ),
        ),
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
