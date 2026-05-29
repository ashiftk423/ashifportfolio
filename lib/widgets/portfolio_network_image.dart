import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'maintenance_public_layer.dart';

/// Shared [NetworkImage] providers — one fetch per URL, works everywhere (no plugins).
abstract final class PortfolioImageCache {
  static final Map<String, ImageProvider> _providers = {};
  static final Set<String> _warming = {};

  static ImageProvider provider(String url) {
    final trimmed = url.trim();
    return _providers.putIfAbsent(trimmed, () => NetworkImage(trimmed));
  }

  static void warmUrls(Iterable<String> urls) {
    for (final raw in urls) {
      final url = raw.trim();
      if (url.isEmpty || _warming.contains(url)) continue;
      _warming.add(url);
      unawaited(_resolve(provider(url)));
    }
  }

  static Future<void> precacheUrls(BuildContext context, Iterable<String> urls) async {
    for (final raw in urls) {
      final url = raw.trim();
      if (url.isEmpty) continue;
      try {
        await precacheImage(provider(url), context);
      } catch (_) {}
    }
  }

  static Future<void> _resolve(ImageProvider image) async {
    final stream = image.resolve(const ImageConfiguration());
    final done = Completer<void>();
    late ImageStreamListener listener;
    listener = ImageStreamListener(
      (ImageInfo _, bool __) {
        if (!done.isCompleted) done.complete();
        stream.removeListener(listener);
      },
      onError: (Object _, StackTrace? __) {
        if (!done.isCompleted) done.complete();
        stream.removeListener(listener);
      },
    );
    stream.addListener(listener);
    await done.future.timeout(const Duration(seconds: 45), onTimeout: () {});
  }
}

class PortfolioImagePlaceholder extends StatelessWidget {
  final double size;

  const PortfolioImagePlaceholder({super.key, this.size = 28});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: size,
        height: size,
        child: const CircularProgressIndicator(
          strokeWidth: 2.5,
          color: Color(0xFF38BDF8),
        ),
      ),
    );
  }
}

/// Drop-in for [Image.network] — reuses cached [ImageProvider] per URL.
class PortfolioNetworkImage extends StatelessWidget {
  const PortfolioNetworkImage({
    super.key,
    required this.url,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.alignment = Alignment.center,
    this.filterQuality = FilterQuality.medium,
    this.placeholderSize = 28,
    this.error,
  });

  final String url;
  final BoxFit fit;
  final double? width;
  final double? height;
  final Alignment alignment;
  final FilterQuality filterQuality;
  final double placeholderSize;
  final Widget? error;

  @override
  Widget build(BuildContext context) {
    final trimmed = url.trim();
    if (trimmed.isEmpty) {
      return error ?? const Icon(Icons.broken_image_outlined, color: Colors.white38, size: 40);
    }

    return Image(
      image: PortfolioImageCache.provider(trimmed),
      fit: fit,
      width: width,
      height: height,
      alignment: alignment,
      gaplessPlayback: true,
      filterQuality: filterQuality,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return PortfolioImagePlaceholder(size: placeholderSize);
      },
      errorBuilder: (_, Object _, StackTrace? __) =>
          error ??
          const Icon(Icons.broken_image_outlined, color: Colors.white38, size: 40),
    );
  }
}

/// Blurred backdrop + sharp foreground from a single cached fetch.
class PortfolioImageStack extends StatelessWidget {
  const PortfolioImageStack({
    super.key,
    required this.url,
    required this.foregroundFit,
    this.blurSigma = 24,
    this.foregroundPadding = const EdgeInsets.all(10),
    this.error,
    this.placeholderSize = 28,
  });

  final String url;
  final BoxFit foregroundFit;
  final double blurSigma;
  final EdgeInsets foregroundPadding;
  final Widget? error;
  final double placeholderSize;

  @override
  Widget build(BuildContext context) {
    final trimmed = url.trim();
    if (trimmed.isEmpty) {
      return error ?? const MenAtWorkCardPlaceholder();
    }

    final image = PortfolioImageCache.provider(trimmed);
    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            image: DecorationImage(image: image, fit: BoxFit.cover, alignment: Alignment.center),
          ),
        ),
        ImageFiltered(
          imageFilter: ui.ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: DecoratedBox(
            decoration: BoxDecoration(
              image: DecorationImage(image: image, fit: BoxFit.cover, alignment: Alignment.center),
            ),
          ),
        ),
        DecoratedBox(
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
        Padding(
          padding: foregroundPadding,
          child: PortfolioNetworkImage(
            url: trimmed,
            fit: foregroundFit,
            width: double.infinity,
            height: double.infinity,
            placeholderSize: placeholderSize,
            error: error,
          ),
        ),
      ],
    );
  }
}
