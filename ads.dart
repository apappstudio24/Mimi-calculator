import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Google's public TEST banner ad unit. Replace it with your real AdMob
/// banner ad unit id before you publish the app on the Play Store.
const String kBannerAdUnitId = 'ca-app-pub-3940256099942544/6300978111';

/// Becomes true when the ads are allowed and ready to load.
final ValueNotifier<bool> adsReady = ValueNotifier<bool>(false);

/// Asks for ad consent when the law requires it (Google UMP) and then
/// starts the ads. Never throws, and never blocks the app from opening.
Future<void> initAds() async {
  try {
    final Completer<void> done = Completer<void>();
    void finish() {
      if (!done.isCompleted) done.complete();
    }

    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      () {
        ConsentForm.loadAndShowConsentFormIfRequired((FormError? error) {
          finish();
        });
      },
      (FormError error) {
        finish();
      },
    );
    await done.future.timeout(const Duration(seconds: 20), onTimeout: () {});
    if (await ConsentInformation.instance.canRequestAds()) {
      await MobileAds.instance.initialize();
      adsReady.value = true;
    }
  } catch (e) {
    debugPrint('Ads could not start: $e');
  }
}
