import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../../utils/constraints/u_colors.dart';
import '../../../../utils/constraints/u_sizes.dart';

class UPeopleCard extends StatelessWidget {
  const UPeopleCard({
    super.key,
    required this.name,
    required this.subtitle,
    required this.initials,
    required this.dueAmount,
    required this.isClient,
    required this.onTap,
    this.phone = '',
    this.onCall,
    this.onWhatsApp,
    this.isPhoneContact = false,
  });

  final String name;
  final String subtitle;
  final String initials;
  final int dueAmount;
  final bool isClient;
  final VoidCallback onTap;
  final String phone;
  final VoidCallback? onCall;
  final VoidCallback? onWhatsApp;
  final bool isPhoneContact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;

    final Color accentColor = isClient ? UColors.accentGold : UColors.accentBlue;
    final Color avatarBg = accentColor.withValues(alpha: 0.12);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(USizes.cardRadius),
        border: Border.all(
          color: isLight ? Colors.grey.shade200 : UColors.borderDark,
          width: 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(USizes.cardRadius),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              // Avatar with Initials
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(color: avatarBg, shape: BoxShape.circle),
                alignment: Alignment.center,
                child: Text(
                  initials,
                  style: TextStyle(color: accentColor, fontSize: 14, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 12),

              // Name & Subtitle & Phone
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: USizes.fontSizeMd,
                              fontWeight: FontWeight.w600,
                              color: isLight ? UColors.textPrimaryLight : UColors.textPrimaryDark,
                            ),
                          ),
                        ),
                        if (isPhoneContact) ...[
                          const SizedBox(width: 5),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                            decoration: BoxDecoration(
                              color: Colors.blueGrey.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Iconsax.mobile, size: 10, color: Colors.blueGrey),
                                SizedBox(width: 2),
                                Text(
                                  'Phone',
                                  style: TextStyle(fontSize: 8, color: Colors.blueGrey, fontWeight: FontWeight.w500),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12, color: UColors.textSecondaryDark),
                    ),
                    if (phone.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(Iconsax.call, size: 10, color: Colors.grey),
                          const SizedBox(width: 3),
                          Text(
                            phone,
                            style: const TextStyle(fontSize: 11, color: Colors.grey),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(width: 8),

              // Due Info & Direct Actions (Call & WhatsApp)
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  // Financial Due Badge
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        dueAmount > 0 ? '৳$dueAmount' : 'clear_badge'.tr,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: dueAmount > 0 ? UColors.lossRed : UColors.profitGreen,
                        ),
                      ),
                      if (dueAmount > 0) ...[
                        const SizedBox(width: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                          decoration: BoxDecoration(
                            color: UColors.lossRed.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'due_badge'.tr,
                            style: const TextStyle(color: UColors.lossRed, fontSize: 8, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ],
                  ),

                  const SizedBox(height: 6),

                  // Native Action Buttons: WhatsApp & Call
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Direct WhatsApp Button
                      _buildCircleAction(
                        icon: const FaIcon(FontAwesomeIcons.whatsapp, size: 15, color: Color(0xFF25D366)),
                        bgColor: const Color(0x1F25D366),
                        tooltip: 'WhatsApp',
                        onTap: onWhatsApp,
                      ),
                      const SizedBox(width: 8),

                      // Direct Phone Call Button
                      _buildCircleAction(
                        icon: const Icon(Iconsax.call, size: 16, color: UColors.profitGreen),
                        bgColor: UColors.profitGreen.withValues(alpha: 0.12),
                        tooltip: 'কল দিন',
                        onTap: onCall,
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCircleAction({
    required Widget icon,
    required Color bgColor,
    required String tooltip,
    required VoidCallback? onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: Tooltip(
        message: tooltip,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: bgColor,
              shape: BoxShape.circle,
            ),
            child: Center(child: icon),
          ),
        ),
      ),
    );
  }
}
