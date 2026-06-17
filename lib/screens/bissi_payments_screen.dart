import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/bissi_provider.dart';
import '../models/bissi.dart';
import '../theme/app_theme.dart';
import '../utils/app_constants.dart';

class BissiPaymentsScreen extends StatefulWidget {
  final BissiMember membership;
  
  const BissiPaymentsScreen({super.key, required this.membership});

  @override
  State<BissiPaymentsScreen> createState() => _BissiPaymentsScreenState();
}

class _BissiPaymentsScreenState extends State<BissiPaymentsScreen> {
  List<BissiPayment> _payments = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPayments();
  }

  Future<void> _loadPayments() async {
    setState(() => _isLoading = true);
    
    final provider = Provider.of<BissiProvider>(context, listen: false);
    final payments = await provider.fetchMemberPayments(widget.membership.id);
    
    if (mounted) {
      setState(() {
        _payments = payments;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bissi = widget.membership.bissi;
    final paidCount = _payments.where((p) => p.isPaid).length;
    final totalMonths = bissi?.totalMonths ?? 0;
    final paidAmount = _payments.where((p) => p.isPaid).fold(0.0, (sum, p) => sum + p.amount);
    final totalAmount = bissi?.totalAmount ?? 0;

    return Scaffold(
      backgroundColor: AppTheme.cream,
      appBar: AppBar(
        title: const Text('Payment History'),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadPayments,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSummaryCard(bissi, paidCount, totalMonths, paidAmount, totalAmount),
                      const SizedBox(height: 24),
                      const Text(
                        'Payment Schedule',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.deepBrown,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ..._payments.map((payment) => _buildPaymentItem(payment)),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  Widget _buildSummaryCard(bissi, int paidCount, int totalMonths, double paidAmount, double totalAmount) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.deepBrown, AppTheme.warmBrown],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    bissi?.title ?? AppConstants.bhishiLabel,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Slot #${widget.membership.slotNumber}',
                    style: TextStyle(color: Colors.white.withOpacity(0.8)),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$paidCount/$totalMonths paid',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          LinearProgressIndicator(
            value: totalMonths > 0 ? paidCount / totalMonths : 0,
            backgroundColor: Colors.white.withOpacity(0.3),
            valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primaryGold),
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _summaryItem('Paid', '₹${paidAmount.toInt()}', Colors.green),
              ),
              Expanded(
                child: _summaryItem('Remaining', '₹${(totalAmount - paidAmount).toInt()}', Colors.orange),
              ),
              Expanded(
                child: _summaryItem('Total', '₹${totalAmount.toInt()}', Colors.white),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildPaymentItem(BissiPayment payment) {
    Color statusColor;
    IconData statusIcon;

    switch (payment.status) {
      case 'paid':
        statusColor = Colors.green;
        statusIcon = Icons.check_circle;
        break;
      case 'overdue':
        statusColor = Colors.red;
        statusIcon = Icons.warning;
        break;
      default:
        statusColor = Colors.orange;
        statusIcon = Icons.schedule;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8)],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: statusColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(
              '${payment.monthNumber}',
              style: TextStyle(
                color: statusColor,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ),
        ),
        title: Text(
          'Month ${payment.monthNumber}',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            if (payment.dueDate != null)
              Text(
                'Due: ${payment.dueDate!.toString().split(' ')[0]}',
                style: TextStyle(color: Colors.grey[600], fontSize: 12),
              ),
            if (payment.paidDate != null)
              Text(
                'Paid: ${payment.paidDate!.toString().split(' ')[0]}',
                style: const TextStyle(color: Colors.green, fontSize: 12),
              ),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '₹${payment.amount.toInt()}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(statusIcon, size: 14, color: statusColor),
                const SizedBox(width: 4),
                Text(
                  payment.statusDisplay,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
