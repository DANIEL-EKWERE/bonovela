import 'package:flutter/material.dart';
import '../../../core/constants/app_icons.dart';

enum TaskRepeat { daily, once }

class RewardTask {
  final String key;
  final String title;
  final String description;
  final IconData icon;
  final int bonus;
  final TaskRepeat repeat;

  /// Daily tasks only: how many times per day.
  final int max;

  /// Opened when the task starts (e.g. Bonovela's Instagram page).
  final String? url;

  const RewardTask({
    required this.key,
    required this.title,
    required this.description,
    required this.icon,
    required this.bonus,
    this.repeat = TaskRepeat.daily,
    this.max = 1,
    this.url,
  });

  static const general = [
    RewardTask(
      key: 'video',
      title: 'Watch a video',
      description: 'Earn bonus every time you finish watching a short video',
      icon: AppIcons.play,
      bonus: 1,
      max: 5,
    ),
    // Off for now; uncomment to bring them back.
    // RewardTask(
    //   key: 'visit',
    //   title: 'Explore new stories',
    //   description: 'Open three different book pages to collect',
    //   icon: AppIcons.explore,
    //   bonus: 2,
    //   max: 3,
    // ),
    // RewardTask(
    //   key: 'share',
    //   title: 'Share a story',
    //   description: 'Share any book with a friend',
    //   icon: AppIcons.share,
    //   bonus: 3,
    // ),
  ];

  /// Once per account; Bonovela checks the condition before paying.
  static const account = [
    RewardTask(
      key: 'notifications',
      title: 'Turn on notifications',
      description: 'Get new chapters and offers · one-time reward',
      icon: AppIcons.bell,
      bonus: 10,
      repeat: TaskRepeat.once,
    ),
    RewardTask(
      key: 'verify_email',
      title: 'Verify your email',
      description: 'Confirm the link we emailed you · one-time reward',
      icon: AppIcons.mail,
      bonus: 20,
      repeat: TaskRepeat.once,
    ),
  ];

  /// Once per account (the server records the claim).
  static const social = [
    RewardTask(
      key: 'instagram',
      title: 'Follow us on Instagram',
      description: 'One-time reward',
      icon: AppIcons.instagram,
      bonus: 3,
      repeat: TaskRepeat.once,
      url: 'https://www.instagram.com/bonovela001',
    ),
    // Off for now; uncomment to bring them back (add each page's url).
    // RewardTask(
    //   key: 'facebook',
    //   title: 'Follow us on Facebook',
    //   description: 'One-time reward',
    //   icon: AppIcons.facebook,
    //   bonus: 3,
    //   repeat: TaskRepeat.once,
    // ),
    // RewardTask(
    //   key: 'tiktok',
    //   title: 'Follow us on TikTok',
    //   description: 'One-time reward',
    //   icon: AppIcons.tiktok,
    //   bonus: 3,
    //   repeat: TaskRepeat.once,
    // ),
    // RewardTask(
    //   key: 'invite',
    //   title: 'Invite a friend',
    //   description: 'Get bonus when a friend joins with your link',
    //   icon: AppIcons.userAdd,
    //   bonus: 50,
    //   repeat: TaskRepeat.once,
    // ),
  ];
}

class ReadingMilestone {
  final int minutes;
  final int bonus;
  final int vouchers;

  const ReadingMilestone(this.minutes, this.bonus, [this.vouchers = 0]);

  static const all = [ReadingMilestone(30, 5), ReadingMilestone(60, 10, 1), ReadingMilestone(120, 20, 1)];
}
