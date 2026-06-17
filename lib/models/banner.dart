class Banner {
  final int id;
  final String title;
  final String? subtitle;
  final String image;
  final String linkType;
  final int? linkId;
  final String? linkUrl;
  final bool status;
  final int sortOrder;
  final DateTime? startsAt;
  final DateTime? endsAt;

  Banner({
    required this.id,
    required this.title,
    this.subtitle,
    required this.image,
    this.linkType = 'none',
    this.linkId,
    this.linkUrl,
    this.status = true,
    this.sortOrder = 0,
    this.startsAt,
    this.endsAt,
  });

  factory Banner.fromJson(Map<String, dynamic> json) {
    return Banner(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      subtitle: json['subtitle'],
      image: json['image'] ?? '',
      linkType: json['link_type'] ?? 'none',
      linkId: json['link_id'],
      linkUrl: json['link_url'],
      status: json['status'] == 1 || json['status'] == true,
      sortOrder: json['sort_order'] ?? 0,
      startsAt: json['starts_at'] != null ? DateTime.tryParse(json['starts_at']) : null,
      endsAt: json['ends_at'] != null ? DateTime.tryParse(json['ends_at']) : null,
    );
  }

  String get imageUrl {
    if (image.isEmpty) return '';
    if (image.startsWith('http')) return image;
    return 'https://jewellery.turnkeyinfotech.live/storage/$image';
  }

  bool get hasLink => linkType != 'none';
}
