import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import 'bottom_nav.dart';

class MainScaffold extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onNavTap;
  final Widget child;

  const MainScaffold({
    super.key,
    required this.currentIndex,
    required this.onNavTap,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: child,
      bottomNavigationBar: AnimatedBottomNav(
        currentIndex: currentIndex,
        onTap: onNavTap,
      ),
    );
  }
}
