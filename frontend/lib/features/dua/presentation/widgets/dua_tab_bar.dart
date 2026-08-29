import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../providers/dua_provider.dart';

class DuaTabBar extends StatelessWidget {
  final MyDuaTab activeTab;
  final ValueChanged<MyDuaTab> onTabChanged;

  const DuaTabBar({
    super.key,
    required this.activeTab,
    required this.onTabChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        children: [
          Expanded(
            child: _buildTabItem(
              tab: MyDuaTab.bookmarks,
              label: 'Bookmarks',
              icon: activeTab == MyDuaTab.bookmarks
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
            ),
          ),
          Expanded(
            child: _buildTabItem(
              tab: MyDuaTab.favorites,
              label: 'Favorites',
              icon: activeTab == MyDuaTab.favorites
                  ? Icons.favorite_rounded
                  : Icons.favorite_outline_rounded,
            ),
          ),
          Expanded(
            child: _buildTabItem(
              tab: MyDuaTab.custom,
              label: 'Custom Dua',
              icon: Icons.edit_outlined,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabItem({
    required MyDuaTab tab,
    required String label,
    required IconData icon,
  }) {
    final isSelected = activeTab == tab;

    return InkWell(
      onTap: () => onTabChanged(tab),
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFEFF7F1) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 17,
              color: isSelected ? const Color(0xFF17352B) : const Color(0xFF6B7C73),
            ),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.inter(
                  fontSize: 12.5,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected ? const Color(0xFF17352B) : const Color(0xFF6B7C73),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
