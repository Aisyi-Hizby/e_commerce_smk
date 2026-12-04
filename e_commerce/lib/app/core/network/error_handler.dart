import 'package:dio/dio.dart';

class ErrorHandler {
  static String handle(Object error) {
    if (error is DioException) {
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return 'Koneksi ke server terlalu lama.';
        case DioExceptionType.connectionError:
          return 'Tidak ada koneksi internet.';
        case DioExceptionType.badResponse:
          return 'Server mengembalikan error ${error.response?.statusCode ?? ''}.';
        case DioExceptionType.cancel:
          return 'Permintaan dibatalkan.';
        default:
          return 'Gagal mengambil data katalog.';
      }
    }
    return 'Terjadi kesalahan saat memuat katalog.';
  }
}
