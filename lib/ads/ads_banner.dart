import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Turn banner ads on/off without changing main.dart.
const bool enableAds = true;

/// Google's official Android TEST banner ad unit ID.
/// Do not use this test ID for a published production app.
const String _testBannerAdUnitId =
    'ca-app-pub-3940256099942544/6300978111';

/// Shared initialization future prevents multiple SDK initialization calls.
Future<InitializationStatus>? _adsInitialization;

Future<void> initializeFarmAds() async {
  _adsInitialization ??= MobileAds.instance.initialize();
  await _adsInitialization;
}

class AdsBanner extends StatefulWidget {
  const AdsBanner({super.key});

  @override
  State<AdsBanner> createState() => _AdsBannerState();
}

class _AdsBannerState extends State<AdsBanner> {
  BannerAd? _banner;
  bool _isLoading = enableAds;
  bool _isLoaded = false;

  @override
  void initState() {
    super.initState();
    if (enableAds) {
      _loadBanner();
    }
  }

  Future<void> _loadBanner() async {
    try {
      await initializeFarmAds();
      if (!mounted) return;

      final banner = BannerAd(
        adUnitId: _testBannerAdUnitId,
        size: AdSize.banner,
        request: const AdRequest(),
        listener: BannerAdListener(
          onAdLoaded: (ad) {
            if (!mounted) {
              ad.dispose();
              return;
            }
            setState(() {
              _banner = ad as BannerAd;
              _isLoaded = true;
              _isLoading = false;
            });
          },
          onAdFailedToLoad: (ad, error) {
            debugPrint('AdMob test banner failed to load: $error');
            ad.dispose();
            if (!mounted) return;
            setState(() {
              _banner = null;
              _isLoaded = false;
              _isLoading = false;
            });
          },
        ),
      );

      _banner = banner;
      await banner.load();
    } catch (error, stackTrace) {
      debugPrint('AdMob banner initialization error: $error');
      debugPrintStack(stackTrace: stackTrace);
      if (!mounted) return;
      setState(() {
        _banner = null;
        _isLoaded = false;
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _banner?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!enableAds) return const SizedBox.shrink();

    if (_isLoaded && _banner != null) {
      return SafeArea(
        top: false,
        child: SizedBox(
          width: _banner!.size.width.toDouble(),
          height: _banner!.size.height.toDouble(),
          child: Center(child: AdWidget(ad: _banner!)),
        ),
      );
    }

    if (_isLoading) {
      return const SizedBox(
        height: 50,
        child: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              SizedBox(width: 10),
              Text('Loading ad...'),
            ],
          ),
        ),
      );
    }

    return const SizedBox.shrink();
  }
}
