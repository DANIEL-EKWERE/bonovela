import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../config/routes.dart';
import '../../core/constants/app_colors.dart';
import '../../widgets/common.dart';
import '../../widgets/ui_kit.dart';
import 'controller/profile_controller.dart';
import '../../core/constants/app_icons.dart';

// Profile colours: light purple menu, light pink wallet, gold membership.
const _lightPurple = Color(0xFFEFE3FA);
const _lightPink = Color(0xFFFFE4F0);
const _goldInk = Color(0xFF4A3200);
const _goldInkSoft = Color(0xFF6B4A06);

class ProfileScreen extends GetView<ProfileController> {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: HeaderBackground(
        child: SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
            children: [
              _UserHeader(),
              const SizedBox(height: 12),
              _WalletCard(),
              const SizedBox(height: 12),
              _SubscriptionBanner(),
              const SizedBox(height: 12),
              _Menu(),
            ],
          ),
        ),
      ),
    );
  }
}

class _UserHeader extends GetView<ProfileController> {
  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final user = controller.user.value;
      return Column(
        children: [
          InkWell(
            onTap: controller.openHeader,
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: user == null ? AppColors.blushDeep : AppColors.plum,
                  child: user == null
                      ? const Icon(AppIcons.userFill, color: Colors.white, size: 32)
                      : Text(
                          user.initial,
                          style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w600),
                        ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              user?.name ?? 'Sign in / Sign up',
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                            ),
                          ),
                          if (controller.isPlus) ...[
                            const SizedBox(width: 6),
                            const Icon(AppIcons.diamondFill, color: AppColors.primary, size: 18),
                          ],
                        ],
                      ),
                      Text(
                        user == null
                            ? 'Sync your library and wallet across devices'
                            : user.readerId.isEmpty
                            ? 'Not linked to Bonovela yet · sign in with email to get your ID'
                            : [
                                'Reader ID: ${user.readerId}',
                                if (user.authorId.isNotEmpty) 'Author ID: ${user.authorId}',
                              ].join(' · '),
                        style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                const Icon(AppIcons.chevronRight, color: AppColors.textHint),
              ],
            ),
          ),
          if (user != null) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                _Stat(
                  value: user.followers,
                  label: 'Followers',
                  onTap: () => controller.open(AppRoutes.followList, arguments: 0),
                ),
                Container(width: 1, height: 24, color: AppColors.divider),
                _Stat(
                  value: controller.following.length,
                  label: 'Following',
                  onTap: () => controller.open(AppRoutes.followList, arguments: 1),
                ),
              ],
            ),
          ],
        ],
      );
    });
  }
}

class _Stat extends StatelessWidget {
  final int value;
  final String label;
  final VoidCallback onTap;

  const _Stat({required this.value, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) => Expanded(
    child: InkWell(
      onTap: onTap,
      child: Column(
        children: [
          Text('$value', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
        ],
      ),
    ),
  );
}

class _WalletCard extends GetView<ProfileController> {
  @override
  Widget build(BuildContext context) {
    Widget balance(String kind, RxInt value, String label) => Row(
      children: [
        CurrencyIcon(kind, size: 22),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Obx(() => Text('${value.value}', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700))),
            Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
          ],
        ),
      ],
    );

    return WhiteCard(
      margin: EdgeInsets.zero,
      color: _lightPink,
      child: Column(
        children: [
          InkWell(
            onTap: () => controller.open(AppRoutes.wallet),
            child: const Row(
              children: [
                Text('My Wallet', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                Spacer(),
                Text('Detail', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                Icon(AppIcons.chevronRight, size: 18, color: AppColors.textHint),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              balance('coins', controller.coins, 'Coins'),
              const SizedBox(width: 24),
              balance('bonus', controller.bonus, 'Bonus'),
              const Spacer(),
              GradientButton(
                label: 'TOP UP',
                height: 38,
                fontSize: 14,
                onTap: () => controller.openAuthed(AppRoutes.topUp),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SubscriptionBanner extends GetView<ProfileController> {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => controller.open(AppRoutes.subscription),
      child: Shine(
        colors: Shine.gold,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Obx(() {
          controller.user.value; // rebuild on login/logout
          final plus = controller.isPlus;
          return Row(
            children: [
              const Icon(AppIcons.diamondFill, color: Colors.white),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      plus ? 'Short Story Membership · Active' : 'Short Story Membership',
                      style: const TextStyle(color: _goldInk, fontWeight: FontWeight.w700, fontSize: 15),
                    ),
                    const Text(
                      'Unlimited reading of all short stories',
                      style: TextStyle(color: _goldInkSoft, fontSize: 12),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(color: _goldInk, borderRadius: BorderRadius.circular(16)),
                child: Text(
                  plus ? 'VIEW' : 'GO',
                  style: const TextStyle(color: Color(0xFFFFE9A6), fontWeight: FontWeight.w700, fontSize: 13),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}

class _Menu extends GetView<ProfileController> {
  @override
  Widget build(BuildContext context) {
    return WhiteCard(
      padding: const EdgeInsets.symmetric(vertical: 4),
      margin: EdgeInsets.zero,
      color: _lightPurple,
      child: Obx(
        () => Column(
          children: [
            MenuTile(
              icon: AppIcons.mail,
              title: 'Inbox',
              trailing: controller.unread > 0 ? _Badge(controller.unread) : null,
              onTap: () => controller.open(AppRoutes.inbox),
            ),
            MenuTile(
              icon: AppIcons.write,
              title: 'Author Center',
              onTap: () => controller.openAuthed(AppRoutes.authorCenter),
            ),
            Shine(
              colors: Shine.pink,
              margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              child: MenuTile(
                icon: AppIcons.gift,
                iconColor: const Color(0xFFC2185B),
                title: 'Earn Rewards',
                trailing: const Icon(AppIcons.redeem, color: Color(0xFFC2185B), size: 20),
                onTap: () => controller.open(AppRoutes.rewards),
              ),
            ),
            MenuTile(
              icon: AppIcons.exchange,
              title: 'Exchange',
              onTap: () => controller.openAuthed(AppRoutes.exchange),
            ),
            Shine(
              colors: Shine.lightGold,
              margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              child: MenuTile(
                icon: AppIcons.ticket,
                iconColor: const Color(0xFFB8860B),
                title: 'Vouchers',
                value: '${controller.vouchers.value}',
                onTap: () => controller.open(AppRoutes.vouchers),
              ),
            ),
            MenuTile(icon: AppIcons.history, title: 'Viewed', onTap: controller.openViewed),
            MenuTile(
              icon: AppIcons.headset,
              title: 'Online Service',
              onTap: () => controller.open(AppRoutes.onlineService),
            ),
            MenuTile(icon: AppIcons.settings, title: 'Settings', onTap: () => controller.open(AppRoutes.settings)),
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final int count;

  const _Badge(this.count);

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
    decoration: BoxDecoration(color: AppColors.error, borderRadius: BorderRadius.circular(10)),
    child: Text(count > 99 ? '99+' : '$count', style: const TextStyle(color: Colors.white, fontSize: 11)),
  );
}
