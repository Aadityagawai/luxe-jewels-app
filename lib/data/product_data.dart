import '../models/product.dart';

class ProductData {
  static List<Product> getAllProducts() {
    return [
      Product(
        id: '1',
        name: 'Royal Gold Necklace',
        description:
            'Exquisite handcrafted 22K gold necklace with intricate filigree work and diamond accents. This stunning piece features traditional motifs blended with modern elegance, perfect for weddings and special occasions.',
        price: 45999,
        originalPrice: 55999,
        image: 'assets/images/gold_necklace.png',
        category: 'Necklaces',
        rating: 4.8,
        reviewCount: 245,
        isFeatured: true,
      ),
      Product(
        id: '2',
        name: 'Solitaire Diamond Ring',
        description:
            'A breathtaking 1.5 carat diamond solitaire ring set in platinum. VVS1 clarity with excellent cut grade that delivers maximum brilliance and fire. The perfect symbol of eternal love.',
        price: 125999,
        originalPrice: 149999,
        image: 'assets/images/diamond_ring.png',
        category: 'Rings',
        rating: 4.9,
        reviewCount: 189,
        isFeatured: true,
      ),
      Product(
        id: '3',
        name: 'Heritage Gold Bangle',
        description:
            'Traditional 22K gold bangle adorned with rubies and emeralds in an intricate Mughal-inspired pattern. Each stone is hand-set by master artisans, ensuring unmatched quality and beauty.',
        price: 38999,
        originalPrice: 45999,
        image: 'assets/images/gold_bangle.png',
        category: 'Bangles',
        rating: 4.7,
        reviewCount: 312,
        isFeatured: true,
      ),
      Product(
        id: '4',
        name: 'Pearl Drop Earrings',
        description:
            'Elegant South Sea pearl drop earrings with 18K gold and diamond accents. These timeless pieces feature lustrous white pearls with a beautiful orient, creating a sophisticated and refined look.',
        price: 22999,
        originalPrice: 28999,
        image: 'assets/images/pearl_earrings.png',
        category: 'Earrings',
        rating: 4.6,
        reviewCount: 178,
        isFeatured: false,
      ),
      Product(
        id: '5',
        name: 'Ruby Heart Pendant',
        description:
            'A magnificent Burmese ruby pendant surrounded by a halo of brilliant diamonds, set in 18K rose gold. The rich pigeon-blood red ruby weighs 2.3 carats and comes with a GIA certification.',
        price: 67999,
        originalPrice: 79999,
        image: 'assets/images/ruby_pendant.png',
        category: 'Pendants',
        rating: 4.8,
        reviewCount: 156,
        isFeatured: true,
      ),
      Product(
        id: '6',
        name: 'Emerald Tennis Bracelet',
        description:
            'Luxurious tennis bracelet featuring 15 natural Colombian emeralds totaling 8 carats, set in 18K yellow gold with diamond spacers. A statement piece that exudes opulence and grandeur.',
        price: 89999,
        originalPrice: 110999,
        image: 'assets/images/emerald_bracelet.png',
        category: 'Bracelets',
        rating: 4.9,
        reviewCount: 98,
        isFeatured: true,
      ),
      Product(
        id: '7',
        name: 'Kundan Bridal Necklace',
        description:
            'Magnificent kundan bridal necklace set handcrafted with uncut diamonds, rubies, and pearls in 24K gold. This showstopper piece is inspired by royal Rajasthani jewelry traditions.',
        price: 155999,
        originalPrice: 189999,
        image: 'assets/images/gold_necklace.png',
        category: 'Necklaces',
        rating: 5.0,
        reviewCount: 67,
        isFeatured: true,
      ),
      Product(
        id: '8',
        name: 'Platinum Eternity Band',
        description:
            'Stunning platinum eternity band featuring 2.5 carats of round brilliant cut diamonds in a shared prong setting. Perfect as a wedding band or anniversary gift.',
        price: 95999,
        originalPrice: 115999,
        image: 'assets/images/diamond_ring.png',
        category: 'Rings',
        rating: 4.7,
        reviewCount: 143,
        isFeatured: false,
      ),
      Product(
        id: '9',
        name: 'Gold Temple Bangle Set',
        description:
            'Set of 4 exquisite temple-design bangles in 22K gold, featuring Lakshmi motifs and traditional South Indian temple art. Each bangle weighs approximately 25 grams.',
        price: 199999,
        originalPrice: 235999,
        image: 'assets/images/gold_bangle.png',
        category: 'Bangles',
        rating: 4.8,
        reviewCount: 201,
        isFeatured: false,
      ),
      Product(
        id: '10',
        name: 'Chandbali Pearl Earrings',
        description:
            'Classic Chandbali earrings featuring South Sea pearls, uncut diamonds, and delicate gold filigree work. These heirloom-quality earrings are perfect for festive occasions.',
        price: 34999,
        originalPrice: 42999,
        image: 'assets/images/pearl_earrings.png',
        category: 'Earrings',
        rating: 4.5,
        reviewCount: 225,
        isFeatured: false,
      ),
      Product(
        id: '11',
        name: 'Rose Gold Ruby Ring',
        description:
            'Elegant rose gold ring featuring a 1.8 carat oval Burmese ruby flanked by tapered baguette diamonds. The warm rose gold complements the rich red of the ruby beautifully.',
        price: 54999,
        originalPrice: 65999,
        image: 'assets/images/ruby_pendant.png',
        category: 'Rings',
        rating: 4.6,
        reviewCount: 89,
        isFeatured: false,
      ),
      Product(
        id: '12',
        name: 'Diamond Mangalsutra',
        description:
            'Modern diamond mangalsutra in 18K gold featuring a stunning diamond pendant with black beads chain. This contemporary design bridges tradition and modern style perfectly.',
        price: 42999,
        originalPrice: 52999,
        image: 'assets/images/emerald_bracelet.png',
        category: 'Pendants',
        rating: 4.7,
        reviewCount: 334,
        isFeatured: false,
      ),
    ];
  }

  static List<String> getCategories() {
    return [
      'All',
      'Necklaces',
      'Rings',
      'Bangles',
      'Earrings',
      'Pendants',
      'Bracelets',
    ];
  }

  static List<Product> getFeaturedProducts() {
    return getAllProducts().where((p) => p.isFeatured).toList();
  }

  static List<Product> getProductsByCategory(String category) {
    if (category == 'All') return getAllProducts();
    return getAllProducts().where((p) => p.category == category).toList();
  }
}
