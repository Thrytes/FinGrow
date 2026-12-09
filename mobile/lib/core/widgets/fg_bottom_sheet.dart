import 'package:flutter/material.dart';

import '../theme/palette.dart';
import '../theme/typography.dart';

Future<T?> showFinGrowBottomSheet<T>({
  required BuildContext context,
  required Widget child,
  String? title,
  bool isScrollControlled = true,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: isScrollControlled,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (context) {
      final fg = FinGrowPalette.of(context);
      return Container(
        decoration: BoxDecoration(
          color: fg.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          border: Border(
            top: BorderSide(color: fg.borderSubtle, width: 1),
          ),
          boxShadow: [
            BoxShadow(
              color: fg.shadowColor.withValues(alpha: fg.isDark ? 0.6 : 0.12),
              blurRadius: 24,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: fg.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              if (title != null) ...[
                const SizedBox(height: 14),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        title,
                        style: FinGrowTypography.headingMedium,
                      ),
                      IconButton(
                        icon: Icon(
                          Icons.close_rounded,
                          size: 20,
                          color: fg.textSecondary,
                        ),
                        onPressed: () => Navigator.of(context).pop(),
                        splashRadius: 18,
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),
                ),
                Divider(color: fg.divider),
              ],
              Flexible(child: child),
            ],
          ),
        ),
      );
    },
  );
}
