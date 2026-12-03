import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/models/author_models.dart';
import '../../../core/services/author_service.dart';
import '../../../widgets/ui_kit.dart';

class ChapterEditorController extends GetxController {
  final _author = Get.find<AuthorService>();

  late final AuthorStory story;
  late final AuthorChapter chapter;

  final titleController = TextEditingController();
  final bodyController = TextEditingController();
  final noteController = TextEditingController();

  final RxString body = ''.obs;
  final RxBool hasNote = false.obs;
  final RxBool autoPublish = false.obs;
  final RxBool isReleasing = false.obs;

  int get words => AuthorStory.wordCount(body.value);

  /// Null when the chapter can be released.
  String? get lengthError => AuthorChapter.lengthError(words);

  /// Drafts may be short, but nothing over the maximum is kept; a published
  /// chapter must stay in range.
  String? get saveError => AuthorChapter.lengthError(words, publishing: isPublished);
  bool get isPublished => chapter.status == ChapterStatus.published;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map;
    story = _author.story(args['storyId'] as String)!;
    final id = args['chapterId'] as String?;
    chapter = (id == null ? null : _author.chapter(id)) ?? _author.newChapter(story.id);
    // A signed chapter's change that isn't live yet is continued, not lost.
    final unsent = chapter.editStatus.isNotEmpty;
    titleController.text = unsent ? chapter.editTitle : chapter.title;
    bodyController.text = body.value = unsent ? chapter.editContent : chapter.content;
    noteController.text = unsent ? chapter.editNote : chapter.note;
    hasNote.value = noteController.text.isNotEmpty;
  }

  @override
  void onClose() {
    titleController.dispose();
    bodyController.dispose();
    noteController.dispose();
    super.onClose();
  }

  void _apply() {
    chapter
      ..title = titleController.text.trim()
      ..content = bodyController.text
      ..note = hasNote.value ? noteController.text.trim() : '';
  }

  bool get _isEmpty => titleController.text.trim().isEmpty && bodyController.text.trim().isEmpty;

  /// Back arrow: keep the work as a draft (or update the published chapter).
  void saveAndExit() {
    if (!_isEmpty) {
      final error = saveError;
      if (error != null) return toast("Can't save this chapter", error);
      final lock = _author.chapterLock(chapter);
      if (lock.isNotEmpty) {
        Get.back();
        return toast("Can't change this chapter", lock);
      }
      if (_author.editNeedsReview(chapter)) {
        // Leaving keeps the change unsent; only Release sends it to the editor.
        final saved = _author.submitChapterEdit(
          chapter,
          titleController.text.trim(),
          bodyController.text,
          hasNote.value ? noteController.text.trim() : '',
        );
        Get.back();
        if (saved) toast('Edit saved, not sent', 'Press Release when you want your editor to review it.');
        return;
      }
      _apply();
      _author.saveChapter(chapter);
      toast(isPublished ? 'Chapter updated' : 'Saved to drafts');
    }
    Get.back();
  }

  Future<void> release() async {
    if (words == 0) return toast('Write something first');
    final error = lengthError;
    if (error != null) return toast("Can't release yet", error);
    if (_author.editNeedsReview(chapter)) {
      final sent = _author.submitChapterEdit(
        chapter,
        titleController.text.trim(),
        bodyController.text,
        hasNote.value ? noteController.text.trim() : '',
        send: true,
      );
      Get.back(); // release sheet
      Get.back(); // editor
      return sent
          ? toast('Sent to your editor', 'Your edit goes live once your editor approves it.')
          : toast('Nothing changed', 'This chapter is already live as it is.');
    }
    isReleasing.value = true;
    await Future.delayed(const Duration(milliseconds: 600));
    _apply();
    _author.publishChapter(chapter);
    isReleasing.value = false;
    Get.back(); // release sheet
    Get.back(); // editor
    toast(autoPublish.value ? 'Scheduled' : 'Chapter released 🎉', 'Chapter ${chapter.label} of ${story.displayTitle}');
  }
}
