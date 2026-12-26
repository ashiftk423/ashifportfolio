import 'dart:convert';

import 'package:flutter/services.dart';

import 'portfolio_models.dart';

/// Bundled copy of Firestore portfolio data for the public site (no network reads).
class PortfolioSnapshot {
  final DateTime? exportedAt;
  final ProfileInfo profile;
  final List<Project> projects;
  final List<Skill> skills;
  final List<SocialLink> socialLinks;
  final List<Certificate> certificates;
  final List<Experience> experiences;
  final List<Education> education;

  const PortfolioSnapshot({
    this.exportedAt,
    required this.profile,
    required this.projects,
    required this.skills,
    required this.socialLinks,
    required this.certificates,
    required this.experiences,
    this.education = const [],
  });

  factory PortfolioSnapshot.empty() => PortfolioSnapshot(
        profile: ProfileInfo(),
        projects: const [],
        skills: const [],
        socialLinks: const [],
        certificates: const [],
        experiences: const [],
        education: const [],
      );

  factory PortfolioSnapshot.fromJson(Map<String, dynamic> json) {
    DateTime? exportedAt;
    final raw = json['exportedAt'];
    if (raw is String && raw.isNotEmpty) {
      exportedAt = DateTime.tryParse(raw);
    }

    final profileMap = json['profile'];
    final profile = profileMap is Map<String, dynamic>
        ? ProfileInfo.fromMap(profileMap)
        : ProfileInfo();

    return PortfolioSnapshot(
      exportedAt: exportedAt,
      profile: profile,
      projects: _listFromJson(json['projects'], Project.fromMap),
      skills: _listFromJson(json['skills'], Skill.fromMap),
      socialLinks: _listFromJson(json['social_links'], SocialLink.fromMap),
      certificates: _listFromJson(json['certificates'], Certificate.fromMap),
      experiences: _listFromJson(json['experience'], Experience.fromMap),
      education: _listFromJson(json['education'], Education.fromMap),
    );
  }

  static List<T> _listFromJson<T>(
    Object? raw,
    T Function(String id, Map<String, dynamic> map) fromMap,
  ) {
    if (raw is! List) return [];
    final out = <T>[];
    for (final item in raw) {
      if (item is! Map<String, dynamic>) continue;
      final id = (item['id'] as String?) ?? '';
      final data = Map<String, dynamic>.from(item)..remove('id');
      out.add(fromMap(id, data));
    }
    return out;
  }

  Map<String, dynamic> toJson() => {
        'version': 1,
        'exportedAt': (exportedAt ?? DateTime.now()).toUtc().toIso8601String(),
        'profile': profile.toMap(),
        'projects': [
          for (final p in projects) {'id': p.id, ...p.toMap()},
        ],
        'skills': [
          for (final s in skills) {'id': s.id, ...s.toMap()},
        ],
        'social_links': [
          for (final l in socialLinks) {'id': l.id, ...l.toMap()},
        ],
        'certificates': [
          for (final c in certificates) {'id': c.id, ...c.toMap()},
        ],
        'experience': [
          for (final e in experiences) {'id': e.id, ...e.toMap()},
        ],
        'education': [
          for (final e in education) {'id': e.id, ...e.toMap()},
        ],
      };

  String toJsonString({bool pretty = true}) {
    if (pretty) {
      return const JsonEncoder.withIndent('  ').convert(toJson());
    }
    return jsonEncode(toJson());
  }

  static const assetPath = 'assets/data/portfolio_snapshot.json';

  static Future<PortfolioSnapshot> loadFromAssets() async {
    try {
      final raw = await rootBundle.loadString(assetPath);
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return PortfolioSnapshot.fromJson(decoded);
      }
    } catch (_) {}
    return PortfolioSnapshot.empty();
  }

  bool get isEmpty =>
      profile.name.isEmpty &&
      projects.isEmpty &&
      skills.isEmpty &&
      socialLinks.isEmpty &&
      certificates.isEmpty &&
      experiences.isEmpty;
}
