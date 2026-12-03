import 'package:flutter_test/flutter_test.dart';

import 'package:e_commerce/app/data/models/cart_item_model.dart';
import 'package:e_commerce/app/data/models/product_model.dart';
import 'package:e_commerce/app/modules/cart/controllers/cart_controller.dart';
import 'package:e_commerce/app/modules/checkout/controllers/checkout_controller.dart';

void main() {
  late CartController cart;
  late CheckoutController controller;

  setUp(() {
    cart = CartController();
    controller = CheckoutController(cartController: cart)..onInit();
  });

  tearDown(() {
    controller.onClose();
  });

  test('KICKS10 applies a reactive 10% discount to the item subtotal', () {
    final product = const ProductModel(
      id: 'shoe-1',
      name: 'Test shoe',
      category: 'Casual',
      price: 1000000,
      rating: 4.5,
      reviewCount: 2,
      imageUrl: '',
      description: 'Test product',
    );
    cart.items.add(
      CartItemModel(
        id: 'shoe-1_42',
        product: product,
        selectedSize: '42',
        quantity: 2,
      ),
    );
    controller.couponCodeController.text = ' kicks10 ';

    expect(controller.applyCoupon(), isTrue);
    expect(controller.appliedCoupon.value, 'KICKS10');
    expect(controller.promoDiscount, 200000);
    expect(controller.grandTotal, 2045000);

    cart.items.first.quantity = 3;
    cart.items.refresh();
    expect(controller.promoDiscount, 300000);
    expect(controller.grandTotal, 3055000);
  });

  test('invalid coupon clears any previously applied discount', () {
    cart.items.add(
      CartItemModel(
        id: 'shoe-1_42',
        product: const ProductModel(
          id: 'shoe-1',
          name: 'Test shoe',
          category: 'Casual',
          price: 1000000,
          rating: 4.5,
          reviewCount: 2,
          imageUrl: '',
          description: 'Test product',
        ),
        selectedSize: '42',
      ),
    );
    controller.couponCodeController.text = 'KICKS10';
    controller.applyCoupon();
    controller.couponCodeController.text = 'INVALID';

    expect(controller.applyCoupon(), isFalse);
    expect(controller.appliedCoupon.value, isEmpty);
    expect(controller.promoDiscount, 0);
    expect(controller.couponMessage.value, 'Kode kupon tidak valid.');
  });
}
