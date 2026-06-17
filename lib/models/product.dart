class Product {
  final int id;
  final int categoryId;
  final int? subcategoryId;
  final String name;
  final String? description;
  final double price;
  final double? discountPrice;
  final int stock;
  final String? image;
  final List<String>? images;
  final bool status;
  final bool isFeatured;
  final String? sku;
  final double? weight;
  final String? material;
  final Category? category;
  final SubCategory? subcategory;
  int quantity;

  Product({
    required this.id,
    required this.categoryId,
    this.subcategoryId,
    required this.name,
    this.description,
    required this.price,
    this.discountPrice,
    required this.stock,
    this.image,
    this.images,
    this.status = true,
    this.isFeatured = false,
    this.sku,
    this.weight,
    this.material,
    this.category,
    this.subcategory,
    this.quantity = 1,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: _parseInt(json['id']),
      categoryId: _parseInt(json['category_id']),
      subcategoryId: json['subcategory_id'] != null ? _parseInt(json['subcategory_id']) : null,
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString(),
      price: _parseDouble(json['price']),
      discountPrice: json['discount_price'] != null ? _parseDouble(json['discount_price']) : null,
      stock: _parseInt(json['stock']),
      image: json['image'],
      images: json['images'] != null ? List<String>.from(json['images']) : null,
      status: json['status'] == 1 || json['status'] == true,
      isFeatured: json['is_featured'] == 1 || json['is_featured'] == true,
      sku: json['sku'],
      weight: json['weight'] != null ? _parseDouble(json['weight']) : null,
      material: json['material'],
      category: json['category'] != null ? Category.fromJson(json['category']) : null,
      subcategory: json['subcategory'] != null ? SubCategory.fromJson(json['subcategory']) : null,
    );
  }

  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    return int.tryParse(value.toString()) ?? 0;
  }

  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0.0;
  }

  double get displayPrice => discountPrice ?? price;
  
  bool get hasDiscount => discountPrice != null && discountPrice! < price;
  
  double get discountPercentage {
    if (!hasDiscount) return 0;
    return ((price - discountPrice!) / price * 100).roundToDouble();
  }

  bool get isInStock => stock > 0;

  String get imageUrl {
    if (image == null || image!.isEmpty) return '';
    if (image!.startsWith('http')) return image!;
    return 'https://jewellery.turnkeyinfotech.live/storage/$image';
  }

  Product copyWith({int? quantity}) {
    return Product(
      id: id,
      categoryId: categoryId,
      subcategoryId: subcategoryId,
      name: name,
      description: description,
      price: price,
      discountPrice: discountPrice,
      stock: stock,
      image: image,
      images: images,
      status: status,
      isFeatured: isFeatured,
      sku: sku,
      weight: weight,
      material: material,
      category: category,
      subcategory: subcategory,
      quantity: quantity ?? this.quantity,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category_id': categoryId,
      'subcategory_id': subcategoryId,
      'name': name,
      'description': description,
      'price': price,
      'discount_price': discountPrice,
      'stock': stock,
      'image': image,
    };
  }
}

class Category {
  final int id;
  final String name;
  final String? image;
  final String? description;
  final bool status;
  final List<SubCategory>? subcategories;

  Category({
    required this.id,
    required this.name,
    this.image,
    this.description,
    this.status = true,
    this.subcategories,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: Product._parseInt(json['id']),
      name: json['name']?.toString() ?? '',
      image: json['image'],
      description: json['description'],
      status: json['status'] == 1 || json['status'] == true,
      subcategories: json['subcategories'] != null
          ? (json['subcategories'] as List).map((i) => SubCategory.fromJson(i)).toList()
          : null,
    );
  }

  String get imageUrl {
    if (image == null || image!.isEmpty) return '';
    if (image!.startsWith('http')) return image!;
    return 'https://jewellery.turnkeyinfotech.live/storage/$image';
  }
}

class SubCategory {
  final int id;
  final int categoryId;
  final String name;
  final String? image;
  final String? description;
  final bool status;

  SubCategory({
    required this.id,
    required this.categoryId,
    required this.name,
    this.image,
    this.description,
    this.status = true,
  });

  factory SubCategory.fromJson(Map<String, dynamic> json) {
    return SubCategory(
      id: Product._parseInt(json['id']),
      categoryId: Product._parseInt(json['category_id']),
      name: json['name']?.toString() ?? '',
      image: json['image'],
      description: json['description'],
      status: json['status'] == 1 || json['status'] == true,
    );
  }

  String get imageUrl {
    if (image == null || image!.isEmpty) return '';
    if (image!.startsWith('http')) return image!;
    return 'https://jewellery.turnkeyinfotech.live/storage/$image';
  }
}
