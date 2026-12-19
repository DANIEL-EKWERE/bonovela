import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/constants/app_colors.dart';
import '../../core/services/ads_service.dart';
import '../../widgets/banner_carousel.dart';
import '../../widgets/common.dart';
import 'controller/discover_controller.dart';
import 'widgets/feed_section_view.dart';
import '../../core/constants/app_icons.dart';

class DiscoverScreen extends GetView<DiscoverController> {
  const DiscoverScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: HeaderBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 8, 4),
                child: Row(
                  children: [
                    Expanded(child: SearchBarButton(onTap: controller.openSearch)),
                    const SizedBox(width: 4),
                    _HeaderAction(icon: AppIcons.rankFill, label: 'Ranking', onTap: controller.openRanking),
                    _HeaderAction(icon: AppIcons.gift, label: 'Rewards', onTap: controller.openRewards),
                  ],
                ),
              ),
              TabBar(
                isScrollable: true,
                controller: controller.tabController,
                tabs: [for (final t in controller.tabs) Tab(text: t, height: 40)],
              ),
              Expanded(
                child: TabBarView(
                  controller: controller.tabController,
                  children: [for (final t in controller.tabs) _TabFeed(tab: t)],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeaderAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _HeaderAction({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkResponse(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AppColors.primary, size: 24),
            Text(label, style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }
}

class _TabFeed extends GetView<DiscoverController> {
  final String tab;

  const _TabFeed({required this.tab});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final sections = controller.feeds[tab];
      if (sections == null && controller.failed.contains(tab)) {
        return EmptyState(
          icon: AppIcons.searchOff,
          message: "Couldn't load stories. Check your connection and try again.",
          actionLabel: 'Retry',
          onAction: () => controller.refreshTab(tab),
        );
      }
      if (sections == null) return const LoadingView();
      final more = sections.isNotEmpty && sections.last.endless && sections.last.nextOffset != null;
      return RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () => controller.refreshTab(tab),
        // The last section is an endless list: near the bottom, load more.
        child: NotificationListener<ScrollNotification>(
          onNotification: (n) {
            if (more && n.metrics.extentAfter < 800) controller.loadMore(tab);
            return false;
          },
          child: ListView(
            padding: const EdgeInsets.only(top: 4, bottom: 16),
            children: [
              if (tab == 'Hot') const BannerCarousel(placement: AdsService.discover),
              if (tab == 'Free') const BannerCarousel(placement: AdsService.freeTab),
              for (final s in sections) FeedSectionView(section: s),
              if (more)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Center(
                    child: SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.primary),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    });
  }
}
