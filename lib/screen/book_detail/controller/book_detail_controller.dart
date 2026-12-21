import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../config/local_storage.dart';
import '../../../config/routes.dart';
import '../../../core/models/book_model.dart';
import '../../../core/models/chapter_model.dart';
import '../../../core/models/comment_model.dart';
import '../../../core/models/wallet_models.dart';
import '../../../core/repository/book_repository.dart';
import '../../../core/services/account_service.dart';
import '../../../widgets/ui_kit.dart';

class BookDetailController extends GetxController {
  final _repo = Get.find<BookRepository>();
  final _storage = Get.find<LocalStorage>();
  final _account = Get.find<AccountService>();

  final String bookId;

  BookDetailController(this.bookId);

  final Rxn<BookModel> book = Rxn<BookModel>();
  final RxList<BookModel> related = <BookModel>[].obs;
  final RxList<ChapterModel> chapters = <ChapterModel>[].obs;
  final RxBool isLoading = true.obs;
  final RxBool synopsisExpanded = false.obs;

  /// Fades the app bar title in once the header scrolls away.
  final scrollController = ScrollController();
  final RxBool collapsed = false.obs;

  bool get onShelf => _storage.shelf.contains(bookId);

  /// Chapter the READ button opens.
  int get resumeChapter => _storage.progressFor(bookId)?.chapter ?? 1;
  bool get hasProgress => _storage.progressFor(bookId) != null;

  @override
  void onInit() {
    super.onInit();
    scrollController.addListener(() => collapsed.value = scrollController.offset > 160);
    load();
  }

  @override
  void onClose() {
    scrollController.dispose();
    super.onClose();
  }

  Future<void> load() async {
    isLoading.value = true;
    final b = await _repo.getBook(bookId);
    book.value = b;
    if (b != null) {
      final results = await Future.wait([_repo.getRelated(b), _repo.getChapters(bookId)]);
      related.assignAll(results[0] as List<BookModel>);
      chapters.assignAll(results[1] as List<ChapterModel>);
      loadComments();
    }
    isLoading.value = false;
  }

  void toggleShelf() {
    _storage.toggleShelf(bookId);
    toast(onShelf ? 'Added to library' : 'Removed from library', book.value?.title ?? '');
  }

  void read([int? chapter]) {
    Get.toNamed(AppRoutes.reader, arguments: {'bookId': bookId, 'chapter': chapter ?? resumeChapter});
  }

  // ── Author ────────────────────────────────────────────────────────────────
  bool get followingAuthor => _account.following.contains(book.value?.author);

  void toggleFollowAuthor() {
    final author = book.value?.author;
    if (author == null) return;
    _account.toggleFollow(author);
    toast(followingAuthor ? 'Following $author' : 'Unfollowed $author');
  }

  void openAuthor() => Get.toNamed(AppRoutes.authorProfile, arguments: book.value!.author);

  // ── Comments ──────────────────────────────────────────────────────────────
  final RxList<CommentModel> comments = <CommentModel>[].obs;

  Future<void> loadComments() async {
    try {
      comments.assignAll(await _repo.getComments(bookId));
    } catch (_) {}
  }

  /// Opens all comments; the list here refreshes when the reader comes back.
  Future<void> openComments() async {
    await Get.toNamed(AppRoutes.comments, arguments: bookId);
    loadComments();
  }

  // ── Support (gifting) ─────────────────────────────────────────────────────
  /// Mock count of readers who gifted, plus you once you do.
  int get supporters => 12 + (book.value?.coverSeed ?? 0) % 80 + (_account.transactions.any(_isMyGift) ? 1 : 0);

  bool _isMyGift(WalletTransaction t) => t.kind == TxKind.gift && t.bookId == bookId;

  /// Copies Bonovela's share message and the book's link, ready to paste.
  Future<void> share() async {
    final b = book.value;
    if (b == null) return;
    await Clipboard.setData(ClipboardData(text: b.shareText));
    toast('Link copied', 'Paste it to share ${b.title} with a friend.');
  }

  void report() => toast('Report sent', 'Thanks, we\'ll review this book.');
}
