import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../core/constants/app_colors.dart';

/// Content Integrity System result: for each flagged chapter, the matched
/// passage, the original source and the correction required. [rows] are the
/// server's reports (Duplicate Detector or Originality Scanner).
void showIntegritySheet({required String title, required String intro, required List rows}) {
  Get.bottomSheet(
    Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(Get.context!).height * 0.8),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.error),
          ),
          const SizedBox(height: 6),
          Text(intro, style: const TextStyle(color: AppColors.textSecondary, height: 1.4)),
          const SizedBox(height: 10),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                for (final r in rows)
                  if (r is Map) _Row(r),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: Get.back,
              style: FilledButton.styleFrom(backgroundColor: AppColors.primary, shape: const StadiumBorder()),
              child: const Text('I understand'),
            ),
          ),
        ],
      ),
    ),
    isScrollControlled: true,
  );
}

class _Row extends StatelessWidget {
  final Map r;

  const _Row(this.r);

  @override
  Widget build(BuildContext context) {
    final source = r['source'] is Map ? r['source'] as Map : const {};
    final passage = r['passage']?.toString() ?? '';
    final title = r['chapter_title']?.toString() ?? '';
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8F8),
        border: Border.all(color: const Color(0xFFF2C9C9)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Chapter ${r['chapter_number']}${title.isNotEmpty && !title.startsWith('Chapter ') ? ' · $title' : ''}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              Text(
                '${r['pct']}% match',
                style: const TextStyle(color: AppColors.error, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          if (passage.isNotEmpty) ...[
            const SizedBox(height: 8),
            const Text('Matched passage', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
            Container(
              margin: const EdgeInsets.only(top: 4),
              padding: const EdgeInsets.all(10),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(left: BorderSide(color: AppColors.error, width: 3)),
              ),
              child: Text('“$passage”', style: const TextStyle(fontStyle: FontStyle.italic, height: 1.4)),
            ),
          ],
          const SizedBox(height: 8),
          Text.rich(
            TextSpan(
              children: [
                const TextSpan(
                  text: 'Original source: ',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
                TextSpan(text: '“${source['book'] ?? ''}”, Chapter ${source['chapter_number'] ?? ''}'),
              ],
            ),
            style: const TextStyle(fontSize: 13),
          ),
          const SizedBox(height: 4),
          Text.rich(
            TextSpan(
              children: [
                const TextSpan(
                  text: 'Correction required: ',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
                TextSpan(text: r['correction']?.toString() ?? ''),
              ],
            ),
            style: const TextStyle(fontSize: 13, height: 1.35),
          ),
        ],
      ),
    );
  }
}
