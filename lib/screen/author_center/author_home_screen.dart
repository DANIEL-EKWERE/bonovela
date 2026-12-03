import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../config/routes.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_icons.dart';
import '../../core/services/account_service.dart';
import '../../core/services/author_service.dart';
import '../../core/utils/formatters.dart';
import '../../widgets/ui_kit.dart';
import '../author_income/controller/author_income_controller.dart';
import 'controller/author_center_controller.dart';

/// Author Center home: "Welcome back, [pen name]!", the profile card (tap to
/// edit) and the menu.
class AuthorHomeScreen extends GetView<AuthorCenterController> {
  const AuthorHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final account = Get.find<AccountService>();
    final author = Get.find<AuthorService>();
    final income = Get.find<AuthorIncomeController>();
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        leading: IconButton(onPressed: Get.back, icon: const Icon(AppIcons.arrowLeft)),
        title: const Text('My profile'),
      ),
      body: Obx(() {
        final user = account.user.value;
        if (user == null) return const SizedBox.shrink();
        final name = user.penName.isNotEmpty ? user.penName : user.name;
        final comments = [for (final s in author.stories) ...author.commentsFor(s)].length;
        return RefreshIndicator(
          onRefresh: () async {
            await author.sync();
            await income.load();
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              Text(
                'Welcome back, $name!',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.plum),
              ),
              const SizedBox(height: 14),
              _ProfileCard(
                name: name,
                initial: name.isEmpty ? '?' : name[0].toUpperCase(),
                authorId: user.authorId,
                followers: user.followers,
                following: user.following,
              ),
              const SizedBox(height: 14),
              WhiteCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    _MenuRow(
                      icon: AppIcons.book,
                      label: 'My Stories',
                      trailing: '${author.stories.length}',
                      onTap: () => _tab(0),
                    ),
                    _MenuRow(icon: Icons.add, label: 'Create new Story', onTap: () => Get.toNamed(AppRoutes.storyForm)),
                    _MenuRow(
                      icon: AppIcons.income,
                      label: 'My Income',
                      trailing: AuthorIncomeController.money(income.totalRevenue),
                      onTap: () => _tab(3),
                    ),
                    _MenuRow(icon: AppIcons.gift, label: 'Writer Benefits', onTap: () => _tab(1)),
                    _MenuRow(icon: AppIcons.chat, label: 'Comments', trailing: '$comments', onTap: () => _tab(2)),
                    _MenuRow(
                      icon: AppIcons.calendar,
                      label: 'Update Calendar',
                      onTap: () => Get.toNamed(AppRoutes.authorCalendar),
                    ),
                    _MenuRow(
                      icon: AppIcons.history,
                      label: 'Withdrawal History',
                      onTap: () => Get.toNamed(AppRoutes.withdrawals),
                      last: true,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}

/// Back to the Author Center on [index] (0 Story · 1 Writer Benefits ·
/// 2 Comment · 3 Income).
void _tab(int index) {
  Get.find<AuthorCenterController>().changeTab(index);
  Get.back();
}

class _ProfileCard extends StatelessWidget {
  final String name;
  final String initial;
  final String authorId;
  final int followers;
  final int following;

  const _ProfileCard({
    required this.name,
    required this.initial,
    required this.authorId,
    required this.followers,
    required this.following,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Get.toNamed(AppRoutes.editProfile),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(shape: BoxShape.circle, gradient: AppColors.buttonGradient),
                    child: Text(
                      initial,
                      style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.plum),
                        ),
                        if (authorId.isNotEmpty)
                          Row(
                            children: [
                              Text('ID $authorId', style: const TextStyle(color: AppColors.textSecondary)),
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                iconSize: 16,
                                tooltip: 'Copy your Author ID',
                                onPressed: () {
                                  Clipboard.setData(ClipboardData(text: authorId));
                                  toast('Author ID copied', authorId);
                                },
                                icon: const Icon(Icons.copy_rounded, color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                        Container(
                          margin: const EdgeInsets.only(top: 4),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
                          decoration: BoxDecoration(
                            border: Border.all(color: AppColors.primaryLight),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text('Edit profile', style: TextStyle(color: AppColors.primary, fontSize: 13)),
                        ),
                      ],
                    ),
                  ),
                  const Icon(AppIcons.chevronRight, color: AppColors.textHint),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(color: AppColors.blush, borderRadius: BorderRadius.circular(12)),
                child: Row(
                  children: [
                    _Count(value: followers, label: 'Followers'),
                    Container(width: 1, height: 34, color: AppColors.blushDeep),
                    _Count(value: following, label: 'Following'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Count extends StatelessWidget {
  final int value;
  final String label;

  const _Count({required this.value, required this.label});

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      children: [
        Text(Fmt.compact(value), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
        Text(label, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
      ],
    ),
  );
}

class _MenuRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? trailing;
  final VoidCallback onTap;
  final bool last;

  const _MenuRow({required this.icon, required this.label, required this.onTap, this.trailing, this.last = false});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          border: last ? null : const Border(bottom: BorderSide(color: AppColors.divider)),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: const BoxDecoration(color: AppColors.blush, shape: BoxShape.circle),
              child: Icon(icon, color: AppColors.primary, size: 19),
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(label, style: const TextStyle(fontSize: 15))),
            if (trailing != null)
              Text(
                trailing!,
                style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.textPrimary),
              ),
            const SizedBox(width: 6),
            const Icon(AppIcons.chevronRight, color: AppColors.textHint, size: 18),
          ],
        ),
      ),
    );
  }
}
