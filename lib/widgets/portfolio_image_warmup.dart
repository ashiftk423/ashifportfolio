import 'dart:async';

import 'package:flutter/material.dart';

import '../models/portfolio_models.dart';
import '../services/firebase_service.dart';
import 'portfolio_network_image.dart';

/// Starts fetching portfolio images as soon as Firestore data arrives.
class PortfolioImageWarmup extends StatefulWidget {
  final Widget child;

  const PortfolioImageWarmup({super.key, required this.child});

  @override
  State<PortfolioImageWarmup> createState() => _PortfolioImageWarmupState();
}

class _PortfolioImageWarmupState extends State<PortfolioImageWarmup> {
  final _warmed = <String>{};
  final List<StreamSubscription<Object?>> _subs = [];

  @override
  void initState() {
    super.initState();
    final fs = FirebaseService();
    _subs.add(fs.getProfileInfo().listen(_onProfile));
    _subs.add(fs.getProjects().listen(_onProjects));
    _subs.add(fs.getCertificates().listen(_onCertificates));
    _subs.add(fs.getSkills().listen(_onSkills));
    _subs.add(fs.getSocialLinks().listen(_onSocial));
  }

  void _warm(Iterable<String> urls) {
    final fresh = <String>[];
    for (final raw in urls) {
      final url = raw.trim();
      if (url.isEmpty || _warmed.contains(url)) continue;
      _warmed.add(url);
      fresh.add(url);
    }
    if (fresh.isEmpty) return;
    PortfolioImageCache.warmUrls(fresh);
    if (mounted) {
      unawaited(PortfolioImageCache.precacheUrls(context, fresh));
    }
  }

  void _onProfile(ProfileInfo profile) {
    _warm([profile.photoUrl]);
  }

  void _onProjects(List<Project> projects) {
    final urls = <String>[];
    for (final p in projects) {
      if (p.images.isEmpty) continue;
      urls.add(p.images.first);
      if (p.images.length > 1) urls.add(p.images[1]);
    }
    _warm(urls);
  }

  void _onCertificates(List<Certificate> certs) {
    _warm(certs.map((c) => c.imageUrl));
  }

  void _onSkills(List<Skill> skills) {
    _warm(skills.map((s) => s.imageUrl));
  }

  void _onSocial(List<SocialLink> links) {
    _warm(links.map((l) => l.logoUrl));
  }

  @override
  void dispose() {
    for (final s in _subs) {
      unawaited(s.cancel());
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
