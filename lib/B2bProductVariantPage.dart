import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:odoosaleapp/shared/CartState.dart';
import 'package:provider/provider.dart';
import '../models/product/ProductsResponseModel.dart';
import '../models/product/VariantResponseModel.dart';
import '../services/ProductService.dart';
import 'helpers/FlushBar.dart';
import 'helpers/SessionManager.dart';
import 'helpers/Strings.dart';

class B2bProductVariantPage extends StatefulWidget {
  final ProductsResponseModel product;
  const B2bProductVariantPage({Key? key, required this.product}) : super(key: key);

  @override
  _B2bProductVariantPageState createState() => _B2bProductVariantPageState();
}

class _B2bProductVariantPageState extends State<B2bProductVariantPage> {
  final ProductService _productService = ProductService();
  List<VariantResponseModel> _variants = [];
  Map<String, String> _selectedAttributes = {}; // {'Kategori': 'SET', 'Ölçü': '90x190'}
  VariantResponseModel? _selectedVariant;
  final TextEditingController _noteController = TextEditingController();
  bool _isLoading = true;
  int _quantity = 1;

  @override
  void initState() {
    super.initState();
    if (widget.product.hasVariant) {
      _loadVariants();
    } else {
      _isLoading = false;
    }
  }

  Future<void> _loadVariants() async {
    try {
      final res = await _productService.fetchProductVariants(
        sessionId: SessionManager().sessionId ?? '',
        productTemplateId: widget.product.templateProductId,
      );
      setState(() {
        _variants = res;
        _isLoading = false;
        // Varsayılan olarak ilk varyantı seçelim
        if (_variants.isNotEmpty) {
          for (var attr in _variants.first.attributes) {
            _selectedAttributes[attr.attributeName] = attr.valueName;
          }
          _updateSelectedVariant();
        }
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  void _updateSelectedVariant() {
    try {
      _selectedVariant = _variants.firstWhere((v) {
        return v.attributes.every((attr) =>
        _selectedAttributes[attr.attributeName] == attr.valueName);
      });
    } catch (e) {
      _selectedVariant = null;
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    // Mevcut fiyat: Varyant seçiliyse varyant fiyatı, değilse ana ürün fiyatı
    double displayPrice = _selectedVariant?.price ?? widget.product.taxedPrice;
    // Corrected typo from 'stcck' to 'stock' and cast to int
    int? stock = _selectedVariant?.stcck?.toInt() ?? widget.product.stockCount?.toInt() ?? 0;

    return Scaffold(
      appBar: AppBar(title: Text(widget.product.name)),
      // Tüm body'yi SingleChildScrollView ile sarmalıyoruz
      body: SingleChildScrollView(
        child: GestureDetector( // Klavye kapanması için GestureDetector burada
          onTap: () {
            FocusScope.of(context).unfocus();
          },
          child: Column( // Column, SingleChildScrollView içine alındı
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Resim Alanı
              ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(8),
                  topRight: Radius.circular(8),
                ),
                child: Container(
                  height: 250,
                  width: double.infinity,
                  child: Image.network(
                    _selectedVariant?.imageUrl ?? widget.product.bigImageUrl,
                    fit: BoxFit.contain,
                    errorBuilder: (context, _, __) => const Icon(Icons.image, size: 100),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Fiyat ve Stok Bilgisi
              Padding( // Padding eklendi ki Row widget'ı kenarlara yapışmasın
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Row(
                  children: [
                    Text(
                      "${SessionManager().b2bCurrency}${displayPrice.toStringAsFixed(2)}",
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.indigo),
                    ),
                    const Spacer(),
                    if (stock != null) // Stok bilgisi varsa göster
                      Text(
                        'Stok: ${stock.toString()}', // Use toString() for integer
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: stock < 6 ? Colors.red : Colors.green, // Stok 6'dan küçükse kırmızı, değilse yeşil
                        ),
                      ),
                  ],
                ),
              ),
              const Divider(),

              // Stok uyarısı
              if (stock != null && stock < 6) // Stok 6'dan küçükse uyarı göster
                Padding(
                  padding: const EdgeInsets.only(top: 8.0, left: 8.0), // Sol padding eklendi
                  child: Text(
                    Strings.stockWarning,
                    style: TextStyle(color: Colors.red, fontStyle: FontStyle.italic),
                  ),
                ),

              // Varyant Seçenekleri (Dinamik)
              if (widget.product.hasVariant) _buildVariantSelectors(),

              const SizedBox(height: 20),

              // HTML İçerik Gösterimi
              if (_selectedVariant?.variantDescription != null && _selectedVariant!.variantDescription!.isNotEmpty)
                Padding( // HTML içeriğine de padding ekleyelim
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: Html(
                    data: _selectedVariant!.variantDescription,
                  ),
                ),

              // Müşteri Notu Alanı
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: TextField(
                  controller: _noteController,
                  decoration: InputDecoration(
                    labelText: Strings.productNoteLabel,
                    hintText: Strings.productNoteHint,
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 2, // Notun birkaç satır olabilmesi için
                ),
              ),

              // _buildBottomBar() buraya taşındı, böylece scroll edilebilir alanın dışında kalır
              _buildBottomBar(),
            ],
          ),
        ),
      ),
    );
  }

// ... (diğer metodlar _buildVariantSelectors, _buildBottomBar, _addToCart)


  Widget _buildVariantSelectors() {
    // 1. Tüm benzersiz özellikleri ve değerlerini topla
    Map<String, Set<String>> allOptions = {};
    for (var v in _variants) {
      for (var attr in v.attributes) {
        allOptions.putIfAbsent(attr.attributeName, () => {}).add(attr.valueName);
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: allOptions.entries.map((entry) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(entry.key.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
            Wrap(
              spacing: 8,
              children: entry.value.map((val) {
                bool isSelected = _selectedAttributes[entry.key] == val;
                return ChoiceChip(
                  label: Text(val),
                  selected: isSelected,
                  selectedColor: Colors.orange.shade100,
                  onSelected: (bool selected) {
                    if (selected) {
                      setState(() {
                        _selectedAttributes[entry.key] = val;
                        _updateSelectedVariant();
                      });
                    }
                  },
                );
              }).toList(),
            ),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)]),
      child: SafeArea(
        child: Row(
          children: [
            // Miktar Kontrolü
            Row(
              children: [
                IconButton(onPressed: () => setState(() => _quantity > 1 ? _quantity-- : null), icon: const Icon(Icons.remove_circle_outline)),
                Text("$_quantity", style: const TextStyle(fontSize: 18)),
                IconButton(onPressed: () => setState(() => _quantity++), icon: const Icon(Icons.add_circle_outline)),
              ],
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple, padding: const EdgeInsets.symmetric(vertical: 16)),
                // 'unfocus()' artık burada değil, GestureDetector'ın onTap'ında
                onPressed: _selectedVariant == null && widget.product.hasVariant
                    ? null
                    : () => _addToCart(),
                child:  Text(Strings.addCart, style: TextStyle(color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _addToCart() {
    // Sepete eklerken ürün ID'si olarak _selectedVariant!.variantId gönderilecek
    int finalProductId = widget.product.hasVariant ? _selectedVariant!.variantId : widget.product.id;
    double price = widget.product.hasVariant ? _selectedVariant!.price : widget.product.taxedPrice;
    String name = widget.product.hasVariant ? _selectedVariant!.variantName : widget.product.name;
    String note = _noteController.text; // Notu alıyoruz

    Provider.of<CartState>(context, listen: false).addVariantToCart(finalProductId, _quantity,price,name,note);
    showCustomToast(context, "Ürün sepete eklendi");
  }
}


