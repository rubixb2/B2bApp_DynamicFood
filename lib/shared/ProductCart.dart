import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:provider/provider.dart';

import '../B2bProductDetailPage.dart';
import '../B2bProductVariantPage.dart';
import '../helpers/FlushBar.dart';
import '../helpers/SessionManager.dart';
import '../helpers/Strings.dart';
import '../models/cart/CartReponseModel.dart';
import '../models/product/ProductsResponseModel.dart';
import '../services/CartService.dart';
import 'CartState.dart';

class ProductCard extends StatefulWidget {
  final ProductsResponseModel product;
  final CartService _cartService = CartService();
  final List<CartCountResponseModel> cartCounts;
  final void Function() onAddToCart;

  ProductCard({
    Key? key,
    required this.product,
    required this.cartCounts,
    required this.onAddToCart,
  }) : super(key: key);

  @override
  _ProductCardState createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  int quantity = 1;
  double _cartQuantity = 0;
  String _currency = '€';

  @override
  void initState() {
    super.initState();
    _updateCartQuantity();
    _currency = SessionManager().b2bCurrency;
  }

  void _updateCartQuantity() {
    final cartItem = widget.cartCounts.firstWhere(
          (item) => item.productId == widget.product.id,
      orElse: () => CartCountResponseModel(productId: -1, count: 0),
    );
    setState(() {
      _cartQuantity = cartItem.count;
    });
  }

  Future<void> _addToCart(int id, int qty) async {
    try {
      if (true) {
        Provider.of<CartState>(context, listen: false).addToCart(
          widget.product.id,
          quantity,
        );
        setState(() {
          quantity = 1;
        });
        showCustomToast(context, Strings.productAddedToCart);
        _updateCartQuantity();
      } else {
        showCustomErrorToast(context, Strings.failedToAddProduct);
      }
    } catch (e) {
      showCustomErrorToast(context, '${Strings.generalError}: ${e.toString()}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final cartState = Provider.of<CartState>(context);
    final cartCounts = cartState.cartCounts;
    final cartItem = cartCounts.firstWhere(
          (item) => item.productId == widget.product.id,
      orElse: () => CartCountResponseModel(productId: -1, count: 0),
    );

    _cartQuantity = cartItem.count;
    bool isInCart = _cartQuantity > 0;
    bool hasVariant = widget.product.hasVariant;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          !hasVariant
              ? MaterialPageRoute(
            builder: (context) => B2bProductDetailPage(product: widget.product),
          )
              : MaterialPageRoute(
            builder: (context) => B2bProductVariantPage(product: widget.product),
          ),
        );
      },
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: isInCart
              ? const BorderSide(color: Colors.green, width: 2.0)
              : BorderSide.none,
        ),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.max, // Düzgün dikey hizalama için
              children: [
                const SizedBox(height: 10),
                // Ürün Görseli
                Center(
                  child: Container(
                    height: 120,
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: Colors.grey[100],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        widget.product.imageUrl,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) =>
                        const Icon(Icons.image_not_supported, size: 40),
                      ),
                    ),
                  ),
                ),
                // Ürün İsmi
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 12, 8, 4),
                  child: Text(
                    widget.product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                ),

                // Fiyat Bilgisi (Android uyumlu düzeltildi)
                if (!hasVariant)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '$_currency${widget.product.taxedPrice?.toStringAsFixed(2) ?? '0.00'}',
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.green,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'pcs- $_currency${widget.product.unitPrice?.toStringAsFixed(2) ?? '0.00'}',
                          style: const TextStyle(fontSize: 11, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),

                const Spacer(), // Kartın alt alanlarını tüm ürünlerde hizada tutar

                // Alt Alan (Varyantlı veya Varyantsız)
                if (!hasVariant) ...[
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      children: [
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange,
                            minimumSize: const Size(double.infinity, 36),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          onPressed: () => _addToCart(widget.product.id, quantity),
                          child: Text(Strings.addCart),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove_circle_outline, size: 28),
                              onPressed: () {
                                if (quantity > 1) setState(() => quantity--);
                              },
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey[300]!),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(quantity.toString()),
                            ),
                            IconButton(
                              icon: const Icon(Icons.add_circle_outline, size: 28),
                              onPressed: () => setState(() => quantity++),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ] else ...[
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      children: [
                        Padding( // HTML içeriğine de padding ekleyelim
                          padding: const EdgeInsets.symmetric(horizontal: 8.0),
                          child: Html(
                            data: widget.product.description,
                          ),
                        ),
                        // Display description here if hasVariant is true
                     /*   Padding(
                          padding: const EdgeInsets.only(bottom: 8.0),
                          child: Text(
                            widget.product.description,
                            maxLines: 3, // Limit to 3 lines
                            overflow: TextOverflow.ellipsis, // Add ellipsis if text overflows
                            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                          ),
                        ),*/
                        OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: Colors.blue.shade700),
                            minimumSize: const Size(double.infinity, 36),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    B2bProductVariantPage(product: widget.product),
                              ),
                            );
                          },
                          child: Text(
                            Strings.viewOptions ?? "Seçenekleri Gör",
                            style: TextStyle(
                              color: Colors.blue.shade700,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
            // Sepet Badge
            if (isInCart)
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.green,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.shopping_cart, color: Colors.white, size: 12),
                      const SizedBox(width: 4),
                      Text(
                        '$_cartQuantity',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}