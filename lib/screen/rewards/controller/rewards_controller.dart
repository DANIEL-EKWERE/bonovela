import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../core/api/api_client.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/services/account_service.dart';
import '../../../widgets/ui_kit.dart';
import '../models/reward_task.dart';

class RewardsController extends GetxController {
  final _account = Get.find<AccountService>();

  RxInt get bonus => _account.bonus;
  RxInt get streak => _account.checkInStreak;
  int get activeStreak => _account.activeStreak;
  RxInt get readingMinutes => _account.readingMinutesToday;
  bool get checkedInToday => _account.checkedInToday;
  List<int> get checkInRewards => AccountService.checkInRewards;

  /// Invite Friends & Earn status from the server (null when signed out).
  final Rxn<Map> referral = Rxn<Map>();
  final RxBool claimingReferral = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadReferral();
  }

  Future<void> loadReferral() async => referral.value = await _account.referralStatus();

  Future<void> claimReferral() async {
    if (claimingReferral.value) return;
    claimingReferral.value = true;
    try {
      referral.value = await _account.claimReferral();
      toast('Invite Friends & Earn', '+${referral.value!['reward']} bonus');
    } on ApiException catch (e) {
      toast('Not yet', e.message);
    } catch (_) {
      toast("Couldn't reach Bonovela", 'Check your connection and try again.');
    } finally {
      claimingReferral.value = false;
    }
  }

  Future<void> copy(String text, String what) async {
    await Clipboard.setData(ClipboardData(text: text));
    toast('$what copied', 'Send it to your friends.');
  }

  /// Ready-to-paste invite message with the code and link.
  Future<void> shareInvite() {
    final r = referral.value!;
    return copy(
      'Join me on Bonovela and discover amazing stories! Sign up with my code ${r['code']}:\n${r['link']}',
      'Invite message',
    );
  }

  /// The video task "plays" for a moment before paying out.
  final RxString runningTask = ''.obs;

  void checkIn() {
    final got = _account.checkIn();
    if (got > 0) toast('Checked in · day ${streak.value}', '+$got bonus');
  }

  int progress(RewardTask t) =>
      t.repeat == TaskRepeat.once ? (_account.oneTimeTasks.contains(t.key) ? 1 : 0) : _account.taskCount(t.key);

  int max(RewardTask t) => t.repeat == TaskRepeat.once ? 1 : t.max;

  bool isDone(RewardTask t) => progress(t) >= max(t);

  Future<void> doTask(RewardTask t) async {
    if (isDone(t)) return;
    if (t.repeat == TaskRepeat.once && !_account.isLoggedIn) {
      toast('Sign in first', 'Rewards are saved to your account.');
      return;
    }
    if (t.key == 'notifications' || t.key == 'verify_email') return _accountTask(t);
    runningTask.value = t.key;
    if (t.url != null) {
      // Opens Bonovela's page in the Instagram app (or the browser).
      final opened = await launchUrl(Uri.parse(t.url!), mode: LaunchMode.externalApplication);
      runningTask.value = '';
      if (!opened) return toast("Couldn't open the page", 'Please try again.');
    } else {
      // Stand-in for watching the ad.
      await Future.delayed(Duration(milliseconds: t.key == 'video' ? 1500 : 600));
      runningTask.value = '';
    }
    final ok = t.repeat == TaskRepeat.once
        ? _account.completeOneTimeTask(t.key, bonusAmount: t.bonus, source: t.title)
        : _account.completeDailyTask(t.key, bonusAmount: t.bonus, max: t.max, source: t.title);
    if (ok) toast(t.title, '+${t.bonus} bonus');
  }

  /// Notifications / email tasks: set things up, then Bonovela confirms.
  Future<void> _accountTask(RewardTask t) async {
    runningTask.value = t.key;
    try {
      if (t.key == 'notifications') {
        await _account.enablePush();
      } else {
        await _account.refreshUser();
        final u = _account.user.value;
        if (u != null && !u.emailVerified) {
          await _account.resendVerification(u.email);
          return toast('Check your inbox', 'Open the link we sent to ${u.email}, then tap Go again.');
        }
      }
      final why = await _account.claimCheckedTask(t.key, bonusAmount: t.bonus, source: t.title);
      why == null ? toast(t.title, '+${t.bonus} bonus') : toast("Not yet", why);
    } finally {
      runningTask.value = '';
    }
  }

  bool milestoneClaimed(ReadingMilestone m) => _account.taskCount('read_${m.minutes}') > 0;

  void claimReading(ReadingMilestone m) {
    final ok = _account.claimReading(m.minutes, bonusAmount: m.bonus, voucherAmount: m.vouchers);
    if (ok) {
      toast('Reading reward', '+${m.bonus} bonus${m.vouchers > 0 ? ' · +${m.vouchers} voucher' : ''}');
    } else {
      toast('Keep reading', '${m.minutes - readingMinutes.value} more minutes to go');
    }
  }
}
