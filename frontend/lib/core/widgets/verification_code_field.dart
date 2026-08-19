import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../app/theme/app_colors.dart';

class VerificationCodeField extends StatefulWidget {
  final int length;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onCompleted;
  final String? errorText;

  const VerificationCodeField({
    super.key,
    this.length = 6,
    this.onChanged,
    this.onCompleted,
    this.errorText,
  });

  @override
  State<VerificationCodeField> createState() => _VerificationCodeFieldState();
}

class _VerificationCodeFieldState extends State<VerificationCodeField> {
  late List<TextEditingController> _controllers;
  late List<FocusNode> _focusNodes;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(widget.length, (_) => TextEditingController());
    _focusNodes = List.generate(widget.length, (_) => FocusNode());

    for (int i = 0; i < widget.length; i++) {
      _focusNodes[i].addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    for (final focusNode in _focusNodes) {
      focusNode.dispose();
    }
    super.dispose();
  }

  String get currentCode => _controllers.map((c) => c.text).join();

  void _onTextChanged(int index, String value) {
    final cleanDigits = value.replaceAll(RegExp(r'\D'), '');

    if (cleanDigits.length > 1) {
      // Handle paste scenario across all fields
      _handlePaste(cleanDigits, index);
      return;
    }

    if (cleanDigits.isNotEmpty) {
      _controllers[index].text = cleanDigits[0];
      if (index < widget.length - 1) {
        _focusNodes[index + 1].requestFocus();
      } else {
        _focusNodes[index].unfocus();
      }
    } else {
      _controllers[index].clear();
    }

    final code = currentCode;
    widget.onChanged?.call(code);
    if (code.length == widget.length) {
      widget.onCompleted?.call(code);
    }

    setState(() {});
  }

  void _handlePaste(String pastedText, int startIndex) {
    final cleanText = pastedText.replaceAll(RegExp(r'\D'), '');
    if (cleanText.isEmpty) return;

    for (int i = 0; i < widget.length; i++) {
      if (i < cleanText.length) {
        _controllers[i].text = cleanText[i];
      } else {
        _controllers[i].clear();
      }
    }

    if (cleanText.length >= widget.length) {
      _focusNodes[widget.length - 1].unfocus();
    } else {
      _focusNodes[cleanText.length].requestFocus();
    }

    final code = currentCode;
    widget.onChanged?.call(code);
    if (code.length == widget.length) {
      widget.onCompleted?.call(code);
    }
    setState(() {});
  }

  void _handleKeyEvent(int index, KeyEvent event) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.backspace) {
      if (_controllers[index].text.isEmpty && index > 0) {
        _controllers[index - 1].clear();
        _focusNodes[index - 1].requestFocus();
        widget.onChanged?.call(currentCode);
        setState(() {});
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          label: 'Verification code entry input, 6 digits',
          child: LayoutBuilder(
            builder: (context, constraints) {
              final availableWidth = constraints.maxWidth;
              final gapWidth = (availableWidth < 320) ? 4.0 : 8.0;
              final boxWidth = ((availableWidth - (gapWidth * (widget.length - 1))) /
                      widget.length)
                  .clamp(26.0, 56.0);

              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(widget.length, (index) {
                  final isFocused = _focusNodes[index].hasFocus;
                  final hasValue = _controllers[index].text.isNotEmpty;

                  return SizedBox(
                    width: boxWidth,
                    height: boxWidth * 1.15,
                    child: KeyboardListener(
                      focusNode: FocusNode(),
                      onKeyEvent: (event) => _handleKeyEvent(index, event),
                      child: TextField(
                        controller: _controllers[index],
                        focusNode: _focusNodes[index],
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(widget.length),
                        ],
                        decoration: InputDecoration(
                          counterText: '',
                          filled: true,
                          fillColor: isFocused
                              ? const Color(0x77043322)
                              : (hasValue
                                  ? const Color(0x55043322)
                                  : const Color(0x3302291B)),
                          contentPadding: EdgeInsets.zero,
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: hasValue
                                  ? const Color(0x8826B079)
                                  : const Color(0x33E5C158),
                              width: 1.2,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: Color(0xFF26B079),
                              width: 2.0,
                            ),
                          ),
                          errorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: Color(0xFFFF6B6B),
                              width: 1.5,
                            ),
                          ),
                        ),
                        onChanged: (val) => _onTextChanged(index, val),
                      ),
                    ),
                  );
                }),
              );
            },
          ),
        ),
        if (widget.errorText != null && widget.errorText!.isNotEmpty) ...[
          const SizedBox(height: 10),
          Text(
            widget.errorText!,
            style: const TextStyle(
              color: Color(0xFFFF6B6B),
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }
}
