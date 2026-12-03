import 'package:flutter/material.dart';
import '../../../../../utils/constraints/u_colors.dart';
import '../../../../../utils/constraints/u_sizes.dart';

class UDashboardBalancedContainer extends StatelessWidget {
  const UDashboardBalancedContainer({
    super.key,
    required this.cashInTitle,
    required this.cashInAmount,
    required this.cashOutTitle,
    required this.cashOutAmount,
    required this.subtitle,
  });

  final String cashInTitle;
  final String cashInAmount;
  final String cashOutTitle;
  final String cashOutAmount;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;
    final dividerColor = isLight ? Colors.grey.shade300 : UColors.borderDark;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(USizes.cardRadius),
        border: Border.all(
          color: dividerColor,
          width: 1,
        ),
        boxShadow: isLight
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  spreadRadius: 0,
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            // Left Side: Cash In
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: UColors.profitGreen,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          cashInTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: USizes.fontSizeSm,
                            fontWeight: FontWeight.w600,
                            color: isLight
                                ? UColors.textSecondaryLight
                                : UColors.textSecondaryDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      cashInAmount,
                      style: const TextStyle(
                        fontSize: USizes.fontSizeTitle,
                        fontWeight: FontWeight.bold,
                        color: UColors.profitGreen,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: USizes.fontSizeSm - 1,
                      fontWeight: FontWeight.w400,
                      color: isLight ? Colors.grey.shade600 : Colors.grey.shade400,
                    ),
                  ),
                ],
              ),
            ),

            // Middle Border Line (Vertical Divider)
            Container(
              width: 1,
              margin: const EdgeInsets.symmetric(horizontal: 14),
              color: dividerColor,
            ),

            // Right Side: Total Expense (Cash Out)
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: UColors.lossRed,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          cashOutTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: USizes.fontSizeSm,
                            fontWeight: FontWeight.w600,
                            color: isLight
                                ? UColors.textSecondaryLight
                                : UColors.textSecondaryDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      cashOutAmount,
                      style: const TextStyle(
                        fontSize: USizes.fontSizeTitle,
                        fontWeight: FontWeight.bold,
                        color: UColors.lossRed,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: USizes.fontSizeSm - 1,
                      fontWeight: FontWeight.w400,
                      color: isLight ? Colors.grey.shade600 : Colors.grey.shade400,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
