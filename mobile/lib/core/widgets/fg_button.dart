import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/palette.dart';
import '../theme/portfolio_visual_theme.dart';
import '../theme/typography.dart';

enum FinGrowButtonVariant { primary, secondary, soft, outlined, danger }

class FinGrowButton extends ConsumerStatefulWidget {
  const FinGrowButton({
    super.key,
    required this.text,
    this.onPressed,
    this.variant = FinGrowButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.isFullWidth = true,
    this.isCompact = false,
    this.height = 48,
  });

  final String text;
  final VoidCallback? onPressed;
  final FinGrowButtonVariant variant;
  final Widget? icon;
  final bool isLoading;
  final bool isFullWidth;
  final bool isCompact;
  final double height;

  @override
  ConsumerState<FinGrowButton> createState() => _FinGrowButtonState();
}

class _FinGrowButtonState extends ConsumerState<FinGrowButton> {
  bool _isPressed = false;

  void _handlePress() {
    if (widget.onPressed == null || widget.isLoading) return;
    HapticFeedback.lightImpact();
    widget.onPressed!();
  }

  @override
  Widget build(BuildContext context) {
    final fg = FinGrowPalette.of(context);
    final themeState = ref.watch(portfolioThemeStateProvider);
    final healthColor = themeState.visualTheme.color;
    final isDisabled = widget.onPressed == null || widget.isLoading;

    Color bgColor;
    Color fgColor;
    BorderSide borderSide = BorderSide.none;

    switch (widget.variant) {
      case FinGrowButtonVariant.primary:
        bgColor = healthColor;
        fgColor = fg.textOnAccent;
        break;
      case FinGrowButtonVariant.secondary:
        bgColor = fg.primarySoft;
        fgColor = healthColor;
        break;
      case FinGrowButtonVariant.soft:
        bgColor = fg.primarySoft;
        fgColor = fg.primaryText;
        borderSide = BorderSide(
          color: fg.primary.withValues(alpha: 0.45),
          width: 1,
        );
        break;
      case FinGrowButtonVariant.outlined:
        bgColor = fg.surface;
        fgColor = healthColor;
        borderSide = BorderSide(color: fg.border, width: 1.2);
        break;
      case FinGrowButtonVariant.danger:
        bgColor = fg.dangerLight;
        fgColor = fg.danger;
        borderSide = BorderSide(color: fg.dangerBorder, width: 1);
        break;
    }

    final effectiveHeight = widget.isCompact ? 34.0 : widget.height;
    final effectiveFullWidth = widget.isCompact ? false : widget.isFullWidth;

    final buttonStyle = ElevatedButton.styleFrom(
      backgroundColor: bgColor,
      foregroundColor: fgColor,
      elevation: 0,
      shadowColor: Colors.transparent,
      minimumSize: Size(
        effectiveFullWidth ? double.infinity : 0,
        effectiveHeight,
      ),
      padding: EdgeInsets.symmetric(horizontal: widget.isCompact ? 12 : 18),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(widget.isCompact ? 8 : 10),
        side: borderSide,
      ),
    );

    final content = widget.isLoading
        ? SizedBox(
            height: 16,
            width: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2.0,
              valueColor: AlwaysStoppedAnimation<Color>(fgColor),
            ),
          )
        : Row(
            mainAxisSize: effectiveFullWidth
                ? MainAxisSize.max
                : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.icon != null) ...[
                widget.icon!,
                const SizedBox(width: 6),
              ],
              Text(
                widget.text,
                style: FinGrowTypography.labelLarge.copyWith(
                  color: fgColor,
                  fontWeight: FontWeight.w600,
                  fontSize: widget.isCompact ? 11.5 : 13.5,
                ),
              ),
            ],
          );

    final button = Listener(
      onPointerDown: (_) {
        if (!isDisabled) setState(() => _isPressed = true);
      },
      onPointerUp: (_) {
        if (!isDisabled) setState(() => _isPressed = false);
      },
      onPointerCancel: (_) {
        if (!isDisabled) setState(() => _isPressed = false);
      },
      child: AnimatedScale(
        scale: _isPressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOutCubic,
        child: ElevatedButton(
          style: buttonStyle,
          onPressed: isDisabled ? null : _handlePress,
          child: content,
        ),
      ),
    );

    if (isDisabled) {
      return Opacity(opacity: 0.55, child: button);
    }

    return button;
  }
}
