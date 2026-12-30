import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../config/local_storage.dart';
import '../../../config/routes.dart';
import '../../../core/models/book_model.dart';
import '../../../core/repository/book_repository.dart';
import '../../../core/services/account_service.dart';
import '../../../core/services/ads_service.dart';
import '../../../core/services/firebase_service.dart';
import '../../ads/open_ad_screen.dart';

class MainController extends GetxController {
  final _storage = Get.find<LocalStorage>();
  final _repo = Get.find<BookRepository>();

  /// Bottom tabs: 0 Library · 1 Discover · 2 Short · 3 Profile.
  /// With Drama back, Profile becomes 4 again.
  static const libraryTab = 0;
  static const profileTab = 3;

  final RxInt currentIndex = 1.obs;

  /// Book behind the "Continue reading" bar.
  final Rxn<BookModel> lastRead = Rxn<BookModel>();
  final RxInt lastChapter = 1.obs;
  final RxBool continueDismissed = false.obs;

  @override
  void onInit() {
    super.onInit();
    final tab = (Get.arguments as Map?)?['tab'];
    if (tab is int) currentIndex.value = tab;
    _loadLastRead();
    ever(_storage.history, (_) => _loadLastRead());
  }

  AppLifecycleListener? _lifecycle;
  bool _popupOpen = false;

  @override
  void onReady() {
    super.onReady();
    _maybeShowPopupAd();
    // A push notification that launched the app opens what it points at.
    if (Get.isRegistered<FirebaseService>()) Get.find<FirebaseService>().openPending();
    // Coming back to the app is another chance for today's pop-up.
    _lifecycle = AppLifecycleListener(
      onResume: () {
        // Coins or a membership bought on bonovela.com show up when the reader comes back.
        Get.find<AccountService>().syncAccount();
        _maybeShowPopupAd();
      },
    );
  }

  @override
  void onClose() {
    _lifecycle?.dispose();
    super.onClose();
  }

  /// Marketing's pop-up ad: up to 3 times a day per reader until it expires,
  /// an hour apart, only over the home screen.
  Future<void> _maybeShowPopupAd() async {
    if (_popupOpen) return;
    final ad = await Get.find<AdsService>().nextPopup();
    if (ad == null || Get.currentRoute != AppRoutes.main || _popupOpen) return;
    _popupOpen = true;
    await showPopupAd(ad);
    _popupOpen = false;
  }

  int get unread => Get.find<AccountService>().unreadCount;

  void changeTab(int index) => currentIndex.value = index;

  Future<void> _loadLastRead() async {
    final progress = _storage.history.firstOrNull;
    if (progress == null) {
      lastRead.value = null;
      return;
    }
    lastChapter.value = progress.chapter;
    if (lastRead.value?.id != progress.bookId) {
      lastRead.value = await _repo.getBook(progress.bookId);
    }
  }

  void continueReading() {
    final book = lastRead.value;
    if (book == null) return;
    Get.toNamed(AppRoutes.reader, arguments: {'bookId': book.id, 'chapter': lastChapter.value});
  }

  void dismissContinue() => continueDismissed.value = true;
}
