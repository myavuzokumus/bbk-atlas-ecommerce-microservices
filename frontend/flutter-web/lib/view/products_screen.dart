import 'package:flutter/material.dart';
import '../core/models/product.dart';
import '../core/models/cart_item.dart';
import '../core/services/graphql_service.dart';
import '../core/theme/app_theme.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  final GraphQLService _graphQLService = GraphQLService();
  List<Product> _products = [];
  List<CartItem> _cartItems = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    setState(() => _isLoading = true);
    try {
      final products = await _graphQLService.getProducts();
      setState(() {
        _products = products;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        _showMessage('Ürünler yüklenemedi: $e', isError: true);
      }
    }
  }

  Future<void> _loadCart() async {
    try {
      final cart = await _graphQLService.getCart();
      setState(() => _cartItems = cart);
    } catch (e) {
      _showMessage('Sepet yüklenemedi: $e', isError: true);
    }
  }

  Future<void> _addToCart(String productId) async {
    try {
      final success = await _graphQLService.addToCart(productId);
      if (success) {
        _showMessage('Ürün sepete eklendi!');
        await _loadProducts(); // Stok güncellemesi için
        await _loadCart();
      } else {
        _showMessage('Ürün sepete eklenemedi', isError: true);
      }
    } catch (e) {
      _showMessage('Hata: $e', isError: true);
    }
  }

  Future<void> _removeFromCart(String productId) async {
    try {
      final success = await _graphQLService.removeFromCart(productId);
      if (success) {
        _showMessage('Ürün sepetten çıkarıldı!');
        await _loadProducts(); // Stok güncellemesi için
        await _loadCart();
      } else {
        _showMessage('Ürün sepetten çıkarılamadı', isError: true);
      }
    } catch (e) {
      _showMessage('Hata: $e', isError: true);
    }
  }

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showCartDialog() async {
    await _loadCart();
    if (!mounted) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('🛒 Sepetim'),
        content: SizedBox(
          width: 400,
          child: _cartItems.isEmpty
              ? const Padding(
                  padding: EdgeInsets.all(20),
                  child: Text('Sepetiniz boş'),
                )
              : ListView.builder(
                  shrinkWrap: true,
                  itemCount: _cartItems.length,
                  itemBuilder: (context, index) {
                    final item = _cartItems[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        title: Text(item.productName),
                        subtitle: Text(
                            '${item.price.toStringAsFixed(2)} TL x ${item.quantity}'),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () {
                            Navigator.pop(context);
                            _removeFromCart(item.productId);
                          },
                        ),
                      ),
                    );
                  },
                ),
        ),
        actions: [
          if (_cartItems.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                'Toplam: ${_cartItems.fold<double>(0, (sum, item) => sum + (item.price * item.quantity)).toStringAsFixed(2)} TL',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Kapat'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ürünler'),
        actions: [
          IconButton(
            icon: Badge(
              label: Text('${_cartItems.length}'),
              isLabelVisible: _cartItems.isNotEmpty,
              child: const Icon(Icons.shopping_cart),
            ),
            onPressed: _showCartDialog,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _products.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('Ürün bulunamadı'),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _loadProducts,
                        child: const Text('Yenile'),
                      ),
                    ],
                  ),
                )
              : GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 0.75,
                  ),
                  itemCount: _products.length,
                  itemBuilder: (context, index) {
                    final product = _products[index];
                    return Card(
                      elevation: 4,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Center(
                                child: Icon(
                                  Icons.phone_iphone,
                                  size: 80,
                                  color: AppTheme.primaryColor
                                      .withValues(alpha: 0.7),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              product.name,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${product.price.toStringAsFixed(2)} TL',
                              style: const TextStyle(
                                fontSize: 16,
                                color: AppTheme.primaryColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Stok: ${product.stock}',
                              style: TextStyle(
                                fontSize: 14,
                                color: product.stock > 0
                                    ? Colors.green
                                    : Colors.red,
                              ),
                            ),
                            const SizedBox(height: 8),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: product.stock > 0
                                    ? () => _addToCart(product.id)
                                    : null,
                                icon: const Icon(Icons.add_shopping_cart,
                                    size: 18),
                                label: const Text('Sepete Ekle'),
                                style: ElevatedButton.styleFrom(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 8),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
