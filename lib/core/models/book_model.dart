class BookModel {
  final String id;
  final String title;
  final String author;

  /// The author's user id on the server ('' in sample data).
  final String authorId;
  final String synopsis;
  final String genre;
  final List<String> tags;
  final String coverUrl;
  final double rating;
  final int views;

  /// Readers who have sent this book a gift (book page only).
  final int supporters;
  final int chapterCount;
  final int wordCount;
  final bool isCompleted;
  final bool isShort;
  final int ageRating;
  final DateTime updatedAt;

  /// Public web page of the book (bonovela.com/book/[slug]), for sharing.
  final String shareUrl;

  const BookModel({
    required this.id,
    required this.title,
    required this.author,
    this.authorId = '',
    required this.synopsis,
    required this.genre,
    required this.tags,
    this.coverUrl = '',
    this.rating = 0,
    this.views = 0,
    this.supporters = 0,
    this.chapterCount = 0,
    this.wordCount = 0,
    this.isCompleted = false,
    this.isShort = false,
    this.ageRating = 16,
    required this.updatedAt,
    this.shareUrl = '',
  });

  /// The message readers share (Bonovela's wording) with the book's link.
  String get shareText =>
      "I've found my next favourite read!\n"
      'You should check out $title on Bonovela! Every chapter brings something exciting, and I can\'t wait to see '
      'what happens next—Come discover this amazing story with me!\n'
      '🔗 ${shareUrl.isNotEmpty ? shareUrl : 'https://bonovela.com/book/$id'}';

  /// First tag, or the genre when the book has no tags.
  String get primaryTag => tags.isNotEmpty ? tags.first : genre;

  /// Picks a placeholder cover palette while [coverUrl] is empty.
  int get coverSeed => id.codeUnits.fold(0, (a, b) => a + b);

  factory BookModel.fromJson(Map<String, dynamic> j) => BookModel(
    id: j['id'].toString(),
    title: j['title']?.toString() ?? '',
    author: j['author']?.toString() ?? '',
    authorId: j['author_id']?.toString() ?? '',
    synopsis: j['synopsis']?.toString() ?? '',
    genre: j['genre']?.toString() ?? '',
    tags: (j['tags'] as List? ?? []).map((e) => e.toString()).toList(),
    coverUrl: j['cover_url']?.toString() ?? '',
    rating: (j['rating'] as num?)?.toDouble() ?? 0,
    views: (j['views'] as num?)?.toInt() ?? 0,
    supporters: (j['supporters'] as num?)?.toInt() ?? 0,
    chapterCount: (j['chapter_count'] as num?)?.toInt() ?? 0,
    wordCount: (j['word_count'] as num?)?.toInt() ?? 0,
    isCompleted: j['is_completed'] == true,
    isShort: j['is_short'] == true,
    ageRating: (j['age_rating'] as num?)?.toInt() ?? 16,
    updatedAt: DateTime.tryParse(j['updated_at']?.toString() ?? '') ?? DateTime.now(),
    shareUrl: j['share_url']?.toString() ?? '',
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'author': author,
    'author_id': authorId,
    'synopsis': synopsis,
    'genre': genre,
    'tags': tags,
    'cover_url': coverUrl,
    'rating': rating,
    'views': views,
    'supporters': supporters,
    'chapter_count': chapterCount,
    'word_count': wordCount,
    'is_completed': isCompleted,
    'is_short': isShort,
    'age_rating': ageRating,
    'updated_at': updatedAt.toIso8601String(),
    'share_url': shareUrl,
  };
}
