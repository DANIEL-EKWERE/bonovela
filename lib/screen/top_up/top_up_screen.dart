import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../widgets/common.dart';
import '../../widgets/ui_kit.dart';
import 'controller/top_up_controller.dart';
import 'models/coin_package.dart';

class TopUpScreen extends GetView<TopUpController> {
  const TopUpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SubPage(
      title: 'Top Up',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          WhiteCard(
            child: Obx(
              () => Row(
                children: [
                  const Text('Balance', style: TextStyle(color: AppColors.textSecondary)),
                  const Spacer(),
                  const CurrencyIcon('coins'),
                  const SizedBox(width: 4),
                  Text('${controller.coins.value}', style: const TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(width: 16),
                  const CurrencyIcon('bonus'),
                  const SizedBox(width: 4),
                  Text('${controller.bonus.value}', style: const TextStyle(fontWeight: FontWeight.w700)),
                ],
              ),
            ),
          ),
          const Text('Choose a package', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          const SizedBox(height: 12),
          Obx(
            () => GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 0.82,
              children: [for (final p in controller.packages) _PackageTile(package: p)],
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            '• Coins unlock paid chapters of novels and never expire; bonus coins are included in the total.\n'
            '• First purchase offers can be used once per account.\n'
            '• Every top-up also earns 3 vouchers.\n'
            '• Payment is made through Google Play or the App Store in your local currency.\n'
            '• Short Stories are read with the Short Story Membership, not coins.',
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.7),
          ),
        ],
      ),
      bottom: Obx(() {
        final p = controller.selected.value;
        return GradientButton(
          label: p == null ? 'Choose a package' : 'Buy ${Fmt.thousands(p.total)} coins · ${p.price}',
          loading: controller.isPaying.value,
          onTap: p == null ? null : controller.pay,
        );
      }),
    );
  }
}

class _PackageTile extends GetView<TopUpController> {
  final CoinPackage package;

  const _PackageTile({required this.package});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final selected = controller.selected.value?.id == package.id;
      return GestureDetector(
        onTap: () => controller.selected.value = package,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              decoration: BoxDecoration(
                color: selected ? AppColors.blush : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: selected ? AppColors.primary : Colors.transparent, width: 1.5),
              ),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CurrencyIcon('coins', size: 26),
                    const SizedBox(height: 4),
                    Text(
                      Fmt.thousands(package.coins),
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                    ),
                    if (package.bonus > 0)
                      Text(
                        '+${Fmt.thousands(package.bonus)} bonus',
                        style: const TextStyle(fontSize: 11, color: AppColors.primary),
                      ),
                    const SizedBox(height: 6),
                    Text(package.price, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                  ],
                ),
              ),
            ),
            if (package.tag != null)
              Positioned(
                top: -7,
                left: 6,
                right: 6,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(6)),
                  child: Text(
                    package.tag!,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
          ],
        ),
      );
    });
  }
}
