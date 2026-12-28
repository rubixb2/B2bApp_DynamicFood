import 'dart:convert';
import 'package:http/http.dart' as http;

import '../helpers/SessionManager.dart';
import '../models/product/ProductsResponseModel.dart';
import '../models/product/VariantResponseModel.dart';

class ProductService {
  final String apiUrl = SessionManager().baseUrl+'B2bSale/productList2';



  Future<List<ProductsResponseModel>> fetchProducts({
    required String sessionId,
    required String searchKey,
    required int limit,
    required int page,
    required int catId,
    required int customerId,
    required int priceListId,
    int warehouseId = 0,
  }) async {
    final response = await http.post(
      Uri.parse(apiUrl),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'sessionId': sessionId,
        'SearchKey': searchKey,
        'Limit': limit,
        'Page': page,
        'catId': catId,
        'CustomerId': customerId,
        'PriceListId': priceListId == 0 ? 1: priceListId,
        'WarehouseId': warehouseId
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['Control'] == 1) {
        final List productsJson = data['Data']['ProductList'];
        return productsJson
            .map((json) => ProductsResponseModel.fromJson(json))
            .toList();
      } else {
        var msg = data['Message'];
        throw msg;
      }
    } else {
      throw 'Failed to load products';
    }
  }


  Future<List<VariantResponseModel>> fetchProductVariants({
    required String sessionId,
    required int productTemplateId,
    int priceListId = 1,
  }) async {
    var WarehouseId = SessionManager().selectedWarehouseId;
    var customerId = SessionManager().customerId;
    final response = await http.post(
      Uri.parse(SessionManager().baseUrl + 'B2bSale/GetProductVariants2'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'sessionId': sessionId,
        'ProductTemplateId': productTemplateId,
        'PriceListId': priceListId,
        'WarehouseId': WarehouseId ?? 8,
        'CustomerId': customerId ?? 8,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['Control'] == 1) {
        var res = (data['Data'] as List)
            .map((v) => VariantResponseModel.fromJson(v))
            .toList();
        return res;
      }
      throw data['Message'] ?? "Hata oluştu";
    }
    throw 'Sunucu hatası';
  }
}
