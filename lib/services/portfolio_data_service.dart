import 'dart:async';
import 'dart:developer' as developer;

import '../models/portfolio_models.dart';
import '../models/portfolio_snapshot.dart';
import 'firebase_service.dart';

/// Public portfolio reads live Firestore, with the bundled snapshot as fallback.
class PortfolioDataService {
  PortfolioDataService._();
  static final PortfolioDataService instance = PortfolioDataService._();

  final FirebaseService _firebase = FirebaseService();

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
          ? 'No local snapshot loaded; live Firestore is the primary source.'
          : 'Loaded fallback snapshot (${_snapshot.exportedAt?.toIso8601String() ?? "no date"})',
      name: 'PortfolioDataService',
    );
  }

  Future<void> ensureReady() => _ready ? Future.value() : _readyCompleter.future;

  PortfolioSnapshot get snapshot => _snapshot;

  void replaceSnapshot(PortfolioSnapshot snapshot) {
    _snapshot = snapshot;
  }

  Stream<T> _liveOrSnapshot<T>(Stream<T> live, T Function() fallback, String label) async* {
    await ensureReady();
    yield fallback();
    try {
      yield* live;
    } catch (error, stackTrace) {
      developer.log(
        'Live $label read failed; using snapshot fallback.',
        name: 'PortfolioDataService',
        error: error,
        stackTrace: stackTrace,
      );
      yield fallback();
    }
  }

  Stream<ProfileInfo> getProfileInfo() =>
      _liveOrSnapshot(_firebase.getProfileInfo(), () => _snapshot.profile, 'ProfileInfo');

  Stream<List<Project>> getProjects() => _liveOrSnapshot(
        _firebase.getProjects(),
        () => List<Project>.from(_snapshot.projects),
        'Projects',
      );

  Stream<List<Skill>> getSkills() => _liveOrSnapshot(
        _firebase.getSkills(),
        () => List<Skill>.from(_snapshot.skills),
        'Skills',
      );

  Stream<List<SocialLink>> getSocialLinks() => _liveOrSnapshot(
        _firebase.getSocialLinks(),
        () => List<SocialLink>.from(_snapshot.socialLinks),
        'SocialLinks',
      );

  Stream<List<Certificate>> getCertificates() => _liveOrSnapshot(
        _firebase.getCertificates(),
        () => List<Certificate>.from(_snapshot.certificates),
        'Certificates',
      );

  Stream<List<Experience>> getExperiences() => _liveOrSnapshot(
        _firebase.getExperiences(),
        () => List<Experience>.from(_snapshot.experiences),
        'Experiences',
      );

  Stream<List<Education>> getEducation() => _liveOrSnapshot(
        _firebase.getEducation(),
        () => List<Education>.from(_snapshot.education),
        'Education',
      );
}
