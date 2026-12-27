import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';

/// Accent gradient CTA (lime → mint).
class ActionButtonColors {
  static const List<Color> gradient = [AppColors.yellow, AppColors.orange];
}

class ActionButton extends StatelessWidget {
  const ActionButton({
    super.key,
    required this.text,
    this.textSize = 18,
    this.borderRadius = 18,
    this.child,
  });

  final String text;
  final double textSize;
  final double borderRadius;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: ActionButtonColors.gradient,
        ),
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: Center(
        child: child ??
            Text(
              text,
              style: TextStyle(
                fontSize: textSize,
                fontWeight: FontWeight.w600,
                color: AppColors.black,
              ),
            ),
      ),
    );
  }
}

class BigActionButton extends StatelessWidget {
  const BigActionButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.enabled = true,
    this.textSize = 20,
  });

  final String text;
  final VoidCallback? onPressed;
  final bool enabled;
  final double textSize;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 62,
      child: Material(
        elevation: enabled ? 8 : 0,
        shadowColor: AppColors.black,
        color: const Color(0x00000000),
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: enabled ? onPressed : null,
          borderRadius: BorderRadius.circular(18),
          child: Opacity(
            opacity: enabled ? 1 : 0.45,
            child: ActionButton(text: text, textSize: textSize),
          ),
        ),
      ),
    );
  }
}

/// Solid yellow primary — kept for simpler forms; prefer [BigActionButton] for CTAs.
class YellowButton extends StatelessWidget {
  const YellowButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.enabled = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return BigActionButton(
      text: label,
      onPressed: onPressed,
      enabled: enabled,
      textSize: 16,
    );
  }
}
