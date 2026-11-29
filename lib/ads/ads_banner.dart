
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

// Testing ke liye Ads filhal OFF hain.
const bool enableAds = false;

class AdsBanner extends StatefulWidget {
  const AdsBanner({super.key});

  @override
  State<AdsBanner> createState() => _AdsBannerState();
}

class _AdsBannerState extends State<AdsBanner> {
  BannerAd? _banner;
  bool _loaded = false;

  static const String _adUnitId =
      'ca-app-pub-3940256099942544/9214589741';

  @override
  void initState() {
    super.initState();

    if (enableAds) {
      _loadAd();
    }
  }

  Future<void> _loadAd() async {
    try {
      await MobileAds.instance.initialize();

      if (!mounted) return;

      final ad = BannerAd(
        adUnitId: _adUnitId,
        size: AdSize.banner,
        request: const AdRequest(),
        listener: BannerAdListener(
          onAdLoaded: (ad) {
            if (!mounted) {
              ad.dispose();
              return;
            }

            setState(() => _loaded = true);
          },
          onAdFailedToLoad: (ad, error) {
            debugPrint('Banner error: $error');
            ad.dispose();

            if (mounted) {
              setState(() {
                _banner = null;
                _loaded = false;
              });
            }
          },
        ),
      );

      _banner = ad;
      await ad.load();
    } catch (e) {
      debugPrint('Ads initialization error: $e');
    }
  }

  @override
  void dispose() {
    _banner?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!enableAds || !_loaded || _banner == null) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Center(
        child: SizedBox(
          width: _banner!.size.width.toDouble(),
          height: _banner!.size.height.toDouble(),
          child: AdWidget(ad: _banner!),
        ),
      ),
    );
  }
}
