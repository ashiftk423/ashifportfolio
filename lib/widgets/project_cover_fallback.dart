import 'package:flutter/material.dart';

/// Bundled cover art for projects that do not yet have screenshots.
String? projectCoverAssetFor(String heading) {
  final key = heading.trim().toLowerCase();
  if (key.contains('ecorecover')) return 'assets/images/projects/ecorecoverer.png';
  if (key.contains('qrbite')) return 'assets/images/projects/qrbite_pos.png';
  if (key.contains('amy')) return 'assets/images/projects/project_amy.png';
  if (key.contains('licenc') || key.contains('licens')) {
    return 'assets/images/projects/licencing_software.png';
  }
  return null;
}

class ProjectCoverFallback extends StatelessWidget {
  final String heading;
  final double? height;

  const ProjectCoverFallback({
    super.key,
    required this.heading,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    final asset = projectCoverAssetFor(heading);
    if (asset == null) {
      return const SizedBox.shrink();
    }
    return SizedBox(
      height: height,
      width: double.infinity,
      child: Image.asset(
        asset,
        fit: BoxFit.cover,
        alignment: Alignment.center,
        filterQuality: FilterQuality.medium,
      ),
    );
  }
}
