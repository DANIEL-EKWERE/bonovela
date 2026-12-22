import 'package:get/get.dart';

import '../../../core/models/author_models.dart';
import '../../../core/models/book_model.dart';
import '../../../core/repository/book_repository.dart';
import '../../../core/services/account_service.dart';
import '../../../widgets/ui_kit.dart';

class AuthorProfileController extends GetxController {
  final _account = Get.find<AccountService>();
  final _repo = Get.find<BookRepository>();

  final String author;

  AuthorProfileController(this.author);

  /// The author's real page from Bonovela (null until loaded).
  final Rxn<AuthorProfile> profile = Rxn<AuthorProfile>();
  final RxBool isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    isLoading.value = true;
    try {
      final p = await _repo.getAuthor(author);
      profile.value = p;
      if (p != null && p.isFollowing && !isFollowing) _account.following.add(author);
    } catch (_) {
      toast("Couldn't reach Bonovela", 'Check your connection and try again.');
    }
    isLoading.value = false;
  }

  List<BookModel> get books => profile.value?.books ?? const [];
  String get bio => profile.value?.about ?? '';
  int get reads => profile.value?.reads ?? 0;

  bool get isFollowing => _account.following.contains(author);

  /// Server count, counting this reader's follow tap before the next refresh.
  int get followers {
    final p = profile.value;
    if (p == null) return 0;
    return p.followers + (isFollowing && !p.isFollowing ? 1 : 0) - (!isFollowing && p.isFollowing ? 1 : 0);
  }

  void toggleFollow() {
    if (!_account.isLoggedIn) return toast('Sign in first', 'Sign in to follow authors.');
    _account.toggleFollow(author);
  }

  void report() => toast('Report sent', 'Thanks, our team will review $author\'s profile.');

  void block() {
    if (isFollowing) _account.toggleFollow(author);
    Get.back();
    toast('$author blocked', 'You won\'t see notifications from this author.');
  }
}
