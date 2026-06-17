class Category {
  final int id;
  final String name;
  final String? image;
  final String? description;
  final bool status;
  final int? sortOrder;
  final List<SubCategory>? subcategories;

  Category({
    required this.id,
    required this.name,
    this.image,
    this.description,
    this.status = true,
    this.sortOrder,
    this.subcategories,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      name: json['name']?.toString() ?? '',
      image: json['image']?.toString(),
      description: json['description']?.toString(),
      status: json['status'] == 1 || json['status'] == '1' || json['status'] == true || json['status'] == 'true',
      sortOrder: json['sort_order'] != null ? int.tryParse(json['sort_order'].toString()) : null,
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
      id: int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      categoryId: int.tryParse(json['category_id']?.toString() ?? '0') ?? 0,
      name: json['name']?.toString() ?? '',
      image: json['image']?.toString(),
      description: json['description']?.toString(),
      status: json['status'] == 1 || json['status'] == '1' || json['status'] == true || json['status'] == 'true',
    );
  }

  String get imageUrl {
    if (image == null || image!.isEmpty) return '';
    if (image!.startsWith('http')) return image!;
    return 'https://jewellery.turnkeyinfotech.live/storage/$image';
  }
}
