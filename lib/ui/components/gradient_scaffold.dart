import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';

export 'onyx_buttons.dart' show YellowButton, BigActionButton, ActionButton;

class GradientScaffold extends StatelessWidget {
  const GradientScaffold({
    super.key,
    required this.body,
    this.appBar,
    this.floatingActionButton,
    this.bottomNavigationBar,
    this.extendBodyBehindAppBar = false,
  });

  final Widget body;
  final PreferredSizeWidget? appBar;
  final Widget? floatingActionButton;
  final Widget? bottomNavigationBar;
  final bool extendBodyBehindAppBar;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: AppColors.screenGradient),
      child: Scaffold(
        backgroundColor: const Color(0x00000000),
        extendBodyBehindAppBar: extendBodyBehindAppBar || appBar != null,
        appBar: appBar,
        floatingActionButton: floatingActionButton,
        bottomNavigationBar: bottomNavigationBar == null
            ? null
            : SafeArea(top: false, child: bottomNavigationBar!),
        body: SafeArea(child: body),
      ),
    );
  }
}

enum SurfaceTone { neutral, mint, lime, blue, violet, coral }

class SurfaceCard extends StatelessWidget {
  const SurfaceCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = 16,
    this.tone = SurfaceTone.neutral,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets padding;
  final double borderRadius;
  final SurfaceTone tone;

  @override
  Widget build(BuildContext context) {
    final (gradient, border) = switch (tone) {
      SurfaceTone.mint => (AppColors.mintCardGradient, AppColors.outlineMint),
      SurfaceTone.lime => (AppColors.limeCardGradient, AppColors.outlineLime),
      SurfaceTone.blue => (AppColors.blueCardGradient, AppColors.outline),
      SurfaceTone.violet => (
          const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF14504A), AppColors.tintViolet],
          ),
          AppColors.violet.withValues(alpha: 0.45),
        ),
      SurfaceTone.coral => (
          const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF164A52), AppColors.tintCoral],
          ),
          AppColors.coral.withValues(alpha: 0.45),
        ),
      SurfaceTone.neutral => (AppColors.cardGradient, AppColors.outline),
    };

    final content = Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: border),
      ),
      child: child,
    );
    if (onTap == null) return content;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(borderRadius),
      child: content,
    );
  }
}
