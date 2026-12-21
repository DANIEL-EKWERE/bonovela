import 'dart:async';
import 'dart:ui' show ImageFilter;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/services/ads_service.dart';
import '../../widgets/designed_banner.dart';

/// Full-screen open-screen ad shown after the splash: Skip countdown in the
/// corner, Read Now (a book) or View More at the bottom. It fades in and stays
/// [_seconds] seconds, counted from when the picture is on screen.
/// Arguments: {'ad': AdBanner, 'next': route}.
class OpenAdScreen extends StatefulWidget {
  const OpenAdScreen({super.key});

  @override
  State<OpenAdScreen> createState() => _OpenAdScreenState();
}

class _OpenAdScreenState extends State<OpenAdScreen> {
  static const _seconds = 5;
  late final AdBanner ad = (Get.arguments as Map)['ad'] as AdBanner;
  late final String next = (Get.arguments as Map)['next'] as String;
  int left = _seconds;
  Timer? _timer;
  bool _left = false;
  bool _shown = false;

  @override
  void initState() {
    super.initState();
    Get.find<AdsService>().markSeen(ad);
    if (ad.designed) {
      _start();
    } else {
      // Count from when the picture is visible; never wait more than 2s for it.
      Timer(const Duration(seconds: 2), _start);
    }
  }

  void _start() {
    if (_timer != null || _left || !mounted) return;
    setState(() => _shown = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (left <= 1) return _continue();
      setState(() => left--);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _continue({bool viewMore = false}) {
    if (_left) return;
    _left = true;
    _timer?.cancel();
    Get.offAllNamed(next);
    if (viewMore) Get.find<AdsService>().open(ad);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (ad.designed)
            DesignedBanner(ad: ad, onTap: () => _continue(viewMore: true))
          else
            CachedNetworkImage(
              imageUrl: ad.imageUrl,
              fit: BoxFit.cover,
              fadeInDuration: const Duration(milliseconds: 450),
              placeholder: (_, _) => const ColoredBox(color: Colors.black),
              imageBuilder: (_, image) {
                WidgetsBinding.instance.addPostFrameCallback((_) => _start());
                return _FittedArtwork(image: image, onTap: () => _continue(viewMore: true));
              },
              errorWidget: (_, _, _) => const SizedBox.shrink(),
            ),
          SafeArea(
            child: Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: GestureDetector(
                  onTap: _continue,
                  child: AnimatedOpacity(
                    opacity: _shown ? 1 : 0,
                    duration: const Duration(milliseconds: 300),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(20)),
                      child: Text('Skip $left', style: const TextStyle(color: Colors.white, fontSize: 13)),
                    ),
                  ),
                ),
              ),
            ),
          ),
          // A designed opening screen has its own button.
          if (!ad.designed)
            SafeArea(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 56),
                  child: AnimatedSlide(
                    offset: _shown ? Offset.zero : const Offset(0, .3),
                    duration: const Duration(milliseconds: 400),
                    curve: Curves.easeOut,
                    child: AnimatedOpacity(
                      opacity: _shown ? 1 : 0,
                      duration: const Duration(milliseconds: 400),
                      child: ad.target == 'story'
                          ? _ReadNow(onTap: () => _continue(viewMore: true))
                          : _ViewMore(onTap: () => _continue(viewMore: true)),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// The whole artwork across the screen width from the top (never cropped
/// or zoomed), fading into the dark lower area where the button sits; a
/// blurred, dimmed copy fills anything the artwork doesn't cover.
class _FittedArtwork extends StatelessWidget {
  final ImageProvider image;
  final VoidCallback onTap;

  const _FittedArtwork({required this.image, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Stack(
      fit: StackFit.expand,
      children: [
        ImageFiltered(
          imageFilter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
          child: Image(image: image, fit: BoxFit.cover, color: Colors.black54, colorBlendMode: BlendMode.darken),
        ),
        Align(
          alignment: Alignment.topCenter,
          child: ShaderMask(
            // Soft bottom edge so the artwork melts into the background.
            shaderCallback: (r) => const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.white, Colors.white, Colors.transparent],
              stops: [0, .88, 1],
            ).createShader(r),
            blendMode: BlendMode.dstIn,
            child: Image(image: image, fit: BoxFit.fitWidth, width: double.infinity, alignment: Alignment.topCenter),
          ),
        ),
      ],
    ),
  );
}

/// Orange "Read Now" pill for book promotions.
class _ReadNow extends StatelessWidget {
  final VoidCallback onTap;

  const _ReadNow({required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 64, vertical: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        gradient: const LinearGradient(colors: [Color(0xFFFFA726), Color(0xFFFF7A00)]),
        boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 12, offset: Offset(0, 4))],
      ),
      child: const Text(
        'Read Now',
        style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700),
      ),
    ),
  );
}

/// White-outlined pill with a pink-to-orange border, as on the ad designs.
class _ViewMore extends StatelessWidget {
  final VoidCallback onTap;

  const _ViewMore({required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: const LinearGradient(colors: [Color(0xFFA352EA), Color(0xFFFF9A3C)]),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 44, vertical: 12),
        decoration: BoxDecoration(color: Colors.black.withValues(alpha: .35), borderRadius: BorderRadius.circular(28)),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'VIEW MORE',
              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600),
            ),
            SizedBox(width: 10),
            Icon(Icons.chevron_right, color: Color(0xFFFF9A3C)),
          ],
        ),
      ),
    ),
  );
}

/// Pop-up ad over the home screen: picture, line of text, View More, ×.
Future<void> showPopupAd(AdBanner ad) {
  final ads = Get.find<AdsService>()..markPopupShown(ad);
  return Get.dialog(
    Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (ad.designed)
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: AspectRatio(
                aspectRatio: 3 / 4,
                child: DesignedBanner(
                  ad: ad,
                  onTap: () {
                    Get.back();
                    ads.open(ad);
                  },
                ),
              ),
            )
          else
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  CachedNetworkImage(imageUrl: ad.imageUrl, fit: BoxFit.cover, width: double.infinity),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(16, 40, 16, 20),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Colors.black87],
                      ),
                    ),
                    child: Column(
                      children: [
                        if ((ad.subtitle.isNotEmpty ? ad.subtitle : ad.title).isNotEmpty)
                          Text(
                            ad.subtitle.isNotEmpty ? ad.subtitle : ad.title,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
                          ),
                        const SizedBox(height: 14),
                        _ViewMore(
                          onTap: () {
                            Get.back();
                            ads.open(ad);
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 18),
          GestureDetector(
            onTap: Get.back,
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 1.5),
              ),
              child: const Icon(Icons.close, color: Colors.white, size: 22),
            ),
          ),
        ],
      ),
    ),
    barrierColor: Colors.black54,
  );
}
