class ChapterModel {
  final String id;
  final String bookId;
  final int number;
  final String title;
  final String content;
  final bool isLocked;
  final int coinPrice;

  /// Published word count (the unlock price follows it).
  final int wordCount;

  /// A locked chapter whose length is outside Bonovela's price bands can't be bought.
  bool get forSale => !isLocked || coinPrice > 0;

  const ChapterModel({
    required this.id,
    required this.bookId,
    required this.number,
    required this.title,
    this.content = '',
    this.isLocked = false,
    this.coinPrice = 0,
    this.wordCount = 0,
  });

  ChapterModel copyWith({String? content, bool? isLocked}) => ChapterModel(
    id: id,
    bookId: bookId,
    number: number,
    title: title,
    content: content ?? this.content,
    isLocked: isLocked ?? this.isLocked,
    coinPrice: coinPrice,
    wordCount: wordCount,
  );

  factory ChapterModel.fromJson(Map<String, dynamic> j) => ChapterModel(
    id: j['id'].toString(),
    bookId: j['book_id'].toString(),
    number: (j['number'] as num?)?.toInt() ?? 0,
    title: j['title']?.toString() ?? '',
    content: j['content']?.toString() ?? '',
    isLocked: j['is_locked'] == true,
    coinPrice: (j['coin_price'] as num?)?.toInt() ?? 0,
    wordCount: (j['word_count'] as num?)?.toInt() ?? 0,
  );
}
