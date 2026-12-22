import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../config/local_storage.dart';
import '../../../config/routes.dart';
import '../../../core/models/author_models.dart';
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

  /// The real author (followers, stories) and the opening of Chapter 1.
  final Rxn<AuthorProfile> author = Rxn<AuthorProfile>();
  final RxString preview = ''.obs;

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
    _giftedBefore = _account.transactions.any(_isMyGift);
    if (b != null) {
      final results = await Future.wait([_repo.getRelated(b), _repo.getChapters(bookId)]);
      related.assignAll(results[0] as List<BookModel>);
      chapters.assignAll(results[1] as List<ChapterModel>);
      loadComments();
      _loadAuthor(b);
      _loadPreview();
    }
    isLoading.value = false;
  }

  Future<void> _loadAuthor(BookModel b) async {
    try {
      final a = await _repo.getAuthor(b.author, authorId: b.authorId);
      author.value = a;
      // Keep the follow button in step with the server.
      if (a != null && a.isFollowing && !_account.isFollowing(b.author)) _account.following.add(b.author);
    } catch (_) {}
  }

  /// First paragraphs of Chapter 1 (always free) for the preview card.
  Future<void> _loadPreview() async {
    try {
      final ch = await _repo.getChapter(bookId, 1);
      preview.value = ch.content.trim().split(RegExp(r'\n\s*\n')).take(4).join('\n\n');
    } catch (_) {}
  }

  /// Server count, counting this reader's follow tap before the next refresh.
  int get authorFollowers {
    final a = author.value;
    if (a == null) return 0;
    final now = followingAuthor;
    return a.followers + (now && !a.isFollowing ? 1 : 0) - (!now && a.isFollowing ? 1 : 0);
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
  /// Readers who gifted this book (from Bonovela), plus you if you send
  /// your first gift while the page is open.
  int get supporters =>
      (book.value?.supporters ?? 0) + (!_giftedBefore && _account.transactions.any(_isMyGift) ? 1 : 0);

  bool _giftedBefore = false;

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
