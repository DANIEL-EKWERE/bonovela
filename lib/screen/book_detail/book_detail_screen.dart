import 'dart:ui' show ImageFilter;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/constants/app_colors.dart';
import '../../core/models/book_model.dart';
import '../../core/utils/formatters.dart';
import '../../widgets/book_cover.dart';
import '../../widgets/book_tiles.dart';
import '../../widgets/comment_tile.dart';
import '../../widgets/common.dart';
import '../tip/tip_sheet.dart';
import 'controller/book_detail_controller.dart';
import 'widgets/chapter_list_sheet.dart';
import '../../core/constants/app_icons.dart';

class BookDetailScreen extends GetView<BookDetailController> {
  final String bookId;

  const BookDetailScreen({super.key, required this.bookId});

  @override
  String? get tag => bookId;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final book = controller.book.value;
      if (controller.isLoading.value && book == null) {
        return const Scaffold(body: LoadingView());
      }
      if (book == null) {
        return Scaffold(
          appBar: AppBar(),
          body: const EmptyState(icon: AppIcons.searchOff, message: 'This book is no longer available.'),
        );
      }
      final palette = AppColors.coverPalettes[book.coverSeed % AppColors.coverPalettes.length];
      return Scaffold(
        backgroundColor: AppColors.surface,
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          backgroundColor: controller.collapsed.value ? Colors.white : Colors.transparent,
          foregroundColor: controller.collapsed.value ? AppColors.textPrimary : Colors.white,
          centerTitle: false,
          title: controller.collapsed.value
              ? Text(book.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 15))
              : null,
          actions: [
            IconButton(onPressed: controller.report, icon: const Icon(AppIcons.flag)),
            IconButton(onPressed: controller.share, icon: const Icon(AppIcons.share)),
          ],
        ),
        body: ListView(
          controller: controller.scrollController,
          padding: EdgeInsets.zero,
          children: [
            _Header(book: book, palette: palette),
            Transform.translate(
              offset: const Offset(0, -16),
              child: Container(
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                ),
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                child: Column(
                  children: [
                    _StatsCard(book: book, bookId: bookId),
                    _SynopsisCard(book: book, bookId: bookId),
                    _SupportCard(bookId: bookId),
                    _CommentsCard(bookId: bookId),
                    _PreviewCard(book: book, bookId: bookId),
                    if (controller.related.isNotEmpty) _RelatedCard(books: controller.related),
                  ],
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: _BottomBar(bookId: bookId),
      );
    });
  }
}

/// Bonovela's light purple for the book page strips (views/author, chapters).
const _lightPurple = Color(0xFFEFE3FA);

class _Card extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const _Card({required this.child, this.padding = const EdgeInsets.all(14)});

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    margin: const EdgeInsets.only(bottom: 10),
    padding: padding,
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
    child: child,
  );
}

class _Header extends StatelessWidget {
  final BookModel book;
  final List<Color> palette;

  const _Header({required this.book, required this.palette});

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top + kToolbarHeight;
    // A purple reflection of the book's own cover (like the website).
    return Stack(
      children: [
        Positioned.fill(
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF3E1F5C), AppColors.plum, Color(0xFF8F4FC4)],
              ),
            ),
          ),
        ),
        if (book.coverUrl.isNotEmpty)
          Positioned.fill(
            child: ClipRect(
              child: ImageFiltered(
                imageFilter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                child: ColorFiltered(
                  // Keeps the cover's light and shade, recoloured purple.
                  colorFilter: const ColorFilter.mode(AppColors.primary, BlendMode.color),
                  child: CachedNetworkImage(
                    imageUrl: book.coverUrl,
                    fit: BoxFit.cover,
                    errorWidget: (_, _, _) => const SizedBox.shrink(),
                  ),
                ),
              ),
            ),
          ),
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.plum.withValues(alpha: .45),
                  AppColors.plum.withValues(alpha: .25),
                  AppColors.plum.withValues(alpha: .55),
                ],
              ),
            ),
          ),
        ),
        Container(
          padding: EdgeInsets.fromLTRB(16, top, 16, 32),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BookCover(book: book, width: 110),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      book.title,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(book.author, style: const TextStyle(color: Colors.white70, fontSize: 13)),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        _HeaderTag('${book.ageRating}+'),
                        _HeaderTag(book.isCompleted ? 'Completed' : 'Ongoing'),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '${Fmt.compact(book.wordCount)} Words',
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Small see-through pill on the purple header (18+, Ongoing).
class _HeaderTag extends StatelessWidget {
  final String label;

  const _HeaderTag(this.label);

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .18),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: Colors.white38),
    ),
    child: Text(
      label,
      style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
    ),
  );
}

/// Light purple strip: views on the left, about the author on the right.
class _StatsCard extends GetView<BookDetailController> {
  final BookModel book;
  final String bookId;

  const _StatsCard({required this.book, required this.bookId});

  @override
  String? get tag => bookId;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: _lightPurple, borderRadius: BorderRadius.circular(12)),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(Fmt.compact(book.views), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                const Text('Views', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              ],
            ),
            VerticalDivider(width: 28, color: AppColors.primary.withValues(alpha: .25)),
            Expanded(
              child: InkWell(
                onTap: controller.openAuthor,
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: AppColors.plum,
                      child: Text(
                        book.author.isEmpty ? '?' : book.author[0],
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'About the Author',
                            style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                          ),
                          Text(
                            book.author,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          Obx(() {
                            final a = controller.author.value;
                            if (a == null) return const SizedBox.shrink();
                            final count = a.books.length;
                            return Text(
                              '$count ${count == 1 ? 'Story' : 'Stories'} | ${Fmt.compact(controller.authorFollowers)} Followers',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                            );
                          }),
                        ],
                      ),
                    ),
                    Obx(
                      () => controller.followingAuthor
                          ? TextButton(
                              onPressed: controller.toggleFollowAuthor,
                              style: TextButton.styleFrom(
                                foregroundColor: AppColors.textSecondary,
                                visualDensity: VisualDensity.compact,
                              ),
                              child: const Text('Following', style: TextStyle(fontSize: 12)),
                            )
                          : GradientButton(
                              label: 'Follow',
                              height: 28,
                              fontSize: 12,
                              onTap: controller.toggleFollowAuthor,
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SynopsisCard extends GetView<BookDetailController> {
  final BookModel book;
  final String bookId;

  @override
  String? get tag => bookId;

  const _SynopsisCard({required this.book, required this.bookId});

  @override
  Widget build(BuildContext context) {
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => controller.synopsisExpanded.toggle(),
            child: Obx(
              () => Text(
                book.synopsis,
                maxLines: controller.synopsisExpanded.value ? null : 3,
                overflow: controller.synopsisExpanded.value ? null : TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 14, height: 1.5),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              for (final t in [book.genre, ...book.tags]) TagChip(t),
            ],
          ),
          const SizedBox(height: 14),
          InkWell(
            onTap: () => showChapterList(context, controller),
            borderRadius: BorderRadius.circular(10),
            child: Ink(
              padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
              decoration: BoxDecoration(color: _lightPurple, borderRadius: BorderRadius.circular(10)),
              child: Row(
                children: [
                  Text(
                    '${book.chapterCount} Chapters',
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                  ),
                  const Spacer(),
                  Text(
                    book.isCompleted ? 'Completed' : 'Updated ${Fmt.ago(book.updatedAt)}',
                    style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                  ),
                  const Icon(AppIcons.chevronRight, color: AppColors.textHint),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SupportCard extends GetView<BookDetailController> {
  final String bookId;

  const _SupportCard({required this.bookId});

  @override
  String? get tag => bookId;

  @override
  Widget build(BuildContext context) {
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Gift', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(AppIcons.redeem, color: AppColors.primary, size: 20),
              const SizedBox(width: 6),
              Expanded(
                child: Obx(
                  () => Text(switch (controller.supporters) {
                    0 => 'Be the first to send this book a gift',
                    1 => '1 reader sent a gift to this book',
                    final n => '${Fmt.compact(n)} readers sent gifts to this book',
                  }, style: const TextStyle(fontSize: 14)),
                ),
              ),
              GradientButton(label: 'Gift', height: 32, fontSize: 13, onTap: () => showTipSheet(context, bookId)),
            ],
          ),
        ],
      ),
    );
  }
}

class _CommentsCard extends GetView<BookDetailController> {
  final String bookId;

  const _CommentsCard({required this.bookId});

  @override
  String? get tag => bookId;

  @override
  Widget build(BuildContext context) {
    return _Card(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Obx(() {
        final list = controller.comments;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: controller.openComments,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text('Comments', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                    ),
                    Text(
                      '${list.length} Reviews',
                      style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                    ),
                    const Icon(AppIcons.chevronRight, color: AppColors.textHint),
                  ],
                ),
              ),
            ),
            for (final c in list.take(3)) CommentTile(comment: c),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: GestureDetector(
                onTap: controller.openComments,
                child: Container(
                  height: 40,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(20)),
                  child: const Row(
                    children: [
                      Expanded(
                        child: Text('What do you think?', style: TextStyle(color: AppColors.textHint)),
                      ),
                      Icon(AppIcons.send, color: AppColors.textHint, size: 18),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}

class _RelatedCard extends StatelessWidget {
  final List<BookModel> books;

  const _RelatedCard({required this.books});

  @override
  Widget build(BuildContext context) {
    return _Card(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 14),
            child: Text('You might like', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: BookGridTile.rowHeight(92),
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              itemCount: books.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (_, i) => BookGridTile(book: books[i], width: 92, subtitle: ''),
            ),
          ),
        ],
      ),
    );
  }
}

/// Opening lines of chapter 1, so readers can sample before committing.
class _PreviewCard extends GetView<BookDetailController> {
  final BookModel book;
  final String bookId;

  @override
  String? get tag => bookId;

  const _PreviewCard({required this.book, required this.bookId});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final preview = controller.preview.value;
      // Nothing to show until the real Chapter 1 has loaded.
      if (preview.isEmpty) return const SizedBox.shrink();
      return _Card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Chapter 1', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            const SizedBox(height: 10),
            ShaderMask(
              shaderCallback: (r) => const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.black, Colors.transparent],
                stops: [0.6, 1],
              ).createShader(r),
              blendMode: BlendMode.dstIn,
              child: Text(preview, style: const TextStyle(fontSize: 15, height: 1.6)),
            ),
            Center(
              child: TextButton.icon(
                onPressed: () => controller.read(1),
                icon: const Icon(AppIcons.readMore, color: AppColors.primary),
                label: const Text('Read more', style: TextStyle(color: AppColors.primary)),
              ),
            ),
          ],
        ),
      );
    });
  }
}

class _BottomBar extends GetView<BookDetailController> {
  final String bookId;

  @override
  String? get tag => bookId;

  const _BottomBar({required this.bookId});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
          child: Row(
            children: [
              Obx(
                () => _BarIcon(
                  icon: controller.onShelf ? AppIcons.libraryAdded : AppIcons.libraryAdd,
                  label: controller.onShelf ? 'In Library' : 'Library',
                  active: controller.onShelf,
                  onTap: controller.toggleShelf,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Obx(
                  () => GradientButton(
                    label: controller.hasProgress ? 'CONTINUE · CH ${controller.resumeChapter}' : 'READ',
                    onTap: controller.chapters.isEmpty ? null : () => controller.read(),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _BarIcon(icon: AppIcons.list, label: 'Chapters', onTap: () => showChapterList(context, controller)),
            ],
          ),
        ),
      ),
    );
  }
}

class _BarIcon extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool active;

  const _BarIcon({required this.icon, required this.label, required this.onTap, this.active = false});

  @override
  Widget build(BuildContext context) {
    return InkResponse(
      onTap: onTap,
      child: SizedBox(
        width: 60,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: active ? AppColors.primary : AppColors.textPrimary),
            Text(label, style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }
}
