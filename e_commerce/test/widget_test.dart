import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:e_commerce/app/core/network/result.dart';
import 'package:e_commerce/app/data/models/product_model.dart';
import 'package:e_commerce/app/data/repository/product_repository.dart';
import 'package:e_commerce/app/modules/wishlist/controllers/wishlist_controller.dart';

void main() {
  setUp(() {
    Get.testMode = true;
  });

  tearDown(() {
    Get.reset();
  });

  testWidgets('clear wishlist requires confirmation and clears all items', (
    tester,
  ) async {
    final product = ProductModel(
      id: 'shoe-1',
      name: 'Test shoe',
      category: 'Casual',
      price: 100000,
      rating: 4.5,
      reviewCount: 2,
      imageUrl: '',
      description: 'Test product',
      isFavorite: true,
    );
    final repository = _FakeProductRepository([product]);
    final controller = WishlistController(repository)
      ..wishlist.assignAll([product]);

    await tester.pumpWidget(
      const GetMaterialApp(home: Scaffold(body: SizedBox.shrink())),
    );

    controller.confirmClearWishlist();
    await tester.pumpAndSettle();

    expect(find.text('Hapus semua wishlist?'), findsOneWidget);
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(controller.wishlist, hasLength(1));
    expect(repository.clearCalls, 0);

    controller.confirmClearWishlist();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hapus Semua'));
    await tester.pumpAndSettle();

    expect(repository.clearCalls, 1);
    expect(repository.wishlist, isEmpty);
    expect(controller.wishlist, isEmpty);
  });
}

class _FakeProductRepository implements ProductRepository {
  _FakeProductRepository(this.wishlist);

  final List<ProductModel> wishlist;
  int clearCalls = 0;

  @override
  Future<void> clearWishlist() async {
    clearCalls++;
    wishlist.clear();
  }

  @override
  Future<Result<List<ProductModel>, String>> fetchProducts() async {
    return const Success<List<ProductModel>, String>([]);
  }

  @override
  List<ProductModel> getWishlist() => List.unmodifiable(wishlist);

  @override
  bool isFavorite(String productId) =>
      wishlist.any((product) => product.id == productId);

  @override
  Future<bool> toggleWishlist(ProductModel product) async => false;
}
