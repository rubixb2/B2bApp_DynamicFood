import 'package:flutter/material.dart';
import 'package:odoosaleapp/shared/CartState.dart';
import 'package:provider/provider.dart';
import '../models/product/ProductsResponseModel.dart';
import '../models/product/VariantResponseModel.dart';
import '../services/ProductService.dart';
import 'helpers/FlushBar.dart';
import 'helpers/SessionManager.dart';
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

    return Scaffold(
      appBar: AppBar(title: Text(widget.product.name)),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Resim Alanı
                  Center(
                    child: Image.network(
                      _selectedVariant?.imageUrl ?? widget.product.imageUrl,
                      height: 250,
                      errorBuilder: (context, _, __) => const Icon(Icons.image, size: 100),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Fiyat
                  Text(
                    "${SessionManager().b2bCurrency}${displayPrice.toStringAsFixed(2)}",
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.indigo),
                  ),
                  const Divider(),

                  // Varyant Seçenekleri (Dinamik)
                  if (widget.product.hasVariant) _buildVariantSelectors(),

                  const SizedBox(height: 20),
                  Text(widget.product.description),
                ],
              ),
            ),
          ),
          _buildBottomBar(),
        ],
      ),
    );
  }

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
                onPressed: _selectedVariant == null && widget.product.hasVariant
                    ? null
                    : () => _addToCart(),
                child: const Text("SEPETE EKLE", style: TextStyle(color: Colors.white)),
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

    Provider.of<CartState>(context, listen: false).addVariantToCart(finalProductId, _quantity,price,name);
    showCustomToast(context, "Ürün sepete eklendi");
  }
}