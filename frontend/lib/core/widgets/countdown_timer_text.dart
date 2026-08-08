import 'dart:async';
import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';

class CountdownTimerText extends StatefulWidget {
  final int initialSeconds;
  final String labelPrefix;
  final VoidCallback? onTimerComplete;

  const CountdownTimerText({
    super.key,
    this.initialSeconds = 45,
    required this.labelPrefix,
    this.onTimerComplete,
  });

  @override
  State<CountdownTimerText> createState() => CountdownTimerTextState();
}

class CountdownTimerTextState extends State<CountdownTimerText> {
  late int _remainingSeconds;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _remainingSeconds = widget.initialSeconds;
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        setState(() {
          _remainingSeconds--;
        });
      } else {
        _timer?.cancel();
        widget.onTimerComplete?.call();
      }
    });
  }

  void resetTimer([int? newSeconds]) {
    setState(() {
      _remainingSeconds = newSeconds ?? widget.initialSeconds;
    });
    _startTimer();
  }

  bool get isFinished => _remainingSeconds <= 0;

  String get _formattedTime {
    final minutes = (_remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (_remainingSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0x2202291B),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isFinished ? Colors.white12 : const Color(0x33E5C158),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.access_time_rounded,
            size: 16,
            color: isFinished ? AppColors.textMuted : AppColors.accentGold,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '${widget.labelPrefix} ',
                    style: TextStyle(
                      color: isFinished ? AppColors.textMuted : AppColors.textSecondary,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  TextSpan(
                    text: _formattedTime,
                    style: TextStyle(
                      color: isFinished ? AppColors.textMuted : AppColors.accentGold,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}
