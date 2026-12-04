import 'package:e_commerce/app/core/middleware/auth_middleware.dart';
import 'package:e_commerce/app/routes/app_pages.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('checkout route requires authentication', () {
    final checkoutRoute = AppPages.routes.singleWhere(
      (route) => route.name == Routes.CHECKOUT,
    );

    expect(checkoutRoute.middlewares, contains(isA<AuthMiddleware>()));
  });
}
