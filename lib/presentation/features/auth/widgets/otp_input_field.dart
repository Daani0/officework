import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class OTPInputField extends StatefulWidget {
  final List<TextEditingController> controllers;
  final List<FocusNode> focusNodes;
  final ValueChanged<String> onCodeChanged;
  final bool isVerified;

  const OTPInputField({
    Key? key,
    required this.controllers,
    required this.focusNodes,
    required this.onCodeChanged,
    this.isVerified = false,
  }) : super(key: key);

  @override
  State<OTPInputField> createState() => _OTPInputFieldState();
}

class _OTPInputFieldState extends State<OTPInputField> {
  void _onFieldChanged(String value, int index) {
    if (value.isNotEmpty && index < 3) {
      FocusScope.of(context).requestFocus(widget.focusNodes[index + 1]);
    } else if (value.isEmpty && index > 0) {
      FocusScope.of(context).requestFocus(widget.focusNodes[index - 1]);
    }
    widget.onCodeChanged(widget.controllers.map((c) => c.text).join());
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Enter 4-Digit OTP',
          style: AppTextStyles.heading2.copyWith(
            fontSize: 18,
            color: AppColors.textDark,
          ),
        ),
        const SizedBox(height: 16),

        // 4-Digit Code Input
        LayoutBuilder(
          builder: (context, constraints) {
            final availableWidth = constraints.maxWidth;
            final digitWidth = (availableWidth - 30) / 4;

            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(4, (index) {
                return SizedBox(
                  width: digitWidth,
                  child: TextField(
                    controller: widget.controllers[index],
                    focusNode: widget.focusNodes[index],
                    textAlign: TextAlign.center,
                    keyboardType: TextInputType.number,
                    maxLength: 1,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      color: widget.isVerified
                          ? Colors.green
                          : AppColors.loginGreen,
                    ),
                    decoration: InputDecoration(
                      counterText: '',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: widget.controllers[index].text.isEmpty
                              ? AppColors.borderColor
                              : AppColors.loginGreen,
                          width: 2,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: AppColors.loginGreen,
                          width: 2.5,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: widget.controllers[index].text.isEmpty
                              ? AppColors.borderColor
                              : AppColors.loginGreen,
                          width: 2,
                        ),
                      ),
                      filled: widget.isVerified,
                      fillColor: widget.isVerified
                          ? Colors.green.withOpacity(0.1)
                          : null,
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onChanged: (value) => _onFieldChanged(value, index),
                    readOnly: widget.isVerified,
                  ),
                );
              }),
            );
          },
        ),
      ],
    );
  }
}
