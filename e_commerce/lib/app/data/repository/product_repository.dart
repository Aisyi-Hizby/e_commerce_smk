import 'package:dio/dio.dart';

import '../../core/network/error_handler.dart';
import '../../core/network/result.dart';
import '../models/product_model.dart';

class ProductRepository {
  final Dio _dio;

  ProductRepository({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 10),
              headers: {'Accept': 'application/json'},
            ),
          );

  Future<Result<List<ProductModel>>> fetchProducts() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        'https://dummyjson.com/products',
      );
      final rawProducts = response.data?['products'];
      if (rawProducts is! List) {
        return const Failure('Format data katalog tidak valid.');
      }

      final products = rawProducts
          .whereType<Map>()
          .map(
            (item) => ProductModel(
              id: item['id'] ?? '',
              name: item['title']?.toString() ?? '',
              category: item['category']?.toString() ?? 'Lainnya',
              price: (item['price'] as num?)?.toInt() ?? 0,
              rating: (item['rating'] as num?)?.toDouble() ?? 0,
              reviewCount: (item['reviews'] as List?)?.length ?? 0,
              imageUrl: item['thumbnail']?.toString() ?? '',
              description: item['description']?.toString() ?? '',
            ),
          )
          .toList();

      return Success(products);
    } catch (error) {
      return Failure(ErrorHandler.handle(error));
    }
  }
}
