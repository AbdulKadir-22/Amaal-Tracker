import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../providers/home_state_provider.dart';

/// A single ibadah tile showing icon, title, progress/status, and chevron.
class IbadahTile extends StatelessWidget {
  final IbadahItem item;

  const IbadahTile({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final bool hasNumericProgress = item.total > 0;
    final bool hasDisplayValue = item.displayValue != null;
    // Show progress bar only for pure numeric items (no statusText, no displayValue)
    final bool showProgressBar =
        hasNumericProgress && item.statusText == null && !hasDisplayValue;

    return GestureDetector(
      onTap: () {
        if (item.routePath != null) {
          context.push(item.routePath!);
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // ── Icon container ──
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: item.iconColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                item.icon,
                color: item.iconColor,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),

            // ── Title + progress ──
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Title row with chevron
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.title,
                          style: const TextStyle(
                            color: Color(0xFF1A1A1A),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        color: Colors.grey.shade400,
                        size: 18,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),

                  // ── Value display ──
                  if (hasDisplayValue)
                    // Display text value like "Yes" for Fasting
                    Text(
                      item.displayValue!,
                      style: const TextStyle(
                        color: Color(0xFF1A1A1A),
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    )
                  else if (hasNumericProgress)
                    // Numeric progress like "12 / 20 Pages" or "2 / 4"
                    _NumericProgressRow(item: item),

                  // ── Status subtitle (e.g. "Completed", "Alhamdulillah") ──
                  if (item.statusText != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      item.statusText!,
                      style: TextStyle(
                        color: Colors.grey.shade500,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],

                  // ── Optional progress bar ──
                  if (showProgressBar) ...[
                    const SizedBox(height: 6),
                    _LinearProgressBar(progress: item.progress),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shows numeric progress like "12 / 20 Pages" or "450 / 1000".
class _NumericProgressRow extends StatelessWidget {
  final IbadahItem item;
  const _NumericProgressRow({required this.item});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(
          '${item.current}',
          style: const TextStyle(
            color: Color(0xFF1A1A1A),
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(
          ' / ${item.total}',
          style: TextStyle(
            color: Colors.grey.shade500,
            fontSize: 12,
            fontWeight: FontWeight.w400,
          ),
        ),
        if (item.unit.isNotEmpty) ...[
          Text(
            ' ${item.unit}',
            style: TextStyle(
              color: Colors.grey.shade500,
              fontSize: 11,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ],
    );
  }
}

/// Thin linear progress bar.
class _LinearProgressBar extends StatelessWidget {
  final double progress;
  const _LinearProgressBar({required this.progress});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: SizedBox(
        height: 4,
        child: LinearProgressIndicator(
          value: progress,
          backgroundColor: const Color(0xFFE8F5E9),
          valueColor:
              const AlwaysStoppedAnimation<Color>(AppColors.primaryLight),
        ),
      ),
    );
  }
}
