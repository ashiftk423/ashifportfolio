import 'dart:async';

import 'package:flutter/material.dart';

import '../services/portfolio_data_service.dart';
import 'portfolio_network_image.dart';

/// Preloads image URLs from the bundled portfolio snapshot (no Firestore).
class PortfolioImageWarmup extends StatefulWidget {
  final Widget child;

  const PortfolioImageWarmup({super.key, required this.child});

  @override
  State<PortfolioImageWarmup> createState() => _PortfolioImageWarmupState();
}

class _PortfolioImageWarmupState extends State<PortfolioImageWarmup> {
  @override
  void initState() {
    super.initState();
    unawaited(_warm());
  }

  Future<void> _warm() async {
    await PortfolioDataService.instance.ensureReady();
    final snap = PortfolioDataService.instance.snapshot;
    final urls = <String>[
      snap.profile.photoUrl,
      for (final p in snap.projects) ...p.images.take(2),
      for (final c in snap.certificates) c.imageUrl,
      for (final s in snap.skills) s.imageUrl,
      for (final l in snap.socialLinks) l.logoUrl,
    ];
    PortfolioImageCache.warmUrls(urls);
    if (mounted) {
      await PortfolioImageCache.precacheUrls(context, urls);
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
