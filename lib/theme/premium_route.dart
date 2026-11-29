import 'package:flutter/material.dart';

import 'app_theme.dart';

/// A page that always uses the premium obsidian-and-gold theme, so sheets and
/// dialogs it opens are themed too.
Route<T> premiumRoute<T>(Widget page) => MaterialPageRoute<T>(
  builder: (_) => Theme(data: AppTheme.premium(), child: page),
);

/// The premium backdrop: obsidian with a faint glow from the top, gold for
/// Extreme levels and violet for Mythic ones.
class PremiumBackdrop extends StatelessWidget {
  final Widget child;
  final bool mythic;
  const PremiumBackdrop({super.key, required this.child, this.mythic = false});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: const Alignment(0, -1.1),
          radius: 1.3,
          colors: [
            mythic ? const Color(0xFF221836) : const Color(0xFF2A2214),
            AppTheme.obsidian,
          ],
        ),
      ),
      child: child,
    );
  }
}
