import 'dart:async';
import 'dart:developer' as developer;

import '../models/portfolio_models.dart';
import '../models/portfolio_snapshot.dart';

/// Public portfolio reads from bundled JSON — works when Firestore rules block visitors.
class PortfolioDataService {
  PortfolioDataService._();
  static final PortfolioDataService instance = PortfolioDataService._();

  PortfolioSnapshot _snapshot = PortfolioSnapshot.empty();
  bool _ready = false;
  final _readyCompleter = Completer<void>();

  Future<void> init() async {
    if (_ready) return;
    _snapshot = await PortfolioSnapshot.loadFromAssets();
    _ready = true;
    if (!_readyCompleter.isCompleted) _readyCompleter.complete();
    developer.log(
      _snapshot.isEmpty
          ? 'No local snapshot — export from Admin while logged in, save to assets/data/portfolio_snapshot.json'
          : 'Loaded portfolio snapshot (${_snapshot.exportedAt?.toIso8601String() ?? "no date"})',
      name: 'PortfolioDataService',
    );
  }

  Future<void> ensureReady() => _ready ? Future.value() : _readyCompleter.future;

  PortfolioSnapshot get snapshot => _snapshot;

  void replaceSnapshot(PortfolioSnapshot snapshot) {
    _snapshot = snapshot;
  }

  Stream<ProfileInfo> getProfileInfo() =>
      Stream.fromFuture(ensureReady().then((_) => _snapshot.profile));

  Stream<List<Project>> getProjects() =>
      Stream.fromFuture(ensureReady().then((_) => List<Project>.from(_snapshot.projects)));

  Stream<List<Skill>> getSkills() =>
      Stream.fromFuture(ensureReady().then((_) => List<Skill>.from(_snapshot.skills)));

  Stream<List<SocialLink>> getSocialLinks() =>
      Stream.fromFuture(ensureReady().then((_) => List<SocialLink>.from(_snapshot.socialLinks)));

  Stream<List<Certificate>> getCertificates() =>
      Stream.fromFuture(ensureReady().then((_) => List<Certificate>.from(_snapshot.certificates)));

  Stream<List<Experience>> getExperiences() =>
      Stream.fromFuture(ensureReady().then((_) => List<Experience>.from(_snapshot.experiences)));
}
