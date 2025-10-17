import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/AppKey.dart';

class PremiumScreenController extends GetxController {
  // Plan selection observables
  RxInt selectedIndex = 0.obs;
  RxString selectedPlan = 'weekly'.obs;
  RxBool isLoading = true.obs;
  RxBool isPremiumValue = false.obs;

  // In-app purchase variables
  final InAppPurchase inAppPurchase = InAppPurchase.instance;
  late StreamSubscription<dynamic> streamSubscription;

  // Product IDs using constants from AppKey.dart
  Set<String> get ids => Platform.isAndroid
      ? {
    androidInAppPurchaseIdWeekly,
    androidInAppPurchaseIdYearly, // Removed monthly
  }
      : {
    iOSInAppPurchaseIdWeekly,
    iOSInAppPurchaseIdYearly, // Removed monthly
  };

  List<ProductDetails> products = [];

  @override
  void onInit() {
    super.onInit();
    getPremium();
    initStore();
    setupPurchaseListener();
  }

  @override
  void onClose() {
    streamSubscription.cancel();
    super.onClose();
  }

  void setupPurchaseListener() {
    final Stream purchaseUpdated = inAppPurchase.purchaseStream;
    streamSubscription = purchaseUpdated.listen((purchaseDetailsList) {
      listenToPurchase(purchaseDetailsList);
    }, onDone: () {
      streamSubscription.cancel();
    }, onError: (error) {
      Fluttertoast.showToast(msg: "Purchase error: $error");
    });
  }

  Future<void> initStore() async {
    isLoading.value = true;
    final bool isAvailable = await inAppPurchase.isAvailable();

    if (!isAvailable) {
      isLoading.value = false;
      Fluttertoast.showToast(msg: "In-app purchases not available");
      return;
    }

    ProductDetailsResponse productDetailsResponse =
    await inAppPurchase.queryProductDetails(ids);

    if (productDetailsResponse.error != null) {
      if (kDebugMode) {
        print("Error fetching products: ${productDetailsResponse.error}");
      }
    } else {
      products = productDetailsResponse.productDetails;
      if (kDebugMode) {
        print("Fetched ${products.length} products");
        products.forEach((p) => print("${p.id}: ${p.title} - ${p.price}"));
      }
    }

    isLoading.value = false;
    update();
  }

  void selectPlan(String plan) {
    selectedPlan.value = plan;
    selectedIndex.value = getIndexForPlan(plan);
    update();
  }

  int getIndexForPlan(String plan) {
    switch (plan) {
      case 'weekly': return 0;
      case 'yearly': return 1; // Changed from 2 to 1
      default: return 0;
    }
  }

  String getProductIdForPlan(String plan) {
    if (Platform.isAndroid) {
      switch (plan) {
        case 'weekly': return androidInAppPurchaseIdWeekly;
        case 'yearly': return androidInAppPurchaseIdYearly;
        default: return androidInAppPurchaseIdWeekly;
      }
    } else {
      switch (plan) {
        case 'weekly': return iOSInAppPurchaseIdWeekly;
        case 'yearly': return iOSInAppPurchaseIdYearly;
        default: return iOSInAppPurchaseIdWeekly;
      }
    }
  }

  Future<void> storeDate(String dateTime) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString("premiumDate", dateTime);
    await prefs.setBool("isPremiumValue", true);
    isPremiumValue.value = true;
    update();
    Get.offAllNamed('/home');
  }

  void listenToPurchase(List<PurchaseDetails> purchaseDetailsList) {
    for (var purchase in purchaseDetailsList) {
      if (purchase.status == PurchaseStatus.purchased) {
        handlePurchased(purchase);
      } else if (purchase.status == PurchaseStatus.error) {
        Fluttertoast.showToast(msg: "Purchase error");
      } else if (purchase.status == PurchaseStatus.pending) {
        Fluttertoast.showToast(msg: "Purchase pending");
      } else if (purchase.status == PurchaseStatus.restored) {
        handleRestoredPurchase(purchase);
      }
    }
  }

  void handlePurchased(PurchaseDetails purchase) {
    Fluttertoast.showToast(msg: "Purchase successful!");

    DateTime expirationDate = calculateExpirationDate(purchase.productID);
    storeDate(expirationDate.toString());
  }

  void handleRestoredPurchase(PurchaseDetails purchase) {
    if (purchase.transactionDate != null) {
      DateTime purchaseDate = DateTime.fromMillisecondsSinceEpoch(
          int.parse(purchase.transactionDate!));
      DateTime expirationDate = calculateExpirationDate(
          purchase.productID,
          purchaseDate: purchaseDate);
      storeDate(expirationDate.toString());
    }
  }

  DateTime calculateExpirationDate(String productId, {DateTime? purchaseDate}) {
    final now = purchaseDate ?? DateTime.now();

    if (productId == androidInAppPurchaseIdWeekly ||
        productId == iOSInAppPurchaseIdWeekly) {
      return now.add(Duration(days: 7));
    } else if (productId == androidInAppPurchaseIdYearly ||
        productId == iOSInAppPurchaseIdYearly) {
      return DateTime(now.year + 1, now.month, now.day);
    }

    return now.add(Duration(days: 7)); // Default to weekly
  }

  Future<void> buy() async {
    if (products.isEmpty) {
      Fluttertoast.showToast(msg: "Products not loaded yet");
      return;
    }

    try {
      final productId = getProductIdForPlan(selectedPlan.value);
      final product = products.firstWhere(
            (p) => p.id == productId,
        orElse: () => products[selectedIndex.value],
      );

      final PurchaseParam param = PurchaseParam(
        productDetails: product,
      );

      if (Platform.isAndroid) {
        await inAppPurchase.buyConsumable(purchaseParam: param);
      } else {
        await inAppPurchase.buyNonConsumable(purchaseParam: param);
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Purchase failed: $e");
      if (kDebugMode) {
        print("Purchase error: $e");
      }
    }
  }

  Future<void> restorePurchases() async {
    try {
      await inAppPurchase.restorePurchases();
      Fluttertoast.showToast(msg: "Restoring purchases...");
    } catch (e) {
      Fluttertoast.showToast(msg: "Restore failed: $e");
    }
  }

  Future<void> getPremium() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    isPremiumValue.value = prefs.getBool("isPremiumValue") ?? false;
    if (isPremiumValue.value) {
      await getDate();
    }
    update();
  }

  Future<void> getDate() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? premiumDate = prefs.getString('premiumDate');

    if (premiumDate != null && premiumDate.isNotEmpty) {
      DateTime expiration = DateTime.parse(premiumDate);
      isPremiumValue.value = DateTime.now().isBefore(expiration);
      update();
    }
  }

  // Helper methods for UI
  String getPriceForPlan(String plan) {
    if (products.isEmpty) return '\$0.00';

    try {
      final productId = getProductIdForPlan(plan);
      final product = products.firstWhere(
            (p) => p.id == productId,
        orElse: () => products[getIndexForPlan(plan)],
      );
      return product.price;
    } catch (e) {
      return '\$0.00';
    }
  }

  String getTitleForPlan(String plan) {
    if (products.isEmpty) return 'Premium Plan';

    try {
      final productId = getProductIdForPlan(plan);
      final product = products.firstWhere(
            (p) => p.id == productId,
        orElse: () => products[getIndexForPlan(plan)],
      );
      return product.title;
    } catch (e) {
      return 'Premium Plan';
    }
  }
}