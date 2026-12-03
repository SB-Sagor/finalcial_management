import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:finalcial_management/data/services/storage_service.dart';
import 'package:finalcial_management/navigation_menu.dart';
import 'package:finalcial_management/utils/constraints/u_colors.dart';

enum PinLockMode { enter, setup, disable }

class PinLockScreen extends StatefulWidget {
  final PinLockMode mode;
  final VoidCallback? onSuccess;
  final bool canCancel;

  const PinLockScreen({
    super.key,
    this.mode = PinLockMode.enter,
    this.onSuccess,
    this.canCancel = true,
  });

  @override
  State<PinLockScreen> createState() => _PinLockScreenState();
}

class _PinLockScreenState extends State<PinLockScreen> {
  String enteredPin = '';
  String setupFirstPin = '';
  bool isConfirming = false;
  String errorMessage = '';
  bool hasError = false;

  void _onDigitPressed(String digit) {
    if (enteredPin.length >= 4) return;
    setState(() {
      hasError = false;
      errorMessage = '';
      enteredPin += digit;
    });

    if (enteredPin.length == 4) {
      _processCompletedPin();
    }
  }

  void _onBackspacePressed() {
    if (enteredPin.isNotEmpty) {
      setState(() {
        hasError = false;
        errorMessage = '';
        enteredPin = enteredPin.substring(0, enteredPin.length - 1);
      });
    }
  }

  void _onClearPressed() {
    setState(() {
      hasError = false;
      errorMessage = '';
      enteredPin = '';
    });
  }

  Future<void> _processCompletedPin() async {
    final storage = StorageService.instance;

    switch (widget.mode) {
      case PinLockMode.enter:
        final savedPin = storage.getPin();
        if (enteredPin == savedPin) {
          if (widget.onSuccess != null) {
            widget.onSuccess!();
          } else {
            Get.offAll(() => const NavigationMenu());
          }
        } else {
          _triggerError('pin_lock_wrong'.tr);
        }
        break;

      case PinLockMode.setup:
        if (!isConfirming) {
          setState(() {
            setupFirstPin = enteredPin;
            enteredPin = '';
            isConfirming = true;
          });
        } else {
          if (enteredPin == setupFirstPin) {
            await storage.setPin(enteredPin);
            await storage.setPinLockEnabled(true);
            Get.snackbar(
              'success'.tr,
              'pin_lock_success'.tr,
              backgroundColor: UColors.profitGreen,
              colorText: Colors.white,
              snackPosition: SnackPosition.BOTTOM,
              margin: const EdgeInsets.all(16),
              duration: const Duration(seconds: 2),
            );
            if (widget.onSuccess != null) {
              widget.onSuccess!();
            } else {
              Get.back();
            }
          } else {
            _triggerError('pin_lock_mismatch'.tr);
            setState(() {
              isConfirming = false;
              setupFirstPin = '';
            });
          }
        }
        break;

      case PinLockMode.disable:
        final savedPin = storage.getPin();
        if (enteredPin == savedPin) {
          await storage.setPinLockEnabled(false);
          await storage.setPin('');
          Get.snackbar(
            'success'.tr,
            'pin_lock_disabled'.tr,
            backgroundColor: Colors.orange,
            colorText: Colors.white,
            snackPosition: SnackPosition.BOTTOM,
            margin: const EdgeInsets.all(16),
            duration: const Duration(seconds: 2),
          );
          if (widget.onSuccess != null) {
            widget.onSuccess!();
          } else {
            Get.back();
          }
        } else {
          _triggerError('pin_lock_wrong'.tr);
        }
        break;
    }
  }

  void _triggerError(String msg) {
    setState(() {
      hasError = true;
      errorMessage = msg;
    });

    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) {
        setState(() {
          enteredPin = '';
          hasError = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;

    String title;
    String subtitle;

    switch (widget.mode) {
      case PinLockMode.enter:
        title = 'pin_lock_title'.tr;
        subtitle = 'pin_lock_enter_sub'.tr;
        break;
      case PinLockMode.setup:
        if (!isConfirming) {
          title = 'pin_lock_new_pin'.tr;
          subtitle = 'pin_lock_subtitle'.tr;
        } else {
          title = 'pin_lock_confirm_pin'.tr;
          subtitle = 'pin_lock_confirm_pin'.tr;
        }
        break;
      case PinLockMode.disable:
        title = 'pin_lock_disable_btn'.tr;
        subtitle = 'pin_lock_enter_sub'.tr;
        break;
    }

    return PopScope(
      canPop: widget.canCancel && widget.mode != PinLockMode.enter,
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: (widget.canCancel && widget.mode != PinLockMode.enter)
              ? IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
                  onPressed: () => Get.back(),
                )
              : null,
          actions: [
            if (widget.mode == PinLockMode.setup && isConfirming)
              TextButton(
                onPressed: () {
                  setState(() {
                    isConfirming = false;
                    setupFirstPin = '';
                    enteredPin = '';
                    hasError = false;
                    errorMessage = '';
                  });
                },
                child: Text(
                  'retry'.tr,
                  style: const TextStyle(color: UColors.accentBlue),
                ),
              ),
          ],
        ),
        body: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Top Header & Shield Icon
              Column(
                children: [
                  const SizedBox(height: 10),
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: (hasError ? UColors.lossRed : UColors.profitGreen)
                          .withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      hasError ? Iconsax.lock_1 : Iconsax.shield_security,
                      size: 36,
                      color: hasError ? UColors.lossRed : UColors.profitGreen,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32.0),
                    child: Text(
                      errorMessage.isNotEmpty ? errorMessage : subtitle,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: errorMessage.isNotEmpty
                            ? UColors.lossRed
                            : (isLight ? Colors.black54 : Colors.grey),
                        fontWeight: errorMessage.isNotEmpty
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),

                  // 4 Dots Pin Indicator
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(4, (index) {
                      final isFilled = index < enteredPin.length;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.symmetric(horizontal: 10),
                        width: isFilled ? 18 : 14,
                        height: isFilled ? 18 : 14,
                        decoration: BoxDecoration(
                          color: isFilled
                              ? (hasError
                                    ? UColors.lossRed
                                    : UColors.profitGreen)
                              : Colors.transparent,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: hasError
                                ? UColors.lossRed
                                : (isFilled
                                      ? UColors.profitGreen
                                      : (isLight
                                            ? Colors.grey.shade400
                                            : Colors.grey.shade600)),
                            width: 2,
                          ),
                        ),
                      );
                    }),
                  ),
                ],
              ),

              // Bottom Numeric Keypad
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 36.0,
                  vertical: 20,
                ),
                child: Column(
                  children: [
                    _buildKeypadRow(['1', '2', '3'], isLight),
                    const SizedBox(height: 16),
                    _buildKeypadRow(['4', '5', '6'], isLight),
                    const SizedBox(height: 16),
                    _buildKeypadRow(['7', '8', '9'], isLight),
                    const SizedBox(height: 16),
                    _buildBottomRow(isLight),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildKeypadRow(List<String> values, bool isLight) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: values.map((val) => _buildKeypadButton(val, isLight)).toList(),
    );
  }

  Widget _buildBottomRow(bool isLight) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        // Clear Button
        SizedBox(
          width: 70,
          height: 70,
          child: TextButton(
            onPressed: enteredPin.isNotEmpty ? _onClearPressed : null,
            style: TextButton.styleFrom(shape: const CircleBorder()),
            child: Text(
              'C',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: enteredPin.isNotEmpty
                    ? (isLight ? Colors.black54 : Colors.grey)
                    : Colors.transparent,
              ),
            ),
          ),
        ),

        // '0' Button
        _buildKeypadButton('0', isLight),

        // Backspace Button
        SizedBox(
          width: 70,
          height: 70,
          child: IconButton(
            onPressed: enteredPin.isNotEmpty ? _onBackspacePressed : null,
            icon: Icon(
              Icons.backspace_outlined,
              size: 24,
              color: enteredPin.isNotEmpty
                  ? (isLight ? Colors.black87 : Colors.white)
                  : Colors.transparent,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildKeypadButton(String digit, bool isLight) {
    return SizedBox(
      width: 70,
      height: 70,
      child: Material(
        color: isLight ? Colors.grey.shade100 : const Color(0xFF1E202B),
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _onDigitPressed(digit),
          splashColor: UColors.profitGreen.withValues(alpha: 0.2),
          child: Center(
            child: Text(
              digit,
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ),
    );
  }
}
