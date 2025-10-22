import 'dart:js_interop';
import 'package:web/web.dart' as web;
import '../models/product.dart';
import '../models/cart_item.dart';
import '../constants/app_constants.dart';

class GraphQLService {
  String get _baseUrl => AppConstants.apiEndpoint;

  Future<List<Product>> getProducts() async {
    const query = '''
      query {
        products {
          id
          name
          price
          stock
          description
        }
      }
    ''';

    final response = await _sendRequest(query);
    final products = response['data']?['products'] as List?;

    if (products == null) return [];

    return products.map((p) => Product.fromJson(_toMap(p))).toList();
  }

  Future<List<CartItem>> getCart() async {
    const query = '''
      query {
        cart {
          items {
            productId
            productName
            price
            quantity
          }
        }
      }
    ''';

    final response = await _sendRequest(query);
    final items = response['data']?['cart']?['items'] as List?;

    if (items == null) return [];

    return items.map((i) => CartItem.fromJson(_toMap(i))).toList();
  }

  Future<bool> addToCart(String productId) async {
    final mutation = '''
      mutation {
        addToCart(productId: "$productId") {
          success
          message
        }
      }
    ''';

    final response = await _sendRequest(mutation);
    return response['data']?['addToCart']?['success'] == true;
  }

  Future<bool> removeFromCart(String productId) async {
    final mutation = '''
      mutation {
        removeFromCart(productId: "$productId") {
          success
          message
        }
      }
    ''';

    final response = await _sendRequest(mutation);
    return response['data']?['removeFromCart']?['success'] == true;
  }

  Future<Map<String, dynamic>> _sendRequest(String query) async {
    final response = await web.window
        .fetch(
          _baseUrl.toJS,
          web.RequestInit(
            method: 'POST',
            headers: {
              'Content-Type': 'application/json',
            }.jsify() as JSObject,
            body:
                '{"query": "${query.replaceAll('\n', ' ').replaceAll('"', '\\"')}"}'
                    .toJS,
          ),
        )
        .toDart;

    final jsonResponse = await response.json().toDart;
    final dartified = (jsonResponse as JSObject).dartify();
    return _deepConvert(dartified) as Map<String, dynamic>;
  }

  dynamic _deepConvert(dynamic value) {
    if (value == null) return null;

    if (value is Map) {
      return Map<String, dynamic>.fromEntries(
        value.entries.map((e) => MapEntry(
              e.key.toString(),
              _deepConvert(e.value),
            )),
      );
    }

    if (value is List) {
      return value.map((item) => _deepConvert(item)).toList();
    }

    return value;
  }

  Map<String, dynamic> _toMap(dynamic obj) {
    return _deepConvert(obj) as Map<String, dynamic>;
  }
}
