import 'package:flutter/material.dart';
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
  final List<CartCountResponseModel> cartCounts; // Yeni: Sepet verileri
  final void Function() onAddToCart; // Yeni callback

  ProductCard({Key? key, required this.product, required this.cartCounts,required this.onAddToCart});

  @override
  _ProductCardState createState() => _ProductCardState();

}

class _ProductCardState extends State<ProductCard> {
  int quantity = 1; // Moved quantity to State class
  double _cartQuantity = 0; // Moved quantity to State class
  String _currency = '€';

  @override
  void initState() {
    _updateCartQuantity();
    _currency = SessionManager().b2bCurrency;
  }
  // Yeni Metot: Sepetteki ürün miktarını bulur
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
    /*  final response = await widget._cartService.addToCart(
        sessionId: SessionManager().sessionId ?? '',
        cartId: SessionManager().cartId ?? 0,
        productId: id,
        pieceQty: 0,
        boxQty: qty,
      );*/

      //if (response)/**/
      if (true)
      {
        Provider.of<CartState>(context, listen: false).addToCart(
          widget.product.id,
          quantity,
        );
        setState(() {
          quantity = 1;
        });
       // widget.onAddToCart();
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
    // Sepet verilerini Provider'dan al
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
            // MainAxisSize.min: İçerik bittiği yerde kartın yüksekliği durur (Grid izin verdiği ölçüde)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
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
                        fit: BoxFit.contain, // Mobilyalar için contain daha düzgün durur
                        errorBuilder: (_, __, ___) => const Icon(Icons.image_not_supported, size: 40),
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
                // Fiyat Bilgisi
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        '$_currency${widget.product.taxedPrice?.toStringAsFixed(2) ?? '0.00'}',
                        style: const TextStyle(
                            fontSize: 14,
                            color: Colors.green,
                            fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(width: 8),
                      if (!hasVariant)
                      Text(
                        'pcs- $_currency${widget.product.unitPrice?.toStringAsFixed(2) ?? '0.00'}',
                        style: const TextStyle(fontSize: 11, color: Colors.grey),
                      ) else Spacer(),
                    ],
                  ),
                ),

                // DEĞİŞİKLİK BURADA: Varyant yoksa miktar ve buton alanını göster
                if (!hasVariant) ...[
                  const Spacer(), // Sadece varyant yoksa alt tarafı it
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      children: [
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange,
                            minimumSize: const Size(double.infinity, 36),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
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
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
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
                  // Varyant Varsa: Alt boşluğu kapatmak için "Seçenekleri Gör" butonu
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: Colors.blue.shade700),
                        minimumSize: const Size(double.infinity, 36),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => B2bProductVariantPage(product: widget.product),
                          ),
                        );
                      },
                      // Strings dosyanızdan dile duyarlı veriyi çekiyoruz
                      child: Text(
                        Strings.viewOptions ?? "Seçenekleri Gör",
                        style: TextStyle(
                          color: Colors.blue.shade700,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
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
                        style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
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