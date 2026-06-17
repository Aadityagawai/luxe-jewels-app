import 'package:flutter/material.dart';
import '../providers/cart_provider.dart';
import '../theme/app_theme.dart';

class BookingConfirmationScreen extends StatefulWidget {
  final CartProvider cartProvider;
  final double totalAmount;

  const BookingConfirmationScreen({
    super.key,
    required this.cartProvider,
    required this.totalAmount,
  });

  @override
  State<BookingConfirmationScreen> createState() =>
      _BookingConfirmationScreenState();
}

class _BookingConfirmationScreenState extends State<BookingConfirmationScreen>
    with TickerProviderStateMixin {
  late AnimationController _checkController;
  late AnimationController _contentController;
  late Animation<double> _checkScale;
  late Animation<double> _contentOpacity;
  bool _orderPlaced = false;
  int _selectedPayment = 0;

  final _nameController = TextEditingController(text: 'Divya');
  final _phoneController = TextEditingController(text: '+91 9876543210');
  final _addressController = TextEditingController(text: '123, Gold Street, Mumbai - 400001');

  final List<Map<String, dynamic>> _paymentMethods = [
    {'name': 'Credit/Debit Card', 'icon': Icons.credit_card, 'subtitle': '•••• 4589'},
    {'name': 'UPI Payment', 'icon': Icons.phone_android, 'subtitle': 'Pay via UPI'},
    {'name': 'Cash on Delivery', 'icon': Icons.money, 'subtitle': 'Pay when delivered'},
    {'name': 'Net Banking', 'icon': Icons.account_balance, 'subtitle': 'All major banks'},
  ];

  @override
  void initState() {
    super.initState();
    _checkController = AnimationController(duration: const Duration(milliseconds: 800), vsync: this);
    _contentController = AnimationController(duration: const Duration(milliseconds: 600), vsync: this);
    _checkScale = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _checkController, curve: Curves.elasticOut));
    _contentOpacity = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _contentController, curve: Curves.easeIn));
  }

  @override
  void dispose() {
    _checkController.dispose();
    _contentController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  void _placeOrder() {
    setState(() => _orderPlaced = true);
    _checkController.forward().then((_) => _contentController.forward());
    widget.cartProvider.clearCart();
  }

  @override
  Widget build(BuildContext context) {
    if (_orderPlaced) return _buildOrderSuccess(context);
    return _buildCheckoutForm(context);
  }

  Widget _buildCheckoutForm(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.cream,
      appBar: AppBar(title: const Text('Checkout'), backgroundColor: Colors.white),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildSection(Icons.location_on_outlined, 'Delivery Address', Column(
              children: [
                _buildTextField('Full Name', _nameController, Icons.person_outline),
                const SizedBox(height: 12),
                _buildTextField('Phone', _phoneController, Icons.phone_outlined),
                const SizedBox(height: 12),
                _buildTextField('Address', _addressController, Icons.home_outlined, maxLines: 2),
              ],
            )),
            const SizedBox(height: 24),
            _buildSection(Icons.shopping_bag_outlined, 'Order Summary', Column(
              children: widget.cartProvider.items.map((item) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: item.image != null
                          ? Image.network('https://jewellery.turnkeyinfotech.live/storage/${item.image}', width: 50, height: 50, fit: BoxFit.cover)
                          : Container(width: 50, height: 50, color: Colors.grey[200]),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis)),
                    Text('₹${(item.displayPrice * item.quantity).toInt()}', style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.darkGold)),
                  ],
                ),
              )).toList(),
            )),
            const SizedBox(height: 24),
            _buildSection(Icons.payment_outlined, 'Payment Method', Column(
              children: List.generate(_paymentMethods.length, (index) => _buildPaymentOption(index)),
            )),
            const SizedBox(height: 24),
            _buildTotalCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(IconData icon, String title, Widget child) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [Icon(icon, color: AppTheme.darkGold), const SizedBox(width: 8), Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))]),
        const SizedBox(height: 12),
        Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)]), child: child),
      ],
    );
  }

  Widget _buildPaymentOption(int index) {
    bool isSelected = _selectedPayment == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedPayment = index),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isSelected ? AppTheme.darkGold : Colors.grey[200]!, width: isSelected ? 2 : 1),
        ),
        child: Row(
          children: [
            Icon(_paymentMethods[index]['icon'], color: isSelected ? AppTheme.darkGold : Colors.grey),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(_paymentMethods[index]['name'], style: TextStyle(fontWeight: FontWeight.bold, color: isSelected ? AppTheme.deepBrown : Colors.grey)), Text(_paymentMethods[index]['subtitle'], style: const TextStyle(fontSize: 12, color: Colors.grey))])),
            Radio(value: index, groupValue: _selectedPayment, onChanged: (v) => setState(() => _selectedPayment = v as int), activeColor: AppTheme.darkGold),
          ],
        ),
      ),
    );
  }

  Widget _buildTotalCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)]),
      child: Column(
        children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Total Amount', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)), Text('₹${widget.totalAmount.toInt()}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AppTheme.darkGold))]),
          const SizedBox(height: 20),
          SizedBox(width: double.infinity, child: ElevatedButton(onPressed: _placeOrder, style: ElevatedButton.styleFrom(backgroundColor: AppTheme.darkGold, padding: const EdgeInsets.symmetric(vertical: 16)), child: const Text('PLACE ORDER', style: TextStyle(fontWeight: FontWeight.bold)))),
        ],
      ),
    );
  }

  Widget _buildOrderSuccess(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: FadeTransition(
          opacity: _contentOpacity,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ScaleTransition(scale: _checkScale, child: const Icon(Icons.check_circle, size: 100, color: Colors.green)),
              const SizedBox(height: 24),
              const Text('Order Confirmed!', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
              const SizedBox(height: 40),
              ElevatedButton(onPressed: () => Navigator.popUntil(context, (r) => r.isFirst), child: const Text('CONTINUE SHOPPING')),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController ctrl, IconData icon, {int maxLines = 1}) {
    return TextField(controller: ctrl, maxLines: maxLines, decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon, color: AppTheme.darkGold), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))));
  }
}
