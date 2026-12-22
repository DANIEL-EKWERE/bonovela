import 'package:get/get.dart';

import '../api/api_client.dart';
import '../models/author_models.dart';
import '../models/book_model.dart';
import '../models/chapter_model.dart';
import '../models/comment_model.dart';
import '../models/feed_section.dart';
import '../services/account_service.dart';
import 'book_repository.dart';

/// [BookRepository] backed by the Bonovela API.
class ApiBookRepository implements BookRepository {
  final ApiClient _api;

  ApiBookRepository(this._api);

  /// List endpoints are paginated 20 per page; screens get up to this many.
  static const _maxPages = 5;

  static const _rankKeys = {
    RankType.bestsellers: 'bestsellers',
    RankType.risingStars: 'rising_stars',
    RankType.completed: 'completed',
    RankType.hottestNew: 'hottest_new',
    RankType.readersChoice: 'readers_choice',
  };

  List<BookModel> _books(Iterable<Map<String, dynamic>> rows) {
    // Follow needs the author's id; the app knows authors by name.
    final account = Get.isRegistered<AccountService>() ? Get.find<AccountService>() : null;
    for (final r in rows) {
      account?.rememberAuthor(r['author']?.toString() ?? '', r['author_id']?.toString() ?? '');
    }
    return rows.map(BookModel.fromJson).toList();
  }

  Future<List<BookModel>> _list(Map<String, String> query) async {
    final out = <BookModel>[];
    for (var page = 1; page <= _maxPages; page++) {
      final data = await _api.get('books/', {...query, 'page': '$page'});
      out.addAll(_books(ApiClient.rows(data)));
      if (data is! Map || data['next'] == null) break;
    }
    return out;
  }

  @override
  Future<List<FeedSection>> getDiscoverFeed(String tab) async {
    final data = await _api.get('books/discover/', {'tab': tab}) as List;
    return data.map((e) => FeedSection.fromJson(Map<String, dynamic>.from(e))).toList();
  }

  @override
  Future<List<CommentModel>> getComments(String bookId) async {
    final data = await _api.get('books/$bookId/reviews/');
    final rows = data is Map ? (data['results'] as List? ?? []) : (data as List);
    return rows.map((e) => CommentModel.fromApi(Map<String, dynamic>.from(e as Map))).toList();
  }

  @override
  Future<String?> postComment(String bookId, {required int stars, required String text}) async {
    try {
      await _api.post('books/$bookId/reviews/', {'stars': stars, 'text': text});
      return null;
    } on ApiException catch (e) {
      return e.status == 401 ? 'Sign in to comment.' : e.message;
    } catch (_) {
      return "Couldn't reach Bonovela. Check your connection.";
    }
  }

  @override
  Future<void> likeComment(String commentId) async {
    try {
      await _api.post('reviews/$commentId/like/');
    } catch (_) {}
  }

  @override
  Future<(List<BookModel>, int?)> getDiscoverMore(String tab, int offset) async {
    final data = Map<String, dynamic>.from(await _api.get('books/discover/more/', {'tab': tab, 'offset': '$offset'}));
    final books = (data['books'] as List? ?? []).map((e) => BookModel.fromJson(Map<String, dynamic>.from(e))).toList();
    return (books, (data['next_offset'] as num?)?.toInt());
  }

  @override
  Future<List<ShortCollection>> getShortCollections() async {
    final data = await _api.get('shorts/collections/') as List;
    return data
        .map((e) => ShortCollection.fromJson(Map<String, dynamic>.from(e)))
        .where((c) => c.sections.isNotEmpty)
        .toList();
  }

  @override
  Future<List<BookModel>> getBooks({String? genre}) => _list({'short': '0', 'genre': genre ?? ''});

  @override
  Future<List<BookModel>> getShorts({String? genre}) => _list({'short': '1', 'genre': genre ?? ''});

  @override
  Future<AuthorProfile?> getAuthor(String name, {String authorId = ''}) async {
    final account = Get.isRegistered<AccountService>() ? Get.find<AccountService>() : null;
    final id = authorId.isNotEmpty ? authorId : account?.authorIdOf(name);
    if (id == null || id.isEmpty) return null;
    final a = AuthorProfile.fromJson(await _api.get('authors/$id/') as Map);
    account?.rememberAuthor(a.name, a.id);
    return a;
  }

  @override
  Future<BookModel?> getBook(String id) async {
    try {
      final j = Map<String, dynamic>.from(await _api.get('books/$id/'));
      _books([j]);
      return BookModel.fromJson(j);
    } on ApiException catch (e) {
      if (e.status == 404) return null;
      rethrow;
    }
  }

  @override
  Future<List<BookModel>> getRanking(RankType type, {String? genre}) async =>
      _books(ApiClient.rows(await _api.get('books/rankings/', {'type': _rankKeys[type]!, 'genre': genre ?? ''})));

  @override
  Future<List<BookModel>> search(String query) async => query.trim().isEmpty ? [] : _list({'q': query.trim()});

  @override
  Future<List<BookModel>> getRelated(BookModel book) async =>
      _books(ApiClient.rows(await _api.get('books/${book.id}/related/')));

  @override
  Future<List<ChapterModel>> getChapters(String bookId) async =>
      ApiClient.rows(await _api.get('books/$bookId/chapters/')).map(ChapterModel.fromJson).toList();

  @override
  Future<ChapterModel> getChapter(String bookId, int number) async =>
      ChapterModel.fromJson(Map<String, dynamic>.from(await _api.get('books/$bookId/chapters/$number/')));

  @override
  Future<ChapterModel?> unlockChapter(String bookId, int number) async {
    try {
      final chapter = ChapterModel.fromJson(
        Map<String, dynamic>.from(await _api.post('books/$bookId/chapters/$number/unlock/')),
      );
      if (Get.isRegistered<AccountService>()) Get.find<AccountService>().syncAccount(); // new balance
      return chapter;
    } on ApiException catch (e) {
      // 402: not enough coins; 401: not signed in to the backend yet.
      if (e.status == 402 || e.status == 401) return null;
      rethrow;
    }
  }
}
