import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import '../../../../utils/constraints/u_colors.dart';

class USearchInputField extends StatelessWidget {
  const USearchInputField({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.hintText,
    this.margin = const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
    this.autofocus = false,
  });

  final TextEditingController controller;
  final Function(String) onChanged;
  final String hintText;
  final EdgeInsetsGeometry margin;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final isLight = Theme.of(context).brightness == Brightness.light;
    final borderColor = isLight ? Colors.grey.shade400 : UColors.borderDark;

    return Container(
      margin: margin,
      child: TextFormField(
        controller: controller,
        onChanged: onChanged,
        autofocus: autofocus,
        style: TextStyle(
          color: isLight ? Colors.black : UColors.textPrimaryDark,
          fontSize: 14,
        ),
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: TextStyle(
            color: isLight ? Colors.grey.shade500 : UColors.textMutedDark,
            fontSize: 13,
          ),
          prefixIcon: Icon(
            Iconsax.search_normal_1,
            size: 18,
            color: isLight ? Colors.grey.shade600 : UColors.textSecondaryDark,
          ),
          suffixIcon: controller.text.isNotEmpty
              ? GestureDetector(
                  onTap: () {
                    controller.clear();
                    onChanged('');
                  },
                  child: const Icon(Icons.cancel_rounded, size: 18, color: Colors.grey),
                )
              : null,
          filled: true,
          fillColor: isLight ? Colors.grey.shade100 : UColors.surfaceDark,
          contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: borderColor, width: 1),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: borderColor, width: 1),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: UColors.profitGreen, width: 1.2),
          ),
        ),
      ),
    );
  }
}
