import 'package:cart_hub/models/product.dart';
import 'package:cart_hub/services/product_api_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final serviceProvider=Provider<ProductApiService>((ref)=>ProductApiService());
final productProvider = FutureProvider.autoDispose<List<Product>>((ref) async {
   final dio=ref.read(serviceProvider);
   return dio.getProduct();
});