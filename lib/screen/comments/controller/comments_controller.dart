import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../config/routes.dart';
import '../../../core/models/comment_model.dart';
import '../../../core/repository/book_repository.dart';
import '../../../core/services/account_service.dart';
import '../../../widgets/ui_kit.dart';

/// A book's comments (reviews) from Bonovela, and posting a new one.
class CommentsController extends GetxController {
  final _account = Get.find<AccountService>();
  final _repo = Get.find<BookRepository>();

  late final String bookId;
  final textController = TextEditingController();
  final RxInt stars = 5.obs;
  final RxSet<String> liked = <String>{}.obs;
  final RxList<CommentModel> comments = <CommentModel>[].obs;
  final RxBool isLoading = true.obs;
  final RxBool isPosting = false.obs;

  @override
  void onInit() {
    super.onInit();
    bookId = Get.arguments.toString();
    load();
  }

  @override
  void onClose() {
    textController.dispose();
    super.onClose();
  }

  Future<void> load() async {
    try {
      comments.assignAll(await _repo.getComments(bookId));
    } catch (_) {
      // Shown as an empty list; the reader can still post.
    } finally {
      isLoading.value = false;
    }
  }

  double get average {
    final list = comments;
    return list.isEmpty ? 0 : list.fold(0, (s, c) => s + c.stars) / list.length;
  }

  void toggleLike(CommentModel c) {
    liked.contains(c.id) ? liked.remove(c.id) : liked.add(c.id);
    _repo.likeComment(c.id);
  }

  Future<void> post() async {
    if (_account.user.value == null) {
      Get.toNamed(AppRoutes.login);
      return;
    }
    final text = textController.text.trim();
    if (text.isEmpty) return toast('Write something first');
    if (isPosting.value) return;
    isPosting.value = true;
    final error = await _repo.postComment(bookId, stars: stars.value, text: text);
    isPosting.value = false;
    if (error != null) return toast("Your comment wasn't posted", error);
    textController.clear();
    FocusManager.instance.primaryFocus?.unfocus();
    toast('Comment posted');
    await load();
  }
}
