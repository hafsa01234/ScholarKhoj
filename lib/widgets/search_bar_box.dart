import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class SearchBarBox extends StatelessWidget {
  const SearchBarBox({super.key, required this.onTap, this.hint = 'Search scholarships'});

  final VoidCallback onTap;
  final String hint;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 58,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFDCE6E0)),
        ),
        child: Row(
          children: [
            const Icon(Icons.search_rounded, color: AppColors.forest, size: 24),
            const SizedBox(width: 14),
            Expanded(
              child: Text(hint,
                  style: const TextStyle(color: AppColors.muted, fontSize: 16)),
            ),
            const Icon(Icons.tune_rounded, color: AppColors.forest, size: 24),
          ],
        ),
      ),
    );
  }
}