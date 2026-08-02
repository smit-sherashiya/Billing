import 'package:flutter/material.dart';

import '../../app/app_branding.dart';

class BrandMark extends StatelessWidget {
  const BrandMark({
    super.key,
    this.compact = false,
    this.onDarkBackground = false,
  });

  final bool compact;
  final bool onDarkBackground;

  @override
  Widget build(BuildContext context) {
    final assetPath = AppBranding.developerLogoAssetPath;
    if (assetPath.isNotEmpty) {
      return Image.asset(
        assetPath,
        width: compact ? 132 : 176,
        height: compact ? 32 : 44,
        fit: BoxFit.contain,
        alignment: Alignment.centerLeft,
        semanticLabel: '${AppBranding.applicationName} logo',
      );
    }
    return Text(
      AppBranding.applicationName,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
        color: onDarkBackground ? Colors.white : null,
        fontSize: compact ? 15 : 19,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.2,
      ),
    );
  }
}
