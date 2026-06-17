class AppConstants {
  static const String appName = 'Luxe Jewels';
  
  static const String baseUrl = 'https://jewellery.turnkeyinfotech.live/api';
  static const String storageUrl = 'https://jewellery.turnkeyinfotech.live/storage';

  // Auth Endpoints
  static const String login = '/login';
  static const String register = '/register';
  static const String logout = '/logout';
  static const String profile = '/profile';
  static const String changePassword = '/change-password';

  // Product Endpoints
  static const String home = '/home';
  static const String categories = '/categories';
  static const String subcategories = '/subcategories';
  static const String products = '/products';
  static const String featuredProducts = '/products/featured';
  static const String banners = '/banners';

  // Order Endpoints
  static const String orders = '/orders';
  static const String myOrders = '/my-orders';

  // Bhishi (user-facing; API routes remain /bissi)
  static const String bhishiLabel = 'Bhishi';
  static const String bhishiGroups = 'Bhishi Groups';
  static const String myBhishi = 'My Bhishi';
  static const String browseBhishi = 'Browse Bhishi';
  static const String joinBhishiScheme = 'Join Bhishi Scheme';
  static const String joinBhishi = 'Join Bhishi';
  static const String noBhishiGroups = 'No Bhishi groups available';
  static const String bhishiNotFound = 'Bhishi not found';
  static const String bhishiGroupFallback = 'Bhishi Group';

  // Bissi API Endpoints
  static const String bissi = '/bissi';
  static const String myBissiMemberships = '/bissi/my/memberships';

  // Notifications
  static const String notifications = '/notifications';

  // Currency
  static const String currencySymbol = '₹';
  static const String currencyCode = 'INR';
}
