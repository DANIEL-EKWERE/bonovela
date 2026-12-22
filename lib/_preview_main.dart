// TEMPORARY: preview entry for screenshots. Delete after use.
import 'package:get/get.dart';

import 'config/routes.dart';
import 'core/services/account_service.dart';
import 'main.dart' as app;
import 'screen/tip/controller/tip_controller.dart';
import 'screen/tip/tip_sheet.dart';

Future<void> main() async {
  await app.main();
  final q = Uri.base.queryParameters;
  // Wait until the splash has moved on, so it can't cover our screen.
  while (Get.currentRoute == AppRoutes.splash || Get.currentRoute == AppRoutes.openAd || Get.currentRoute.isEmpty || Get.currentRoute == '/') {
    await Future.delayed(const Duration(milliseconds: 300));
  }
  Get.find<AccountService>().completeOnboarding('female');
  await Get.find<AccountService>().signInWithPassword('reader@bonovela.app', 'bonovela1');
  await Future.delayed(const Duration(seconds: 2));
  final go = q['go'] ?? 'book';
  switch (go) {
    case 'book':
    case 'gift':
      Get.offAllNamed(AppRoutes.bookDetail, arguments: '1');
      if (go == 'gift') {
        await Future.delayed(const Duration(seconds: 3));
        showTipSheet(Get.context!, '1');
        await Future.delayed(const Duration(seconds: 1));
        Get.find<TipController>(tag: '1').selectGift(int.tryParse(q['pick'] ?? '') ?? 0);
      }
    case 'author':
      Get.offAllNamed(AppRoutes.authorProfile, arguments: 'Ivy Laurent');
    case 'rewards':
      Get.offAllNamed(AppRoutes.rewards);
    case 'signup':
      Get.offAllNamed(AppRoutes.signUp, arguments: 'new@friend.com');
  }
}
