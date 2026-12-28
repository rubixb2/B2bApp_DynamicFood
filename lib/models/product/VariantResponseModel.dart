class VariantResponseModel {
  final int variantId;
  final String variantName;
  final String? variantDescription;
  final String? imageUrl;
  final double price;
  final double? stcck;
  final List<VariantAttribute> attributes;

  VariantResponseModel({
    required this.variantId,
    required this.variantName,
    required this.variantDescription,
    this.imageUrl,
    required this.price,
    required this.stcck,
    required this.attributes,
  });

  factory VariantResponseModel.fromJson(Map<String, dynamic> json) {
    return VariantResponseModel(
      variantId: json['VariantId'],
      variantName: json['VariantName'],
      variantDescription: json['VariantDescription'],
      stcck: json['Stock'] ?? 0,
      imageUrl: json['ImageUrl'],
      price: json['Price'].toDouble(),
      attributes: (json['Attributes'] as List)
          .map((i) => VariantAttribute.fromJson(i))
          .toList(),
    );
  }
}

class VariantAttribute {
  final int attributeId;
  final String attributeName;
  final String valueName;

  VariantAttribute({
    required this.attributeId,
    required this.attributeName,
    required this.valueName,
  });

  factory VariantAttribute.fromJson(Map<String, dynamic> json) {
    return VariantAttribute(
      attributeId: json['AttributeId'],
      attributeName: json['AttributeName'],
      valueName: json['ValueName'],
    );
  }
}