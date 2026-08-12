import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';

/// Card showing Ramadan Progress details: Fasting Day, Suhoor End, Iftar Time, and Ramadan Dua.
class RamadanProgressCard extends StatelessWidget {
  final String fastingDay;
  final String suhoorEndTime;
  final String suhoorTimeLeft;
  final String iftarTime;
  final String iftarTimeLeft;

  const RamadanProgressCard({
    super.key,
    this.fastingDay = '24 / 30',
    this.suhoorEndTime = '04:20 AM',
    this.suhoorTimeLeft = '--:--',
    this.iftarTime = '06:48 PM',
    this.iftarTimeLeft = '02h 35m',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Top header row: graphic + Ramadan Progress title ──
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Lantern / crescent graphic container
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: AppColors.accentGold.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Center(
                  child: Icon(
                    Icons.nights_stay_rounded,
                    color: Color(0xFF297933),
                    size: 32,
                  ),
                ),
              ),
              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title
                    Row(
                      children: const [
                        Text(
                          '✦  ',
                          style: TextStyle(
                            color: AppColors.accentGold,
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          'Ramadan Progress',
                          style: TextStyle(
                            color: Color(0xFF112016),
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          '  ✦',
                          style: TextStyle(
                            color: AppColors.accentGold,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Stats Columns
                    Row(
                      children: [
                        // Fasting Day
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Fasting Day',
                                style: TextStyle(
                                  color: Color(0xFF64748B),
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                fastingDay,
                                style: const TextStyle(
                                  color: Color(0xFF112016),
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Suhoor End
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Suhoor End',
                                style: TextStyle(
                                  color: Color(0xFF64748B),
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                suhoorEndTime,
                                style: const TextStyle(
                                  color: Color(0xFF112016),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Time left\n$suhoorTimeLeft',
                                style: const TextStyle(
                                  color: Color(0xFF94A3B8),
                                  fontSize: 9.5,
                                  height: 1.2,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Iftar Time
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Iftar Time',
                                style: TextStyle(
                                  color: Color(0xFF64748B),
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                iftarTime,
                                style: const TextStyle(
                                  color: Color(0xFF112016),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 2),
                              RichText(
                                text: TextSpan(
                                  children: [
                                    const TextSpan(
                                      text: 'Time left\n',
                                      style: TextStyle(
                                        color: Color(0xFF94A3B8),
                                        fontSize: 9.5,
                                      ),
                                    ),
                                    TextSpan(
                                      text: iftarTimeLeft,
                                      style: const TextStyle(
                                        color: Color(0xFF297933),
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // ── Bottom Dua Box ──
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFBEB),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: AppColors.accentGold.withValues(alpha: 0.25),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    children: const [
                      Text(
                        'اللَّهُمَّ أَعِنِّي عَلَى صِيَامِهِ وَقِيَامِهِ وَجَنِّبْنِي فِيهِ مِنْ هَفَوَاتِهِ وَآثَامِهِ',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Amiri',
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF112016),
                          height: 1.5,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        '"O Allah, help me to fast and stand (in prayer) in this month and keep me away from its errors and sins."',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 10.5,
                          color: Color(0xFF475569),
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.share_outlined,
                    color: Color(0xFF475569),
                    size: 18,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
