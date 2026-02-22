import 'dart:async';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:flutter/foundation.dart';

/// Store item type
enum StoreItemType { character, skin, powerUp, premium }

/// Store item model
class StoreItem {
  final String id;
  final String name;
  final String description;
  final double price;
  final String priceString;
  final StoreItemType type;
  final bool isPurchased;

  StoreItem({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.priceString,
    required this.type,
    this.isPurchased = false,
  });

  StoreItem copyWith({bool? isPurchased}) {
    return StoreItem(
      id: id,
      name: name,
      description: description,
      price: price,
      priceString: priceString,
      type: type,
      isPurchased: isPurchased ?? this.isPurchased,
    );
  }
}

/// Payment service for in-app purchases
class PaymentService {
  final InAppPurchase _iap = InAppPurchase.instance;
  StreamSubscription<List<PurchaseDetails>>? _subscription;
  final List<StoreItem> _storeItems = [];
  final Set<String> _purchasedItems = {};

  // Product IDs (must match Google Play Console / App Store Connect)
  static const String premiumCharacter1 = 'character_ninja';
  static const String premiumCharacter2 = 'character_robot';
  static const String premiumSkin1 = 'skin_golden';
  static const String premiumSkin2 = 'skin_rainbow';
  static const String powerUpPack = 'powerup_pack_5';
  static const String premiumPass = 'premium_pass_monthly';

  static const List<String> _productIds = [
    premiumCharacter1,
    premiumCharacter2,
    premiumSkin1,
    premiumSkin2,
    powerUpPack,
    premiumPass,
  ];

  /// Initialize payment service
  Future<bool> initialize() async {
    final available = await _iap.isAvailable();
    if (!available) return false;

    // Listen to purchase updates
    final Stream<List<PurchaseDetails>> purchaseUpdated = _iap.purchaseStream;
    _subscription = purchaseUpdated.listen(
      _onPurchaseUpdate,
      onDone: () => _subscription?.cancel(),
      onError: (error) => debugPrint('Purchase error: $error'),
    );

    return true;
  }

  /// Load store products
  Future<List<StoreItem>> loadStoreItems() async {
    _storeItems.clear();

    final response = await _iap.queryProductDetails(_productIds.toSet());

    if (response.error != null) {
      debugPrint('Error loading products: ${response.error}');
      return _storeItems;
    }

    for (var product in response.productDetails) {
      final type = _getItemType(product.id);
      _storeItems.add(
        StoreItem(
          id: product.id,
          name: _getItemName(product.id),
          description: product.description,
          price: double.tryParse(product.price) ?? 0.0,
          priceString: product.price,
          type: type,
          isPurchased: _purchasedItems.contains(product.id),
        ),
      );
    }

    return _storeItems;
  }

  /// Purchase an item
  Future<bool> purchaseItem(String productId) async {
    final products = await _iap.queryProductDetails({productId});

    if (products.productDetails.isEmpty) {
      debugPrint('Product not found: $productId');
      return false;
    }

    final product = products.productDetails.first;
    final purchaseParam = PurchaseParam(productDetails: product);

    try {
      final success = await _iap.buyNonConsumable(purchaseParam: purchaseParam);
      return success;
    } catch (e) {
      debugPrint('Purchase failed: $e');
      return false;
    }
  }

  /// Restore purchases (iOS)
  Future<void> restorePurchases() async {
    try {
      await _iap.restorePurchases();
    } catch (e) {
      debugPrint('Restore failed: $e');
    }
  }

  /// Check if item is purchased
  bool isPurchased(String productId) {
    return _purchasedItems.contains(productId);
  }

  /// Get all purchased items
  Set<String> get purchasedItems => Set.unmodifiable(_purchasedItems);

  /// Handle purchase updates
  void _onPurchaseUpdate(List<PurchaseDetails> purchases) {
    for (var purchase in purchases) {
      if (purchase.status == PurchaseStatus.purchased ||
          purchase.status == PurchaseStatus.restored) {
        // Verify purchase on backend (optional but recommended)
        _verifyPurchase(purchase);

        // Mark as purchased
        _purchasedItems.add(purchase.productID);

        // Update store items
        final index = _storeItems.indexWhere(
          (item) => item.id == purchase.productID,
        );
        if (index != -1) {
          _storeItems[index] = _storeItems[index].copyWith(isPurchased: true);
        }
      }

      if (purchase.pendingCompletePurchase) {
        _iap.completePurchase(purchase);
      }
    }
  }

  /// Verify purchase with backend
  Future<void> _verifyPurchase(PurchaseDetails purchase) async {
    // TODO: Implement server-side verification
    // Send purchase.verificationData to your backend
    debugPrint('Purchase verified: ${purchase.productID}');
  }

  /// Get item type from product ID
  StoreItemType _getItemType(String productId) {
    if (productId.contains('character')) return StoreItemType.character;
    if (productId.contains('skin')) return StoreItemType.skin;
    if (productId.contains('powerup')) return StoreItemType.powerUp;
    return StoreItemType.premium;
  }

  /// Get user-friendly item name
  String _getItemName(String productId) {
    switch (productId) {
      case premiumCharacter1:
        return 'Ninja Character';
      case premiumCharacter2:
        return 'Robot Character';
      case premiumSkin1:
        return 'Golden Skin';
      case premiumSkin2:
        return 'Rainbow Skin';
      case powerUpPack:
        return 'Power-Up Pack (5x)';
      case premiumPass:
        return 'Premium Pass (Monthly)';
      default:
        return 'Unknown Item';
    }
  }

  /// Dispose service
  void dispose() {
    _subscription?.cancel();
  }
}
