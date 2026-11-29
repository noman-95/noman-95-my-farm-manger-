import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Set this to false to hide ads without changing main.dart.
const bool adsEnabled = true;

/// Google's official test banner ID. Replace only when configuring live ads.
const String _bannerAdUnitId = 'ca-app-pub-3940256099942544/6300978111';

class AdsBanner extends StatefulWidget {
  const AdsBanner({super.key});

  @override
  State<AdsBanner> createState() => _AdsBannerState();
}

class _AdsBannerState extends State<AdsBanner> {
  BannerAd? _bannerAd;
  bool _isLoaded = false;
  bool _initializing = false;

  @override
  void initState() {
    super.initState();
    if (adsEnabled) {
      _initializeAndLoad();
    }
  }

  Future<void> _initializeAndLoad() async {
    if (_initializing) return;
    _initializing = true;

    try {
      await MobileAds.instance.initialize();
      if (!mounted) return;

      final ad = BannerAd(
        adUnitId: _bannerAdUnitId,
        size: AdSize.banner,
        request: const AdRequest(),
        listener: BannerAdListener(
          onAdLoaded: (Ad ad) {
            if (!mounted) {
              ad.dispose();
              return;
            }
            setState(() => _isLoaded = true);
          },
          onAdFailedToLoad: (Ad ad, LoadAdError error) {
            debugPrint('Banner ad failed to load: $error');
            ad.dispose();
            if (mounted) {
              setState(() {
                _bannerAd = null;
                _isLoaded = false;
              });
            }
          },
        ),
      );

      _bannerAd = ad;
      await ad.load();
    } catch (error) {
      debugPrint('Ads initialization error: $error');
    }
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!adsEnabled || !_isLoaded || _bannerAd == null) {
      return const SizedBox.shrink();
    }

    return Container(
      alignment: Alignment.center,
      width: double.infinity,
      height: _bannerAd!.size.height.toDouble(),
      margin: const EdgeInsets.only(top: 12, bottom: 8),
      child: AdWidget(ad: _bannerAd!),
    );
  }
}
