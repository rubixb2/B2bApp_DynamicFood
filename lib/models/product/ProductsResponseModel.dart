class ProductsResponseModel {
  final int id;
  final String name;
  final String imageUrl;
  final String barcode;
  final String bigImageUrl;
  final int categId;
  final double stockCount;
  final double listPrice;
  final double unitPrice;
  final String listPriceText;
  final String unitPriceText;
  final double vatPrice;
  final String vatPriceText;
  final double taxedPrice;
  final String taxedPriceText;
  final String description;
  final bool hasVariant;
  final int templateProductId;
  final int palletCount;

  ProductsResponseModel({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.barcode,
    required this.bigImageUrl,
    required this.categId,
    required this.stockCount,
    required this.listPrice,
    required this.unitPrice,
    required this.listPriceText,
    required this.unitPriceText,
    required this.vatPrice,
    required this.vatPriceText,
    required this.taxedPrice,
    required this.taxedPriceText,
    required this.palletCount,
    required this.description,
    required this.hasVariant,
    required this.templateProductId,
  });

  factory ProductsResponseModel.fromJson(Map<String, dynamic> json) {
    return ProductsResponseModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? '',
      imageUrl: json['image_url'] as String? ?? '',
      barcode: json['barcode'] as String? ?? '',
      bigImageUrl: json['big_image_url'] as String? ?? '',
      categId: (json['categ_id'] as num?)?.toInt() ?? 0,
      stockCount: (json['stock_count'] as num?)?.toDouble() ?? 0.0,
      listPrice: (json['list_price'] as num?)?.toDouble() ?? 0.0,
      unitPrice: (json['unit_price'] as num?)?.toDouble() ?? 0.0,
      listPriceText: json['list_price_text'] as String? ?? '',
      unitPriceText: json['unit_price_text'] as String? ?? '',
      vatPrice: (json['vat_price'] as num?)?.toDouble() ?? 0.0,
      vatPriceText: json['vat_price_text'] as String? ?? '',
      taxedPrice: (json['taxed_price'] as num?)?.toDouble() ?? 0.0,
      taxedPriceText: json['taxed_price_text'] as String? ?? '',
      palletCount: (json['pallet_count'] as num?)?.toInt() ?? 0,
      description: json['description'] as String? ?? '',
      hasVariant: json['has_variant'] as bool? ?? false,
      templateProductId: (json['product_templateId'] as num?)?.toInt() ?? 0,
    );
  }
}