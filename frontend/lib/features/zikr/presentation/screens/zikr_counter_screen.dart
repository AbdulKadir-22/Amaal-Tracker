import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/di/providers.dart';
import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../home/presentation/widgets/home_background.dart';
import '../../domain/entities/zikr_entity.dart';

class ZikrCounterScreen extends ConsumerStatefulWidget {
  final String? zikrId;
  final String? zikrTitle;
  final String? zikrArabic;

  const ZikrCounterScreen({
    super.key,
    this.zikrId,
    this.zikrTitle,
    this.zikrArabic,
  });

  @override
  ConsumerState<ZikrCounterScreen> createState() => _ZikrCounterScreenState();
}

class _ZikrCounterScreenState extends ConsumerState<ZikrCounterScreen>
    with SingleTickerProviderStateMixin {
  late String _activeZikrId;
  late AnimationController _pulseController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _activeZikrId = widget.zikrId ?? 'default_subhanallah';

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.94).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _onTapCount(ZikrEntity zikr) {
    HapticFeedback.lightImpact();
    _pulseController.forward().then((_) => _pulseController.reverse());
    ref.read(zikrStateNotifierProvider.notifier).incrementCount(zikr.id);
  }

  void _onUndo(ZikrEntity zikr) {
    HapticFeedback.selectionClick();
    ref.read(zikrStateNotifierProvider.notifier).undoLastIncrement(zikr.id);
  }

  void _onReset(ZikrEntity zikr) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Reset Count?'),
        content: Text('Are you sure you want to reset today\'s count for "${zikr.title}" to 0?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: AppColors.onSurfaceMuted)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              ref.read(zikrStateNotifierProvider.notifier).resetCount(zikr.id);
            },
            child: const Text('Reset', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _onEditGoal(ZikrEntity zikr) {
    final controller = TextEditingController(text: zikr.targetCount.toString());
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Edit Daily Goal'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Set new target repetitions for "${zikr.title}":',
                style: const TextStyle(fontSize: 13, color: AppColors.onSurfaceMuted)),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              autofocus: true,
              decoration: InputDecoration(
                hintText: 'Target count (e.g. 100, 500)',
                filled: true,
                fillColor: Colors.grey.shade100,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.surfaceBorder),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: AppColors.onSurfaceMuted)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryMedium,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () {
              final newTarget = int.tryParse(controller.text.trim());
              if (newTarget != null && newTarget > 0) {
                Navigator.pop(ctx);
                ref.read(zikrStateNotifierProvider.notifier).updateTarget(zikr.id, newTarget);
              }
            },
            child: const Text('Save Goal', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _onAddManually(ZikrEntity zikr) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Add Count Manually'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Enter number of repetitions to add to "${zikr.title}":',
                style: const TextStyle(fontSize: 13, color: AppColors.onSurfaceMuted)),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              autofocus: true,
              decoration: InputDecoration(
                hintText: 'e.g. 10, 33, 100',
                filled: true,
                fillColor: Colors.grey.shade100,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.surfaceBorder),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: AppColors.onSurfaceMuted)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryMedium,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () {
              final addAmount = int.tryParse(controller.text.trim());
              if (addAmount != null && addAmount > 0) {
                Navigator.pop(ctx);
                ref
                    .read(zikrStateNotifierProvider.notifier)
                    .setCount(zikr.id, zikr.currentCount + addAmount);
              }
            },
            child: const Text('Add Count', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final zikrState = ref.watch(zikrStateNotifierProvider);

    // Resolve active zikr entity
    ZikrEntity? zikr = zikrState.getZikrById(_activeZikrId);
    zikr ??= zikrState.allZikrs.firstWhere(
      (z) => z.id == _activeZikrId,
      orElse: () => zikrState.allZikrs.isNotEmpty
          ? zikrState.allZikrs.first
          : ZikrEntity(
              id: 'default_subhanallah',
              title: widget.zikrTitle ?? 'SubhanAllah',
              arabic: widget.zikrArabic ?? 'سُبْحَانَ ٱللَّٰهِ',
              translation: 'Glory be to Allah',
              targetCount: 100,
              currentCount: 45,
              createdAt: DateTime.now(),
              isCustom: false,
            ),
    );

    final isCompleted = zikr.currentCount >= zikr.targetCount;

    return Scaffold(
      body: HomeBackground(
        mode: HomeBackgroundMode.defaultMode,
        isScrollable: false,
        child: SafeArea(
          child: Column(
            children: [
              // ── Header Row ──
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _IconCircleButton(
                      icon: Icons.arrow_back_rounded,
                      onTap: () => context.pop(),
                    ),
                    Column(
                      children: const [
                        Text(
                          'Dhikr Counter & Goals',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Count your Dhikr and achieve your goals',
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        _IconCircleButton(
                          icon: Icons.menu_book_rounded,
                          onTap: () => context.push(RouteNames.myZikrPath),
                        ),
                        const SizedBox(width: 8),
                        _IconCircleButton(
                          icon: Icons.more_horiz_rounded,
                          onTap: () {},
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Column(
                    children: [
                      const SizedBox(height: 12),

                      // ── Top Goal Card ──
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceCream,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.goldBorder, width: 1),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.04),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: const BoxDecoration(
                                    color: AppColors.primaryMedium,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.track_changes_rounded,
                                    color: AppColors.goldLight,
                                    size: 22,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          const Text(
                                            'Today\'s Goal',
                                            style: TextStyle(
                                              color: AppColors.onSurfaceMuted,
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                          Row(
                                            crossAxisAlignment: CrossAxisAlignment.baseline,
                                            textBaseline: TextBaseline.alphabetic,
                                            children: [
                                              Text(
                                                '${zikr.targetCount} ',
                                                style: const TextStyle(
                                                  color: AppColors.onSurfaceStrong,
                                                  fontSize: 18,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                              const Text(
                                                'repetitions',
                                                style: TextStyle(
                                                  color: AppColors.onSurfaceMuted,
                                                  fontSize: 11,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.center,
                                        children: [
                                          const Text(
                                            'Completed',
                                            style: TextStyle(
                                              color: AppColors.onSurfaceMuted,
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                          Text(
                                            '${zikr.currentCount}',
                                            style: const TextStyle(
                                              color: AppColors.emeraldDeep,
                                              fontSize: 18,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ],
                                      ),
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.end,
                                        children: [
                                          const Text(
                                            'Remaining',
                                            style: TextStyle(
                                              color: AppColors.onSurfaceMuted,
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                          Text(
                                            '${zikr.remaining}',
                                            style: const TextStyle(
                                              color: Color(0xFFD97706),
                                              fontSize: 18,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: zikr.progressRatio,
                                minHeight: 6,
                                backgroundColor: Colors.amber.shade100.withValues(alpha: 0.5),
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  AppColors.primaryMedium,
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${(zikr.progressRatio * 100).toInt()}% completed',
                              style: const TextStyle(
                                color: AppColors.primaryMedium,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // ── Current Dhikr Info ──
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Text('—  ', style: TextStyle(color: AppColors.onSurfaceMuted)),
                          Text(
                            'Current Dhikr',
                            style: TextStyle(
                              color: AppColors.onSurfaceMuted,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.5,
                            ),
                          ),
                          Text('  —', style: TextStyle(color: AppColors.onSurfaceMuted)),
                        ],
                      ),
                      const SizedBox(height: 8),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (zikr.arabic != null)
                            Expanded(
                              child: Text(
                                zikr.arabic!,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontFamily: 'Amiri',
                                  fontSize: 30,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primaryDark,
                                ),
                              ),
                            ),
                          Container(
                            width: 32,
                            height: 32,
                            margin: const EdgeInsets.only(left: 6),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceMuted,
                              shape: BoxShape.circle,
                            ),
                            child: IconButton(
                              icon: const Icon(Icons.volume_up_outlined,
                                  size: 16, color: AppColors.primaryMedium),
                              padding: EdgeInsets.zero,
                              onPressed: () {
                                HapticFeedback.selectionClick();
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        zikr.title,
                        style: const TextStyle(
                          color: AppColors.emeraldDeep,
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (zikr.translation != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          zikr.translation!,
                          style: const TextStyle(
                            color: AppColors.onSurfaceMuted,
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),

                      // ── Target Reached Congratulatory Banner ──
                      if (isCompleted) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceCream,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.accentGold),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: const [
                              Text('🎉 ', style: TextStyle(fontSize: 18)),
                              Text(
                                'Target Reached! MashaAllah 💚',
                                style: TextStyle(
                                  color: AppColors.primaryDark,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],

                      // ── Circular Gauge & Counter Dial ──
                      SizedBox(
                        width: 220,
                        height: 220,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            CustomPaint(
                              size: const Size(220, 220),
                              painter: _GaugeRingPainter(
                                progressRatio: zikr.progressRatio,
                              ),
                            ),
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  '${zikr.currentCount}',
                                  style: const TextStyle(
                                    color: AppColors.primaryDark,
                                    fontSize: 44,
                                    fontWeight: FontWeight.w800,
                                    height: 1.0,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '/ ${zikr.targetCount}',
                                  style: const TextStyle(
                                    color: AppColors.onSurfaceMuted,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                InkWell(
                                  onTap: () => _onReset(zikr!),
                                  borderRadius: BorderRadius.circular(16),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(color: AppColors.surfaceBorderAccent),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: const [
                                        Icon(Icons.refresh_rounded,
                                            size: 13, color: AppColors.emeraldDeep),
                                        SizedBox(width: 4),
                                        Text(
                                          'Reset',
                                          style: TextStyle(
                                            color: AppColors.emeraldDeep,
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // ── Tap Buttons Row (Undo, Tap to Count, Add Manually) ──
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Undo Button
                          Column(
                            children: [
                              InkWell(
                                onTap: () => _onUndo(zikr!),
                                borderRadius: BorderRadius.circular(28),
                                child: Container(
                                  width: 54,
                                  height: 54,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: AppColors.surfaceBorder, width: 1.2),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha: 0.04),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: const Icon(
                                    Icons.undo_rounded,
                                    color: AppColors.onSurfaceStrong,
                                    size: 22,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'Undo',
                                style: TextStyle(
                                  color: AppColors.onSurfaceMuted,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),

                          // Main Big Tap Button
                          ScaleTransition(
                            scale: _scaleAnimation,
                            child: GestureDetector(
                              onTap: () => _onTapCount(zikr!),
                              child: Container(
                                width: 94,
                                height: 94,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFF0E6343),
                                      Color(0xFF02291B),
                                    ],
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                  ),
                                  border: Border.all(
                                    color: AppColors.accentGold.withValues(alpha: 0.4),
                                    width: 2,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.primaryMedium.withValues(alpha: 0.35),
                                      blurRadius: 16,
                                      spreadRadius: 2,
                                      offset: const Offset(0, 6),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: const [
                                    Icon(
                                      Icons.touch_app_outlined,
                                      color: AppColors.accentGold,
                                      size: 26,
                                    ),
                                    SizedBox(height: 2),
                                    Text(
                                      'Tap to Count',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Text(
                                      '+1',
                                      style: TextStyle(
                                        color: AppColors.accentGold,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),

                          // Add Manually Button
                          Column(
                            children: [
                              InkWell(
                                onTap: () => _onAddManually(zikr!),
                                borderRadius: BorderRadius.circular(28),
                                child: Container(
                                  width: 54,
                                  height: 54,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: AppColors.surfaceBorder, width: 1.2),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha: 0.04),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: const Center(
                                    child: Text(
                                      '+1',
                                      style: TextStyle(
                                        color: AppColors.onSurfaceStrong,
                                        fontSize: 17,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'Add Manually',
                                style: TextStyle(
                                  color: AppColors.onSurfaceMuted,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 26),

                      // ── Daily Progress Section ──
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.surfaceBorder, width: 1),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.03),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: const [
                                    Icon(Icons.show_chart_rounded,
                                        size: 18, color: AppColors.primaryMedium),
                                    SizedBox(width: 6),
                                    Text(
                                      'Daily Progress',
                                      style: TextStyle(
                                        color: AppColors.onSurfaceStrong,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                                InkWell(
                                  onTap: () => _onEditGoal(zikr!),
                                  child: Row(
                                    children: const [
                                      Text(
                                        'Edit Goal',
                                        style: TextStyle(
                                          color: AppColors.primaryMedium,
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      SizedBox(width: 4),
                                      Icon(
                                        Icons.edit_note_rounded,
                                        color: AppColors.primaryMedium,
                                        size: 18,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _DailyProgressTile(
                                  icon: Icons.track_changes_rounded,
                                  value: '${zikr.targetCount}',
                                  label: 'Daily Goal',
                                ),
                                _DailyProgressTile(
                                  icon: Icons.check_circle_outline_rounded,
                                  value: '${zikr.currentCount}',
                                  label: 'Completed',
                                ),
                                _DailyProgressTile(
                                  icon: Icons.circle_outlined,
                                  value: '${zikr.remaining}',
                                  label: 'Remaining',
                                ),
                                _DailyProgressTile(
                                  icon: Icons.local_fire_department_rounded,
                                  value: '${zikrState.streakDays} Days',
                                  label: 'Current Streak',
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),

                      // ── Dhikr Change Section ──
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: const [
                                  Icon(Icons.swap_horiz_rounded,
                                      size: 18, color: AppColors.primaryMedium),
                                  SizedBox(width: 6),
                                  Text(
                                    'Dhikr Change',
                                    style: TextStyle(
                                      color: AppColors.onSurfaceStrong,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                              GestureDetector(
                                onTap: () => context.push(RouteNames.myZikrPath),
                                child: Row(
                                  children: const [
                                    Text(
                                      'View All Dhikr',
                                      style: TextStyle(
                                        color: AppColors.onSurfaceMuted,
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    SizedBox(width: 2),
                                    Icon(
                                      Icons.chevron_right_rounded,
                                      color: AppColors.onSurfaceMuted,
                                      size: 16,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // Horizontal scroll of available dhikrs
                          SizedBox(
                            height: 68,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              physics: const BouncingScrollPhysics(),
                              itemCount: zikrState.allZikrs.length,
                              separatorBuilder: (context, index) => const SizedBox(width: 10),
                              itemBuilder: (context, index) {
                                final item = zikrState.allZikrs[index];
                                final isSelected = item.id == _activeZikrId;

                                return InkWell(
                                  onTap: () {
                                    setState(() {
                                      _activeZikrId = item.id;
                                    });
                                  },
                                  borderRadius: BorderRadius.circular(14),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? AppColors.surfaceCream
                                          : AppColors.surface,
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: isSelected
                                            ? AppColors.goldBorder
                                            : AppColors.surfaceBorder,
                                        width: isSelected ? 1.5 : 1,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 38,
                                          height: 38,
                                          decoration: BoxDecoration(
                                            color: AppColors.surfaceMuted,
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(
                                            Icons.auto_awesome_rounded,
                                            color: AppColors.emeraldDeep,
                                            size: 18,
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              item.title,
                                              style: TextStyle(
                                                color: AppColors.onSurfaceStrong,
                                                fontSize: 13,
                                                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                                              ),
                                            ),
                                            if (item.arabic != null)
                                              Text(
                                                item.arabic!,
                                                style: const TextStyle(
                                                  fontFamily: 'Amiri',
                                                  color: AppColors.onSurfaceMuted,
                                                  fontSize: 12,
                                                ),
                                              ),
                                          ],
                                        ),
                                        const SizedBox(width: 8),
                                        const Icon(
                                          Icons.chevron_right_rounded,
                                          color: AppColors.onSurfaceMuted,
                                          size: 16,
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IconCircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _IconCircleButton({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: 0.12),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
        child: Icon(
          icon,
          color: Colors.white,
          size: 18,
        ),
      ),
    );
  }
}

class _DailyProgressTile extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _DailyProgressTile({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: const BoxDecoration(
            color: AppColors.surfaceMuted,
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            size: 18,
            color: AppColors.emeraldDeep,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(
            color: AppColors.onSurfaceStrong,
            fontSize: 14.5,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.onSurfaceMuted,
            fontSize: 10.5,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _GaugeRingPainter extends CustomPainter {
  final double progressRatio;

  _GaugeRingPainter({required this.progressRatio});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width / 2) - 12;

    const startAngle = math.pi * 0.75;
    const sweepAngle = math.pi * 1.5;

    // Background Arc
    final bgPaint = Paint()
      ..color = AppColors.surfaceBorder
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      bgPaint,
    );

    // Active Progress Arc
    final activeSweep = sweepAngle * progressRatio.clamp(0.0, 1.0);
    final activePaint = Paint()
      ..color = AppColors.primaryMedium
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      activeSweep,
      false,
      activePaint,
    );

    // Indicator Dot at top of arc
    final currentAngle = startAngle + activeSweep;
    final dotX = center.dx + radius * math.cos(currentAngle);
    final dotY = center.dy + radius * math.sin(currentAngle);

    final dotBgPaint = Paint()..color = Colors.white;
    final dotInnerPaint = Paint()..color = AppColors.primaryMedium;

    canvas.drawCircle(Offset(dotX, dotY), 8, dotBgPaint);
    canvas.drawCircle(Offset(dotX, dotY), 5, dotInnerPaint);
  }

  @override
  bool shouldRepaint(covariant _GaugeRingPainter oldDelegate) {
    return oldDelegate.progressRatio != progressRatio;
  }
}
