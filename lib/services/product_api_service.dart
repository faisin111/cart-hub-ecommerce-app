import 'package:cart_hub/models/product.dart';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';

class ProductApiService {
  final Dio dio=Dio(BaseOptions(baseUrl: 'https://fakestoreapi.com'));

  Future<List<Product>> getProduct()async{
    try{
      final response=await dio.get('/products');
      return (response.data as List).map((e)=>Product.fromJson(e)).toList();
    }on DioException catch(e){
      debugPrint(e.toString());
      return [];
    }
    catch(e){
       debugPrint(e.toString());
      return [];
    }
  }
}