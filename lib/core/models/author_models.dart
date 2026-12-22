import '../constants/app_constants.dart';
import 'book_model.dart';

enum ChapterStatus { draft, published, trash }

/// A story the signed-in author is writing.
class AuthorStory {
  final String id;
  String title;

  /// Index into AppColors.coverPalettes; -1 until a cover is chosen.
  int coverIndex;

  /// Photo picked from the device (copied into app storage). Takes
  /// precedence over [coverIndex] when set.
  String coverPath;
  String language;
  String audience; // 'female' | 'male' | ''
  String rating; // '4+' | '12+' | '16+' | '18+' | ''
  String novelType; // 'Original' | 'Fan-fiction' | 'Translation'
  String genre;
  List<String> tags;
  String synopsis;

  /// Story Length: short story or novel.
  bool isShort;

  /// Latest contract application: '' (none) or the server's status code.
  String applicationStatus;

  /// The application panel on the story card, from the server:
  /// "Applied:", "Application Closed:" (+ reason) or "Contract Sent to Your email".
  String applicationTitle;
  String applicationMessage;

  /// After a rejection the author can apply again from this time (24 hours).
  DateTime? reapplyAt;

  /// Pay-to-Read: first locked chapter once approved (null: every chapter free).
  int? paidFromChapter;
  bool canApplyPayToRead;

  /// Latest Pay-to-Read application: '' | pending | approved | rejected.
  String payToReadStatus;

  /// Contract application open: no deleting or changing the book meanwhile.
  bool underReview;

  /// Signed books and books under review can't be deleted.
  bool canDelete;

  /// Why the book can't be deleted or changed (from the server).
  String lockReason;
  bool completed;
  bool signed;
  final DateTime createdAt;
  DateTime updatedAt;

  /// Server id once synced ('' until then).
  String remoteId;

  /// Cover image on the server, shown when there's no local [coverPath].
  String coverUrl;

  /// Local cover already uploaded, so it isn't sent again.
  String uploadedCover;

  /// Reads, from the server.
  int views;

  /// Readers with the book in their library, and chapters behind
  /// Pay-to-Read (server).
  int subscribers;
  int lockedChapters;

  static const applicationLabels = {
    'pending': 'Applied',
    'revision': 'Needs revision',
    'se_approved': 'Applied',
    'contract_sent': 'Contract Approved',
    'author_signed': 'Contract Approved',
    'signed': 'Signed',
    'rejected': 'Rejected',
  };

  String get applicationLabel => applicationLabels[applicationStatus] ?? applicationStatus;

  /// No application yet, or the last one was turned down / sent back (a
  /// rejection only after its 24-hour wait).
  bool get mayApply =>
      applicationStatus.isEmpty ||
      applicationStatus == 'revision' ||
      (applicationStatus == 'rejected' && (reapplyAt == null || reapplyAt!.isBefore(DateTime.now())));

  AuthorStory({
    required this.id,
    this.title = '',
    this.coverIndex = -1,
    this.coverPath = '',
    this.language = 'English',
    this.audience = '',
    this.rating = '',
    this.novelType = 'Original',
    this.genre = '',
    List<String>? tags,
    this.synopsis = '',
    this.isShort = false,
    this.applicationStatus = '',
    this.applicationTitle = '',
    this.applicationMessage = '',
    this.reapplyAt,
    this.paidFromChapter,
    this.canApplyPayToRead = false,
    this.payToReadStatus = '',
    this.underReview = false,
    this.canDelete = true,
    this.lockReason = '',
    this.completed = false,
    this.signed = false,
    required this.createdAt,
    required this.updatedAt,
    this.remoteId = '',
    this.coverUrl = '',
    this.uploadedCover = '',
    this.views = 0,
    this.subscribers = 0,
    this.lockedChapters = 0,
  }) : tags = tags ?? [];

  String get displayTitle => title.isEmpty ? 'Unnamed' : title;

  static int wordCount(String text) => text.trim().isEmpty ? 0 : text.trim().split(RegExp(r'\s+')).length;

  bool get hasCover => coverPath.isNotEmpty || coverIndex >= 0;

  /// Step 1 of Novel Information.
  bool get hasBasics => title.trim().isNotEmpty && hasCover && audience.isNotEmpty && rating.isNotEmpty;

  /// Step 2 of Novel Information.
  bool get hasDetails => genre.isNotEmpty && tags.isNotEmpty && synopsisOk;

  bool get synopsisOk {
    final w = wordCount(synopsis);
    return w >= AppConstants.synopsisMinWords && w <= AppConstants.synopsisMaxWords;
  }

  /// Ready to publish chapters.
  bool get isInfoComplete => hasBasics && hasDetails;

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'coverIndex': coverIndex,
    'coverPath': coverPath,
    'language': language,
    'audience': audience,
    'rating': rating,
    'novelType': novelType,
    'genre': genre,
    'tags': tags,
    'synopsis': synopsis,
    'isShort': isShort,
    'applicationStatus': applicationStatus,
    'applicationTitle': applicationTitle,
    'applicationMessage': applicationMessage,
    'reapplyAt': reapplyAt?.toIso8601String(),
    'remoteId': remoteId,
    'coverUrl': coverUrl,
    'uploadedCover': uploadedCover,
    'views': views,
    'subscribers': subscribers,
    'lockedChapters': lockedChapters,
    'completed': completed,
    'signed': signed,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory AuthorStory.fromJson(Map j) => AuthorStory(
    id: j['id'].toString(),
    title: j['title']?.toString() ?? '',
    coverIndex: (j['coverIndex'] as num?)?.toInt() ?? -1,
    coverPath: j['coverPath']?.toString() ?? '',
    language: j['language']?.toString() ?? 'English',
    audience: j['audience']?.toString() ?? '',
    rating: j['rating']?.toString() ?? '',
    novelType: j['novelType']?.toString() ?? 'Original',
    genre: j['genre']?.toString() ?? '',
    tags: (j['tags'] as List? ?? []).map((e) => e.toString()).toList(),
    synopsis: j['synopsis']?.toString() ?? '',
    isShort: j['isShort'] == true,
    // Older builds stored the label.
    applicationStatus: j['applicationStatus'] == 'Pending review'
        ? 'pending'
        : j['applicationStatus']?.toString() ?? '',
    applicationTitle: j['applicationTitle']?.toString() ?? '',
    applicationMessage: j['applicationMessage']?.toString() ?? '',
    reapplyAt: DateTime.tryParse(j['reapplyAt']?.toString() ?? ''),
    remoteId: j['remoteId']?.toString() ?? '',
    coverUrl: j['coverUrl']?.toString() ?? '',
    uploadedCover: j['uploadedCover']?.toString() ?? '',
    views: (j['views'] as num?)?.toInt() ?? 0,
    subscribers: (j['subscribers'] as num?)?.toInt() ?? 0,
    lockedChapters: (j['lockedChapters'] as num?)?.toInt() ?? 0,
    completed: j['completed'] == true,
    signed: j['signed'] == true,
    createdAt: DateTime.tryParse(j['createdAt']?.toString() ?? '') ?? DateTime.now(),
    updatedAt: DateTime.tryParse(j['updatedAt']?.toString() ?? '') ?? DateTime.now(),
  );
}

class AuthorChapter {
  final String id;
  final String storyId;
  int number;
  String title;
  String content;
  ChapterStatus status;

  /// Status before moving to trash, so Restore puts it back.
  ChapterStatus previousStatus;
  String note;
  DateTime updatedAt;
  DateTime? publishedAt;

  /// Server id once synced ('' until then).
  String remoteId;

  /// Signed book, published chapter: a change not live yet. '' none,
  /// 'draft' saved but not sent, 'pending' waiting for the editor.
  String editStatus;
  String editTitle;
  String editContent;
  String editNote;

  AuthorChapter({
    required this.id,
    required this.storyId,
    required this.number,
    this.title = '',
    this.content = '',
    this.status = ChapterStatus.draft,
    this.previousStatus = ChapterStatus.draft,
    this.note = '',
    required this.updatedAt,
    this.publishedAt,
    this.remoteId = '',
    this.editStatus = '',
    this.editTitle = '',
    this.editContent = '',
    this.editNote = '',
  });

  int get words => AuthorStory.wordCount(content);

  /// Why a chapter of [words] can't be saved (over the maximum) or published
  /// (outside the range), or null. Same rule as the backend.
  static String? lengthError(int words, {bool publishing = true}) {
    const lo = AppConstants.chapterMinWords, hi = AppConstants.chapterMaxWords;
    if (words > hi || (publishing && words < lo)) {
      return 'Chapters must be ${_n(lo)}–${_n(hi)} words. This one has ${_n(words)}.';
    }
    return null;
  }

  static String _n(int v) => v.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');

  String get label => number.toString().padLeft(3, '0');

  Map<String, dynamic> toJson() => {
    'id': id,
    'storyId': storyId,
    'number': number,
    'title': title,
    'content': content,
    'status': status.name,
    'previousStatus': previousStatus.name,
    'note': note,
    'updatedAt': updatedAt.toIso8601String(),
    'publishedAt': publishedAt?.toIso8601String(),
    'remoteId': remoteId,
    'editStatus': editStatus,
    'editTitle': editTitle,
    'editContent': editContent,
    'editNote': editNote,
  };

  factory AuthorChapter.fromJson(Map j) => AuthorChapter(
    id: j['id'].toString(),
    storyId: j['storyId'].toString(),
    number: (j['number'] as num?)?.toInt() ?? 1,
    title: j['title']?.toString() ?? '',
    content: j['content']?.toString() ?? '',
    status: ChapterStatus.values.firstWhere((s) => s.name == j['status'], orElse: () => ChapterStatus.draft),
    previousStatus: ChapterStatus.values.firstWhere(
      (s) => s.name == j['previousStatus'],
      orElse: () => ChapterStatus.draft,
    ),
    note: j['note']?.toString() ?? '',
    updatedAt: DateTime.tryParse(j['updatedAt']?.toString() ?? '') ?? DateTime.now(),
    publishedAt: DateTime.tryParse(j['publishedAt']?.toString() ?? ''),
    remoteId: j['remoteId']?.toString() ?? '',
    editStatus: j['editStatus']?.toString() ?? '',
    editTitle: j['editTitle']?.toString() ?? '',
    editContent: j['editContent']?.toString() ?? '',
    editNote: j['editNote']?.toString() ?? '',
  );
}

/// A reader comment on one of the author's stories.
class AuthorComment {
  final String id;
  final String storyId;
  final String chapterTitle;
  final String user;
  final int stars;
  final String text;
  final DateTime date;
  final int likes;
  final List<String> replies;

  AuthorComment({
    required this.id,
    required this.storyId,
    this.chapterTitle = '',
    required this.user,
    required this.stars,
    required this.text,
    required this.date,
    this.likes = 0,
    List<String>? replies,
  }) : replies = replies ?? [];
}

/// An author's public page: real follower count, bio and live books.
class AuthorProfile {
  final String id;
  final String name;
  final String about;
  final int followers;
  final bool isFollowing;
  final List<BookModel> books;

  const AuthorProfile({
    required this.id,
    required this.name,
    this.about = '',
    this.followers = 0,
    this.isFollowing = false,
    this.books = const [],
  });

  int get reads => books.fold(0, (s, b) => s + b.views);

  factory AuthorProfile.fromJson(Map j) => AuthorProfile(
    id: j['id'].toString(),
    name: j['name']?.toString() ?? '',
    about: j['about']?.toString() ?? '',
    followers: (j['followers'] as num?)?.toInt() ?? 0,
    isFollowing: j['is_following'] == true,
    books: [for (final b in (j['books'] as List? ?? []).cast<Map>()) BookModel.fromJson(Map<String, dynamic>.from(b))],
  );
}
