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
  if (key.contains('labonitta') || key.contains('labhonitta')) {
    return 'assets/images/projects/labonitta.png';
  }
  if (key.contains('mizhi')) return 'assets/images/projects/mizhionline.png';
  if (key.contains('kattar')) return 'assets/images/projects/kattar.png';
  if (key.contains('buddy')) return 'assets/images/projects/buddy_bag.png';
  if (key.contains('business os')) return 'assets/images/projects/vstack_business_os.png';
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
