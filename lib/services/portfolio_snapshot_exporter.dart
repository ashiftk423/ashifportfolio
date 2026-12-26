import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/portfolio_models.dart';
import '../models/portfolio_snapshot.dart';

/// Pulls live Firestore data (requires authenticated admin or open read rules).
class PortfolioSnapshotExporter {
  final FirebaseFirestore _firestore;

  PortfolioSnapshotExporter({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  Future<PortfolioSnapshot> fetch() async {
    final profileSnap = await _firestore.collection('info').doc('main').get();
    final profile = profileSnap.exists && profileSnap.data() != null
        ? ProfileInfo.fromMap(profileSnap.data()!)
        : ProfileInfo();

    Future<List<T>> loadCollection<T>(
      String name,
      T Function(String id, Map<String, dynamic> map) fromMap,
    ) async {
      final snap = await _firestore.collection(name).get();
      return snap.docs.map((d) => fromMap(d.id, d.data())).toList();
    }

    final projects = await loadCollection('projects', Project.fromMap);
    final skills = await loadCollection('skills', Skill.fromMap);
    final socialLinks = await loadCollection('social_links', SocialLink.fromMap);
    final certificates = await loadCollection('certificates', Certificate.fromMap);
    final experiences = await loadCollection('experience', Experience.fromMap);
    final education = await loadCollection('education', Education.fromMap);
    projects.sort((a, b) => a.order.compareTo(b.order));
    skills.sort((a, b) => a.order.compareTo(b.order));
    experiences.sort((a, b) => a.order.compareTo(b.order));
    education.sort((a, b) => a.order.compareTo(b.order));

    return PortfolioSnapshot(
      exportedAt: DateTime.now().toUtc(),
      profile: profile,
      projects: projects,
      skills: skills,
      socialLinks: socialLinks,
      certificates: certificates,
      experiences: experiences,
      education: education,
    );
  }
}
