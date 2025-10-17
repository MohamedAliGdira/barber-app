package com.barber.barber

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugins.googlemobileads.GoogleMobileAdsPlugin

class MainActivity : FlutterActivity(){

    private var listTileFactory: ListTileNativeAdFactory? = null
    private var fullScreenFactory: FullScreenNativeAdFactory? = null
    private var mangaAdFactory: MangaAdFactory? = null
    private var bannerAdFactory: BannerAdFactory? = null
    private var sliderAdFactory: SliderAdFactory? = null
    private var elementsFactory: ElementsFactory? = null


    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // Initialize and register native ad factories
        listTileFactory = ListTileNativeAdFactory(this).also {
            GoogleMobileAdsPlugin.registerNativeAdFactory(flutterEngine, "listTile", it)
        }
        fullScreenFactory = FullScreenNativeAdFactory(this).also {
            GoogleMobileAdsPlugin.registerNativeAdFactory(flutterEngine, "fullscreen", it)
        }
        mangaAdFactory = MangaAdFactory(this).also {
            GoogleMobileAdsPlugin.registerNativeAdFactory(flutterEngine, "mangaAd", it)
        }
        bannerAdFactory = BannerAdFactory(this).also {
            GoogleMobileAdsPlugin.registerNativeAdFactory(flutterEngine, "bannerAd", it)
        }
        sliderAdFactory = SliderAdFactory(this).also {
            GoogleMobileAdsPlugin.registerNativeAdFactory(flutterEngine, "sliderAd", it)
        }

        elementsFactory = ElementsFactory(this).also {
            GoogleMobileAdsPlugin.registerNativeAdFactory(flutterEngine, "elementAd", it)
        }
    }
}
