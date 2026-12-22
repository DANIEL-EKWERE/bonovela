import '../models/author_models.dart';
import '../models/book_model.dart';
import '../models/chapter_model.dart';
import '../models/comment_model.dart';
import '../models/feed_section.dart';

enum RankType { bestsellers, risingStars, completed, hottestNew, readersChoice }

extension RankTypeLabel on RankType {
  String get label => switch (this) {
    RankType.bestsellers => 'Bestsellers',
    RankType.risingStars => 'Rising Stars',
    RankType.completed => 'Completed',
    RankType.hottestNew => 'Hottest New',
    RankType.readersChoice => "Readers' Choice",
  };
}

/// Everything the screens need for book content. Controllers only talk to
/// this interface: [ApiBookRepository] reads the backend, [MockBookRepository]
/// serves built-in sample data when no API_URL is set.
abstract class BookRepository {
  /// Sections of a Discover tab ('Hot', 'Free', 'New' or a genre tab).
  Future<List<FeedSection>> getDiscoverFeed(String tab);

  /// Readers' comments (reviews) on a book, newest first.
  Future<List<CommentModel>> getComments(String bookId);

  /// Posts a comment; null when it was saved, otherwise why not.
  Future<String?> postComment(String bookId, {required int stars, required String text});

  /// Likes or unlikes a comment.
  Future<void> likeComment(String commentId);

  /// The next page of a tab's endless list: books, and the offset after them
  /// (null when the list has ended).
  Future<(List<BookModel>, int?)> getDiscoverMore(String tab, int offset);

  /// Short Stories categories and their curated shelves.
  Future<List<ShortCollection>> getShortCollections();

  /// Full-length novels, optionally filtered by [genre].
  Future<List<BookModel>> getBooks({String? genre});

  /// Short stories, optionally filtered by [genre].
  Future<List<BookModel>> getShorts({String? genre});

  Future<BookModel?> getBook(String id);

  Future<List<BookModel>> getRanking(RankType type, {String? genre});

  Future<List<BookModel>> search(String query);

  /// Similar books for the detail page.
  Future<List<BookModel>> getRelated(BookModel book);

  /// Chapter list without content.
  Future<List<ChapterModel>> getChapters(String bookId);

  /// A single chapter with content. Locked chapters come back with empty
  /// content until unlocked.
  Future<ChapterModel> getChapter(String bookId, int number);

  /// An author's public profile (followers, bio, books); null if unknown.
  Future<AuthorProfile?> getAuthor(String name, {String authorId = ''});

  /// Spends coins to unlock a chapter. Returns the unlocked chapter, or null
  /// when the balance is too low.
  Future<ChapterModel?> unlockChapter(String bookId, int number);
}
