import 'package:get/get.dart';

import '../../../core/models/user_model.dart';
import '../../../core/services/account_service.dart';
import '../../../widgets/author_policy_sheet.dart';
import '../../../widgets/ui_kit.dart';

/// Author Center shell: intro for readers, five-tab dashboard for authors.
class AuthorCenterController extends GetxController {
  final _account = Get.find<AccountService>();

  /// 0 Story · 1 Writer Benefits · 2 Comment · 3 Income. My profile (with
  /// Update Calendar and Withdrawal History) opens from Story.
  final RxInt tab = 0.obs;

  Rxn<UserModel> get user => _account.user;
  bool get isAuthor => _account.user.value?.isAuthor ?? false;

  void changeTab(int i) => tab.value = i;

  Future<void> becomeAuthor() async {
    if (!await showAuthorPolicySheet()) return;
    try {
      await _account.becomeAuthor();
      toast('Welcome, author ✍️', 'Tap + to start your first story.');
    } catch (_) {
      toast("Couldn't reach Bonovela", 'Check your connection and try again.');
    }
  }
}
