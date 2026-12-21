import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/constants/app_colors.dart';
import '../../widgets/common.dart';
import '../../widgets/ui_kit.dart';
import 'controller/rewards_controller.dart';
import 'models/reward_task.dart';
import '../../core/constants/app_icons.dart';

class RewardsScreen extends GetView<RewardsController> {
  const RewardsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SubPage(
      title: 'Earn Rewards',
      actions: [
        IconButton(
          onPressed: () => Get.defaultDialog(
            title: 'Rewards rules',
            middleText:
                'Bonus from check-ins and tasks expires after 3 days. Daily tasks reset at midnight. '
                'Bonus is spent before coins when unlocking chapters.',
            textConfirm: 'OK',
            confirmTextColor: Colors.white,
            buttonColor: AppColors.primary,
            onConfirm: Get.back,
          ),
          icon: const Icon(AppIcons.help),
        ),
      ],
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          _CheckInHeader(),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                _TaskSection(title: 'General Benefits', tasks: RewardTask.general),
                _TaskSection(title: 'Account Rewards', tasks: RewardTask.account),
                _InviteSection(),
                _TaskSection(title: 'Follow & Invite', tasks: RewardTask.social),
                _ReadingSection(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CheckInHeader extends GetView<RewardsController> {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.blushDeep, AppColors.surface],
        ),
      ),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      child: Obx(() {
        controller.streak.value; // rebuild after check-in
        final streak = controller.activeStreak;
        final today = controller.checkedInToday;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CurrencyIcon('bonus'),
                const SizedBox(width: 6),
                Text('My Bonus ${controller.bonus.value}', style: const TextStyle(fontWeight: FontWeight.w600)),
              ],
            ),
            const SizedBox(height: 12),
            WhiteCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Check-In Streak: $streak Day${streak == 1 ? '' : 's'}',
                    style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700, fontSize: 16),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      for (var i = 0; i < 7; i++)
                        Expanded(
                          child: _DaySlot(
                            day: i + 1,
                            reward: controller.checkInRewards[i],
                            done: i < streak,
                            next: !today && i == streak,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: GradientButton(
                      label: today ? 'Checked in today' : 'Check in',
                      width: 200,
                      onTap: today ? null : controller.checkIn,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }
}

class _DaySlot extends StatelessWidget {
  final int day;
  final int reward;
  final bool done;
  final bool next;

  const _DaySlot({required this.day, required this.reward, required this.done, required this.next});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: done ? AppColors.primary : (next ? AppColors.blushDeep : AppColors.blush),
            border: next ? Border.all(color: AppColors.primary, width: 1.5) : null,
          ),
          child: Icon(done ? AppIcons.check : AppIcons.bonus, color: done ? Colors.white : AppColors.primary, size: 18),
        ),
        const SizedBox(height: 4),
        Text('+$reward', style: const TextStyle(fontSize: 12)),
        Text('DAY $day', style: const TextStyle(fontSize: 9, color: AppColors.textHint)),
      ],
    );
  }
}

class _TaskSection extends GetView<RewardsController> {
  final String title;
  final List<RewardTask> tasks;

  const _TaskSection({required this.title, required this.tasks});

  @override
  Widget build(BuildContext context) {
    return WhiteCard(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
            child: Text(
              title,
              style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700, fontSize: 16),
            ),
          ),
          for (final t in tasks)
            Obx(() {
              final running = controller.runningTask.value == t.key;
              final done = controller.isDone(t);
              final max = controller.max(t);
              return ListTile(
                leading: Icon(t.icon, color: AppColors.plumLight),
                title: Row(
                  children: [
                    const CurrencyIcon('bonus', size: 16),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        '${t.bonus} Bonus${max > 1 ? ' (${controller.progress(t)}/$max)' : ''}',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                      ),
                    ),
                  ],
                ),
                subtitle: Text('${t.title} · ${t.description}', style: const TextStyle(fontSize: 12)),
                trailing: running
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
                      )
                    : PillButton(
                        label: done ? 'Done' : (t.key == 'video' ? 'Watch' : 'Go'),
                        onTap: done ? null : () => controller.doTask(t),
                      ),
              );
            }),
        ],
      ),
    );
  }
}

/// Invite Friends & Earn: 350 Bonus once 24 invited friends have signed up
/// with the code and made a purchase. Signed-in readers only.
class _InviteSection extends GetView<RewardsController> {
  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final r = controller.referral.value;
      if (r == null) return const SizedBox.shrink();
      final required = (r['required'] as num).toInt();
      final done = (r['qualified'] as num).toInt();
      final claimed = r['claimed'] == true;
      final claimable = r['claimable'] == true;
      return WhiteCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Invite Friends & Earn',
              style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700, fontSize: 16),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(AppIcons.userAdd, color: AppColors.plumLight),
                const SizedBox(width: 12),
                const CurrencyIcon('bonus', size: 16),
                const SizedBox(width: 4),
                Text('${r['reward']} Bonus', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                const Spacer(),
                controller.claimingReferral.value
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
                      )
                    : PillButton(
                        label: claimed ? 'Claimed' : 'Claim',
                        onTap: claimable ? controller.claimReferral : null,
                      ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Invite $required friends who sign up with your code and make a purchase.',
              style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: required == 0 ? 0 : done / required,
                minHeight: 8,
                color: AppColors.primary,
                backgroundColor: AppColors.primary.withValues(alpha: .12),
              ),
            ),
            const SizedBox(height: 4),
            Text('$done / $required successful referrals', style: const TextStyle(fontSize: 12)),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      text: 'Your code: ',
                      children: [
                        TextSpan(
                          text: '${r['code']}',
                          style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary),
                        ),
                      ],
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Copy code',
                  onPressed: () => controller.copy('${r['code']}', 'Code'),
                  icon: const Icon(AppIcons.copy, size: 20),
                ),
                IconButton(
                  tooltip: 'Copy invite link',
                  onPressed: controller.shareInvite,
                  icon: const Icon(AppIcons.share, size: 20),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }
}

class _ReadingSection extends GetView<RewardsController> {
  @override
  Widget build(BuildContext context) {
    return WhiteCard(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Obx(() {
        final minutes = controller.readingMinutes.value;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Daily Reading Rewards',
                      style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700, fontSize: 16),
                    ),
                  ),
                  Text('Today: $minutes min', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                ],
              ),
            ),
            for (final m in ReadingMilestone.all)
              ListTile(
                leading: const Icon(AppIcons.book, color: AppColors.plumLight),
                title: Row(
                  children: [
                    const CurrencyIcon('bonus', size: 16),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        '${m.bonus} Bonus',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                      ),
                    ),
                    if (m.vouchers > 0) ...[
                      const SizedBox(width: 8),
                      const CurrencyIcon('voucher', size: 16),
                      Text(' +${m.vouchers}', style: const TextStyle(fontSize: 13)),
                    ],
                  ],
                ),
                subtitle: Text(
                  'Read for ${m.minutes} mins · ${minutes.clamp(0, m.minutes)} / ${m.minutes}',
                  style: const TextStyle(fontSize: 12),
                ),
                trailing: controller.milestoneClaimed(m)
                    ? const PillButton(label: 'Done')
                    : PillButton(
                        label: minutes >= m.minutes ? 'Claim' : 'Go',
                        filled: minutes >= m.minutes,
                        onTap: minutes >= m.minutes ? () => controller.claimReading(m) : () => Get.back(),
                      ),
              ),
          ],
        );
      }),
    );
  }
}
