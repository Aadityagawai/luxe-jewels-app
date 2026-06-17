import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/bissi_provider.dart';
import '../models/bissi.dart';
import '../theme/app_theme.dart';
import '../utils/app_constants.dart';
import 'bissi_detail_screen.dart';
import 'bissi_payments_screen.dart';

class MyBissiScreen extends StatefulWidget {
  const MyBissiScreen({super.key});

  @override
  State<MyBissiScreen> createState() => _MyBissiScreenState();
}

class _MyBissiScreenState extends State<MyBissiScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    Future.microtask(() {
      Provider.of<BissiProvider>(context, listen: false).fetchMyMemberships();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.cream,
      appBar: AppBar(
        title: Text(AppConstants.myBhishi),
        backgroundColor: Colors.white,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppTheme.darkGold,
          unselectedLabelColor: Colors.grey,
          indicatorColor: AppTheme.darkGold,
          tabs: const [
            Tab(text: 'Active'),
            Tab(text: 'Pending'),
          ],
        ),
      ),
      body: Consumer<BissiProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.myMemberships.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          return TabBarView(
            controller: _tabController,
            children: [
              _buildMembershipList(provider.activeMemberships, 'No active memberships'),
              _buildMembershipList(provider.pendingMemberships, 'No pending requests'),
            ],
          );
        },
      ),
    );
  }

  Widget _buildMembershipList(List<BissiMember> memberships, String emptyMessage) {
    if (memberships.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.groups_outlined, size: 64, color: AppTheme.lightGold),
            const SizedBox(height: 16),
            Text(emptyMessage, style: const TextStyle(fontSize: 16, color: Colors.grey)),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => Provider.of<BissiProvider>(context, listen: false).fetchMyMemberships(),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: memberships.length,
        itemBuilder: (context, index) => _buildMembershipCard(memberships[index]),
      ),
    );
  }

  Widget _buildMembershipCard(BissiMember membership) {
    final bissi = membership.bissi;
    
    return GestureDetector(
      onTap: () {
        if (membership.isApproved) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => BissiPaymentsScreen(membership: membership),
            ),
          );
        } else {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => BissiDetailScreen(bissiId: membership.bissiId),
            ),
          );
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: membership.isApproved 
                    ? Colors.green.withOpacity(0.05) 
                    : Colors.orange.withOpacity(0.05),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: membership.isApproved ? Colors.green : Colors.orange,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: membership.isApproved
                          ? Text(
                              '#${membership.slotNumber}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            )
                          : const Icon(Icons.hourglass_empty, color: Colors.white),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          bissi?.title ?? AppConstants.bhishiGroupFallback,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          membership.statusDisplay,
                          style: TextStyle(
                            color: membership.isApproved ? Colors.green : Colors.orange,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right,
                    color: Colors.grey[400],
                  ),
                ],
              ),
            ),
            if (membership.isApproved && bissi != null)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _infoColumn('Monthly', '₹${bissi.monthlyAmount.toInt()}'),
                        _infoColumn('Duration', '${bissi.totalMonths} months'),
                        _infoColumn('Paid', '${membership.paidMonths} months'),
                      ],
                    ),
                    const SizedBox(height: 16),
                    LinearProgressIndicator(
                      value: bissi.totalMonths > 0 
                          ? membership.paidMonths / bissi.totalMonths 
                          : 0,
                      backgroundColor: Colors.grey[200],
                      valueColor: const AlwaysStoppedAnimation<Color>(Colors.green),
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Paid: ₹${membership.paidAmount?.toInt() ?? 0}',
                          style: const TextStyle(color: Colors.green, fontWeight: FontWeight.w600),
                        ),
                        Text(
                          'Pending: ₹${membership.pendingAmount?.toInt() ?? 0}',
                          style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                    if (membership.nextPayment != null) ...[
                      const Divider(height: 24),
                      Row(
                        children: [
                          const Icon(Icons.calendar_today, size: 16, color: Colors.orange),
                          const SizedBox(width: 8),
                          Text(
                            'Next: Month ${membership.nextPayment!.monthNumber} - ₹${membership.nextPayment!.amount.toInt()}',
                            style: const TextStyle(color: Colors.orange),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            if (membership.isPending)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, size: 16, color: Colors.grey),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Your request is pending admin approval',
                        style: TextStyle(color: Colors.grey[600], fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
            if (membership.isRejected && membership.rejectionReason != null)
              Container(
                padding: const EdgeInsets.all(16),
                color: Colors.red.withOpacity(0.05),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, size: 16, color: Colors.red),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Reason: ${membership.rejectionReason}',
                        style: const TextStyle(color: Colors.red, fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _infoColumn(String label, String value) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
      ],
    );
  }
}
