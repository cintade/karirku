import 'package:flutter/material.dart';
import 'package:karirku/app/theme/app_typography.dart';

/// Lingkaran avatar berisi inisial nama user (mis. "BS"), dipakai
/// di header ProfileScreen.
class ProfileAvatar extends StatelessWidget {
  final String initials;
  final double size;

  const ProfileAvatar({
    super.key,
    required this.initials,
    this.size = 84,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withOpacity(0.18),
        border: Border.all(color: Colors.white.withOpacity(0.6), width: 2),
      ),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: AppTypography.heading1.copyWith(fontSize: size * 0.33),
      ),
    );
  }
}
