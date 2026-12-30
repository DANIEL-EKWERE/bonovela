import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../config/routes.dart';
import '../../../core/api/api_client.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/services/account_service.dart';
import '../../../widgets/ui_kit.dart';

/// Profile › Settings › Delete account.
class DeleteAccountController extends GetxController {
  final _account = Get.find<AccountService>();

  final secret = TextEditingController();
  final reason = TextEditingController();
  final RxBool understood = false.obs;
  final RxBool busy = false.obs;
  final RxnString error = RxnString();
  final RxBool obscure = true.obs;

  String get email => _account.user.value?.email ?? '';

  /// Public page with the same steps (the link listed on Google Play).
  String get helpUrl =>
      '${AppConstants.apiUrl.isEmpty ? 'https://bonovela.com' : AppConstants.apiUrl}/account/delete/';

  void openHelp() =>
      launchUrl(Uri.parse(helpUrl), mode: LaunchMode.externalApplication);

  Future<void> submit() async {
    if (busy.value) return;
    if (secret.text.trim().isEmpty) {
      error.value =
          'Enter your password, or type DELETE if you sign in with Google, Apple or Facebook.';
      return;
    }
    if (!understood.value) {
      error.value = 'Tick the box to confirm you understand.';
      return;
    }
    error.value = null;
    busy.value = true;
    try {
      final status = await _account.deleteAccount(
        secret.text.trim(),
        reason: reason.text.trim(),
      );
      Get.until((r) => r.settings.name == AppRoutes.main);
      if (status == 'review') {
        Get.defaultDialog(
          title: 'Account switched off',
          middleText:
              'Your account has a contract or money still owed to you, so our team will finish deleting it within '
              '30 days after settling it.',
          textConfirm: 'OK',
          confirmTextColor: Colors.white,
          onConfirm: Get.back,
        );
      } else {
        toast(
          'Account deleted',
          'Your account and personal data have been deleted.',
        );
      }
    } on ApiException catch (e) {
      error.value = e.code == 'confirm'
          ? 'This account signs in with Google, Apple or Facebook. Type DELETE to confirm.'
          : e.message;
    } catch (_) {
      error.value =
          'Could not reach Bonovela. Check your connection and try again.';
    } finally {
      busy.value = false;
    }
  }

  @override
  void onClose() {
    secret.dispose();
    reason.dispose();
    super.onClose();
  }
}
