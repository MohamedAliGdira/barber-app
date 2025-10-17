package com.barber.barber

import android.content.Context
import android.view.LayoutInflater
import android.view.View
import android.widget.Button
import android.widget.ImageView
import android.widget.RatingBar
import android.widget.TextView
import com.google.android.gms.ads.nativead.MediaView
import com.google.android.gms.ads.nativead.NativeAd
import com.google.android.gms.ads.nativead.NativeAdView
import io.flutter.plugins.googlemobileads.GoogleMobileAdsPlugin.NativeAdFactory

class ListTileNativeAdFactory(private val context: Context) : NativeAdFactory {
    override fun createNativeAd(
        nativeAd: NativeAd,
        customOptions: MutableMap<String, Any>?
    ): NativeAdView {
        // Inflate native ad layout
        val adView = LayoutInflater.from(context).inflate(R.layout.native_ad, null) as NativeAdView

        // Bind the native ad to the view
        populateNativeAdView(nativeAd, adView)

        return adView
    }

    private fun populateNativeAdView(nativeAd: NativeAd, adView: NativeAdView) {
        // Get references to views
        val adTagView = adView.findViewById<TextView>(R.id.ad_tag)
        val headlineView = adView.findViewById<TextView>(R.id.ad_headline)
        val bodyView = adView.findViewById<TextView>(R.id.ad_body)
        val iconView = adView.findViewById<ImageView>(R.id.ad_icon)
        val mediaView = adView.findViewById<MediaView>(R.id.ad_media)
        val storeView = adView.findViewById<TextView>(R.id.ad_store)
        val ratingBar = adView.findViewById<RatingBar>(R.id.ad_rating)
        val ctaButton = adView.findViewById<Button>(R.id.btn_native_ad_action)

        // ✅ Correctly set MediaView
        adView.mediaView = mediaView

        // Assign values
        adTagView.text = "Ad"
        headlineView.text = nativeAd.headline
        bodyView.text = nativeAd.body

        if (nativeAd.icon != null) {
            iconView.setImageDrawable(nativeAd.icon?.drawable)
        } else {
            iconView.visibility = View.GONE
        }

        // ✅ No need to manually assign images to `MediaView`
        storeView.text = "Google Play"

        // Set rating if available
        if (nativeAd.starRating != null) {
            ratingBar.rating = nativeAd.starRating!!.toFloat()
            ratingBar.visibility = View.VISIBLE
        } else {
            ratingBar.visibility = View.GONE
        }

        // Set CTA button text
        ctaButton.text = nativeAd.callToAction
        ctaButton.visibility = if (nativeAd.callToAction != null) View.VISIBLE else View.GONE

        // ✅ Set views in adView correctly
        adView.headlineView = headlineView
        adView.bodyView = bodyView
        adView.iconView = iconView
        adView.storeView = storeView
        adView.starRatingView = ratingBar
        adView.callToActionView = ctaButton

        // ✅ Remove `imageView` since `MediaView` is used instead

        // Set the native ad
        adView.setNativeAd(nativeAd)
    }
}

class FullScreenNativeAdFactory(private val context: Context) : NativeAdFactory {
    override fun createNativeAd(
        nativeAd: NativeAd,
        customOptions: MutableMap<String, Any>?
    ): NativeAdView {
        // Inflate native ad layout
        val adView = LayoutInflater.from(context).inflate(R.layout.native_ad_full_screen, null) as NativeAdView

        // Bind the native ad to the view
        populateNativeAdView(nativeAd, adView)

        return adView
    }

    private fun populateNativeAdView(nativeAd: NativeAd, adView: NativeAdView) {
        // Find views based on XML
        val adBadge = adView.findViewById<TextView>(R.id.ad_badge)
        val headlineView = adView.findViewById<TextView>(R.id.ad_headline)
        val bodyView = adView.findViewById<TextView>(R.id.ad_body)
        val iconView = adView.findViewById<ImageView>(R.id.ad_app_icon)
        val mediaView = adView.findViewById<MediaView>(R.id.ad_media)
        val ctaButton = adView.findViewById<Button>(R.id.ad_call_to_action)

        // Set native ad views
        adView.mediaView = mediaView
        adView.headlineView = headlineView
        adView.bodyView = bodyView
        adView.iconView = iconView
        adView.callToActionView = ctaButton

        // Fill the data
        adBadge.text = "Ad"
        headlineView.text = nativeAd.headline ?: ""
        bodyView.text = nativeAd.body ?: ""

        // Handle icon
        nativeAd.icon?.let {
            iconView.setImageDrawable(it.drawable)
            iconView.visibility = View.VISIBLE
        } ?: run {
            iconView.visibility = View.GONE
        }

        // Call to action button
        if (nativeAd.callToAction != null) {
            ctaButton.text = nativeAd.callToAction
            ctaButton.visibility = View.VISIBLE
        } else {
            ctaButton.visibility = View.GONE
        }

        // Set native ad object
        adView.setNativeAd(nativeAd)
    }
}


class MangaAdFactory(private val context: Context) : NativeAdFactory {
    override fun createNativeAd(
        nativeAd: NativeAd,
        customOptions: MutableMap<String, Any>?
    ): NativeAdView {
        // Inflate the manga ad layout
        val nativeAdView = LayoutInflater.from(context)
            .inflate(R.layout.manga_ad, null) as NativeAdView

        // Bind the native ad to the view
        populateMangaAdView(nativeAd, nativeAdView)

        return nativeAdView
    }

    private fun populateMangaAdView(nativeAd: NativeAd, adView: NativeAdView) {
        // Get references to views
        val attributionViewSmall = adView.findViewById<TextView>(R.id.tv_list_tile_native_ad_attribution_small)
        val attributionViewLarge = adView.findViewById<TextView>(R.id.tv_list_tile_native_ad_attribution_large)
        val iconView = adView.findViewById<ImageView>(R.id.iv_list_tile_native_ad_icon)
        val headlineView = adView.findViewById<TextView>(R.id.tv_list_tile_native_ad_headline)
        val bodyView = adView.findViewById<TextView>(R.id.tv_list_tile_native_ad_body)
        val mediaView = adView.findViewById<MediaView>(R.id.d)

        // Set attribution and icon
        if (nativeAd.icon != null) {
            attributionViewSmall.visibility = View.VISIBLE
            attributionViewLarge.visibility = View.INVISIBLE
            iconView.setImageDrawable(nativeAd.icon?.drawable)
        } else {
            attributionViewSmall.visibility = View.INVISIBLE
            attributionViewLarge.visibility = View.VISIBLE
        }

        // Set headline and body
        headlineView.text = nativeAd.headline
        bodyView.text = nativeAd.body
        bodyView.visibility = if (nativeAd.body?.isNotEmpty() == true) View.VISIBLE else View.INVISIBLE

        // Assign media view
        adView.mediaView = mediaView

        // Set the native ad views
        adView.headlineView = headlineView
        adView.bodyView = bodyView
        adView.iconView = iconView
        adView.mediaView = mediaView

        // Set the native ad
        adView.setNativeAd(nativeAd)
    }
}

class BannerAdFactory(private val context: Context) : NativeAdFactory {
    override fun createNativeAd(
        nativeAd: NativeAd,
        customOptions: MutableMap<String, Any>?
    ): NativeAdView {
        // Inflate the manga ad layout
        val nativeAdView = LayoutInflater.from(context)
            .inflate(R.layout.native_banner, null) as NativeAdView

        // Bind the native ad to the view
        populateMangaAdView(nativeAd, nativeAdView)

        return nativeAdView
    }

    private fun populateMangaAdView(nativeAd: NativeAd, adView: NativeAdView) {
        // Get references to views
        val attributionViewSmall = adView.findViewById<TextView>(R.id.tv_list_tile_native_ad_small)
        val attributionViewLarge = adView.findViewById<TextView>(R.id.tv_list_tile_native_ad_large)
        val iconView = adView.findViewById<ImageView>(R.id.iv_list_tile_native_icon)
        val headlineView = adView.findViewById<TextView>(R.id.tv_list_tile_native_headline)
        val bodyView = adView.findViewById<TextView>(R.id.tv_list_tile_native_body)
        val ctaButton = adView.findViewById<Button>(R.id.btn_list_tile_native_ad_action)
        val advertiserView = adView.findViewById<TextView>(R.id.tv_list_tile_native_advertiser) // Add this to XML if missing

        // Set attribution and icon
        if (nativeAd.icon != null) {
            attributionViewSmall.visibility = View.VISIBLE
            attributionViewLarge.visibility = View.INVISIBLE
            iconView.setImageDrawable(nativeAd.icon?.drawable)
        } else {
            attributionViewSmall.visibility = View.INVISIBLE
            attributionViewLarge.visibility = View.VISIBLE
        }

        // Set headline and body
        headlineView.text = nativeAd.headline
        bodyView.text = nativeAd.body
        bodyView.visibility = if (!nativeAd.body.isNullOrEmpty()) View.VISIBLE else View.GONE

        // Set CTA button
        ctaButton.text = nativeAd.callToAction
        ctaButton.visibility = if (!nativeAd.callToAction.isNullOrEmpty()) View.VISIBLE else View.GONE

        // Set advertiser if available
        if (nativeAd.advertiser != null) {
            advertiserView.text = nativeAd.advertiser
            advertiserView.visibility = View.VISIBLE
        } else {
            advertiserView.visibility = View.GONE
        }

        // Register views inside NativeAdView
        adView.headlineView = headlineView
        adView.bodyView = bodyView
        adView.iconView = iconView
        adView.callToActionView = ctaButton
        adView.advertiserView = advertiserView

        // Set the native ad
        adView.setNativeAd(nativeAd)
    }
}

class SliderAdFactory(private val context: Context) : NativeAdFactory {
    override fun createNativeAd(
        nativeAd: NativeAd,
        customOptions: MutableMap<String, Any>?
    ): NativeAdView {
        // Inflate the updated ad layout
        val nativeAdView = LayoutInflater.from(context)
            .inflate(R.layout.native_slider_item, null) as NativeAdView

        // Bind the native ad to the view
        populateAdView(nativeAd, nativeAdView)

        return nativeAdView
    }

    private fun populateAdView(nativeAd: NativeAd, adView: NativeAdView) {
        // Get references to views
        val adLabel = adView.findViewById<TextView>(R.id.ad_label_text)
        val iconView = adView.findViewById<ImageView>(R.id.ad_banner_image)
        val headlineView = adView.findViewById<TextView>(R.id.ad_headline)
        val bodyView = adView.findViewById<TextView>(R.id.ad_description)
        val ctaButton = adView.findViewById<Button>(R.id.ad_cta_button)

        // Set ad label visibility
        adLabel.visibility = View.VISIBLE

        // Set icon
        if (nativeAd.icon != null) {
            iconView.setImageDrawable(nativeAd.icon?.drawable)
            iconView.visibility = View.VISIBLE
        } else {
            iconView.visibility = View.GONE
        }

        // Set headline and body
        headlineView.text = nativeAd.headline
        bodyView.text = nativeAd.body
        bodyView.visibility = if (!nativeAd.body.isNullOrEmpty()) View.VISIBLE else View.GONE


        // Set CTA button
        ctaButton.text = nativeAd.callToAction
        ctaButton.visibility = if (!nativeAd.callToAction.isNullOrEmpty()) View.VISIBLE else View.GONE

        // Register views inside NativeAdView
        adView.headlineView = headlineView
        adView.bodyView = bodyView
        adView.iconView = iconView
        adView.callToActionView = ctaButton

        // Set the native ad
        adView.setNativeAd(nativeAd)
    }
}

class ElementsFactory(private val context: Context) : NativeAdFactory {
    override fun createNativeAd(
        nativeAd: NativeAd,
        customOptions: MutableMap<String, Any>?
    ): NativeAdView {
        // Inflate the updated ad layout
        val nativeAdView = LayoutInflater.from(context)
            .inflate(R.layout.element_ad, null) as NativeAdView

        // Bind the native ad to the view
        populateAdView(nativeAd, nativeAdView)

        return nativeAdView
    }

    private fun populateAdView(nativeAd: NativeAd, adView: NativeAdView) {
        // Get references to views using the updated IDs
        val adLabelSmall = adView.findViewById<TextView>(R.id.tv_native_ad_small)
        val adLabelLarge = adView.findViewById<TextView>(R.id.tv_native_ad_large)
        val iconView = adView.findViewById<ImageView>(R.id.iv_native_ad_icon)
        val headlineView = adView.findViewById<TextView>(R.id.tv_native_ad_headline)
        val bodyView = adView.findViewById<TextView>(R.id.tv_native_ad_body)
        val ctaButton = adView.findViewById<Button>(R.id.btn_list_tile_native_ad_action)

        // Set ad label visibility
        adLabelSmall.visibility = View.VISIBLE
        adLabelLarge.visibility = View.GONE // Initially hidden

        // Set icon
        if (nativeAd.icon != null) {
            iconView.setImageDrawable(nativeAd.icon?.drawable)
            iconView.visibility = View.VISIBLE
        } else {
            iconView.visibility = View.GONE
        }

        // Set headline and body
        headlineView.text = nativeAd.headline
        bodyView.text = nativeAd.body
        bodyView.visibility = if (!nativeAd.body.isNullOrEmpty()) View.VISIBLE else View.GONE

        // Set CTA button
        ctaButton.text = nativeAd.callToAction
        ctaButton.visibility = if (!nativeAd.callToAction.isNullOrEmpty()) View.VISIBLE else View.GONE

        // Register views inside NativeAdView
        adView.headlineView = headlineView
        adView.bodyView = bodyView
        adView.iconView = iconView
        adView.callToActionView = ctaButton

        // Set the native ad
        adView.setNativeAd(nativeAd)
    }
}
