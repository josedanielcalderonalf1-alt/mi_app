import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';

/// Wrapper reutilizable para BottomSheets con handle, título y padding consistentes.
class AppBottomSheet {
  static void show(
    BuildContext context, {
    required Widget child,
    String? title,
    String? subtitle,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.background,
              border: const Border(top: BorderSide(color: AppColors.border, width: 2)),
              borderRadius: BorderRadius.vertical(top: Radius.circular(AppColors.radiusXl)),
            ),
            padding: const EdgeInsets.all(AppColors.paddingPage),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Handle
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  if (title != null) ...[
                    const SizedBox(height: 24),
                    Text(
                      title,
                      style: Theme.of(ctx).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ],
                  if (subtitle != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      subtitle,
                      style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  child,
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
