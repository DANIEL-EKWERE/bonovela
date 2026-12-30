import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/constants/app_colors.dart';
import '../../widgets/ui_kit.dart';
import 'controller/delete_account_controller.dart';

class DeleteAccountScreen extends GetView<DeleteAccountController> {
  const DeleteAccountScreen({super.key});

  static const _deleted = [
    'Your profile: name, pen name, email, photo and bio',
    'Library, reading history, saved dramas and progress',
    'Comments, reviews, inbox messages and rewards history',
    'Stories you wrote that were never signed',
    'Unused coins, bonus and vouchers (not refundable)',
  ];

  @override
  Widget build(BuildContext context) {
    Widget bullet(String text) => Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('•  ', style: TextStyle(color: AppColors.textSecondary)),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: AppColors.textSecondary,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );

    return SubPage(
      title: 'Delete account',
      background: Colors.white,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          const Text(
            'This permanently deletes your Bonovela account',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            controller.email,
            style: const TextStyle(color: AppColors.textHint),
          ),
          const SizedBox(height: 18),
          const Text(
            'What gets deleted',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          for (final t in _deleted) bullet(t),
          const SizedBox(height: 10),
          const Text(
            'What we keep',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          bullet(
            'Purchase, earnings and tax records, as the law requires, no longer linked to your name.',
          ),
          bullet(
            'Signed authors and anyone with earnings still owed: your account is switched off now and our team '
            'finishes the deletion within 30 days.',
          ),
          GestureDetector(
            onTap: controller.openHelp,
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 6),
              child: Text(
                'More about account deletion',
                style: TextStyle(color: AppColors.primary),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Obx(
            () => TextField(
              controller: controller.secret,
              obscureText: controller.obscure.value,
              autocorrect: false,
              enableSuggestions: false,
              decoration: InputDecoration(
                labelText: 'Password',
                helperText:
                    'Signed in with Google, Apple or Facebook? Type DELETE.',
                helperMaxLines: 2,
                suffixIcon: IconButton(
                  onPressed: controller.obscure.toggle,
                  icon: Icon(
                    controller.obscure.value
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: controller.reason,
            maxLines: 2,
            maxLength: 500,
            decoration: const InputDecoration(
              labelText: 'Why are you leaving? (optional)',
            ),
          ),
          Obx(
            () => CheckboxListTile(
              value: controller.understood.value,
              onChanged: (v) => controller.understood.value = v ?? false,
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              activeColor: AppColors.error,
              title: const Text(
                'I understand this can\'t be undone.',
                style: TextStyle(fontSize: 14),
              ),
            ),
          ),
          Obx(
            () => controller.error.value == null
                ? const SizedBox.shrink()
                : Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Text(
                      controller.error.value!,
                      style: const TextStyle(color: AppColors.error),
                    ),
                  ),
          ),
          Obx(
            () => SizedBox(
              height: 48,
              child: FilledButton(
                onPressed: controller.busy.value ? null : controller.submit,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.error,
                  shape: const StadiumBorder(),
                ),
                child: controller.busy.value
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Delete my account',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
