import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../providers/home_state_provider.dart';
import 'ibadah_tile.dart';

/// Section widget: "Today's Ibadah" header + 2-column grid of IbadahTiles.
class TodayIbadahGrid extends StatelessWidget {
  final List<IbadahItem> ibadahList;
  final bool isRamadanMode;
  final bool isMenstrualMode;

  const TodayIbadahGrid({
    super.key,
    required this.ibadahList,
    this.isRamadanMode = false,
    this.isMenstrualMode = false,
  });

  @override
  Widget build(BuildContext context) {
    Color headerColor = AppColors.textPrimary;
    if (isMenstrualMode) {
      headerColor = MenstrualColors.menstrualTextPrimary;
    } else if (isRamadanMode) {
      headerColor = RamadanColors.primaryDark;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Section header ──
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4.0),
          child: Text(
            "Today's Ibadah",
            style: TextStyle(
              color: headerColor,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 12),

        // ── 2-column grid ──
        _buildGrid(),
      ],
    );
  }

  Widget _buildGrid() {
    final List<Widget> rows = [];
    for (int i = 0; i < ibadahList.length; i += 2) {
      final left = ibadahList[i];
      final right = (i + 1 < ibadahList.length) ? ibadahList[i + 1] : null;

      rows.add(
        Padding(
          padding: EdgeInsets.only(bottom: i + 2 < ibadahList.length ? 10 : 0),
          child: Row(
            children: [
              Expanded(child: IbadahTile(item: left)),
              const SizedBox(width: 10),
              Expanded(
                child: right != null
                    ? IbadahTile(item: right)
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      );
    }
    return Column(children: rows);
  }
}
