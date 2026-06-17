import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/bissi_provider.dart';
import '../providers/auth_provider.dart';
import '../models/bissi.dart';
import '../theme/app_theme.dart';
import '../utils/app_constants.dart';

class BissiDetailScreen extends StatefulWidget {
  final int bissiId;
  
  const BissiDetailScreen({super.key, required this.bissiId});

  @override
  State<BissiDetailScreen> createState() => _BissiDetailScreenState();
}

class _BissiDetailScreenState extends State<BissiDetailScreen> with SingleTickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    );

    Future.microtask(() {
      Provider.of<BissiProvider>(context, listen: false)
          .fetchBissiDetail(widget.bissiId)
          .then((_) {
        if (mounted) {
          _fadeController.forward();
        }
      });
    });
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.cream,
      body: Consumer<BissiProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.selectedBissi == null) {
            return const Center(
              child: CircularProgressIndicator(color: AppTheme.primaryGold),
            );
          }

          final bissi = provider.selectedBissi;
          if (bissi == null) {
            return Center(
              child: Text(
                AppConstants.bhishiNotFound,
                style: const TextStyle(color: AppTheme.deepBrown, fontSize: 16),
              ),
            );
          }

          final membership = provider.selectedMembership;

          return FadeTransition(
            opacity: _fadeAnimation,
            child: CustomScrollView(
              slivers: [
                SliverAppBar(
                  expandedHeight: 220,
                  pinned: true,
                  leading: CircleAvatar(
                    backgroundColor: Colors.white.withOpacity(0.9),
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back, color: AppTheme.deepBrown),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  flexibleSpace: FlexibleSpaceBar(
                    background: bissi.imageUrl.isNotEmpty
                        ? Image.network(bissi.imageUrl, fit: BoxFit.cover)
                        : Container(
                            color: AppTheme.lightGold,
                            child: const Center(
                              child: Icon(Icons.groups, size: 72, color: AppTheme.primaryGold),
                            ),
                          ),
                  ),
                  backgroundColor: AppTheme.deepBrown,
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                bissi.title,
                                style: const TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.deepBrown,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                color: bissi.hasAvailableSlots
                                    ? Colors.green.withOpacity(0.12)
                                    : Colors.red.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(30),
                                border: Border.all(
                                  color: bissi.hasAvailableSlots ? Colors.green : Colors.red,
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                bissi.statusLabel,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  color: bissi.hasAvailableSlots ? Colors.green : Colors.red,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (bissi.description != null) ...[
                          const SizedBox(height: 14),
                          Text(
                            bissi.description!,
                            style: TextStyle(
                              color: Colors.grey[800],
                              fontSize: 15,
                              height: 1.6,
                            ),
                          ),
                        ],
                        const SizedBox(height: 24),
                        _buildStatsCard(bissi),
                        const SizedBox(height: 20),
                        _buildSlotProgress(bissi),
                        if (membership != null) ...[
                          const SizedBox(height: 24),
                          _buildMembershipStatus(membership),
                          const SizedBox(height: 24),
                          _buildPaymentsList(membership),
                        ],
                        // Added padding to ensure no content is hidden underneath the bottom navigation bar
                        const SizedBox(height: 120),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 15,
                offset: const Offset(0, -5),
              ),
            ],
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Consumer2<BissiProvider, AuthProvider>(
            builder: (context, bissiProvider, authProvider, child) {
              final bissi = bissiProvider.selectedBissi;
              final membership = bissiProvider.selectedMembership;

              if (bissi == null) return const SizedBox.shrink();

              if (!authProvider.isLoggedIn) {
                return ElevatedButton(
                  onPressed: () => Navigator.pushNamed(context, '/login'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.darkGold,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.login, size: 20),
                      SizedBox(width: 8),
                      Text('Login to Join', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ],
                  ),
                );
              }

              if (membership != null) {
                if (membership.isPending) {
                  return Container(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.orange.withOpacity(0.5)),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.hourglass_empty, color: Colors.orange),
                        SizedBox(width: 8),
                        Text(
                          'Request Pending Approval',
                          style: TextStyle(
                            color: Colors.orange,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  );
                }
                
                // Active or other states: no join action needed, display active status pill
                return Container(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.green.withOpacity(0.5)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.check_circle, color: Colors.green),
                      const SizedBox(width: 8),
                      Text(
                        'Joined - Slot #${membership.slotNumber ?? "N/A"}',
                        style: const TextStyle(
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                );
              }

              if (!bissi.hasAvailableSlots) {
                return Container(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    color: Colors.grey.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Center(
                    child: Text(
                      'No Slots Available',
                      style: TextStyle(
                        color: Colors.grey,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                );
              }

              return ElevatedButton(
                onPressed: bissiProvider.isLoading ? null : () => _joinBissi(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.darkGold,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: bissiProvider.isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_circle_outline, size: 20),
                          SizedBox(width: 8),
                          Text('Request to Join Group', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        ],
                      ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildStatsCard(Bissi bissi) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10)],
      ),
      child: Row(
        children: [
          _statItem('Monthly', '₹${bissi.monthlyAmount.toInt()}', Icons.currency_rupee),
          _divider(),
          _statItem('Duration', '${bissi.totalMonths} mo', Icons.calendar_today),
          _divider(),
          _statItem('Total Pool', '₹${bissi.totalAmount.toInt()}', Icons.account_balance_wallet),
        ],
      ),
    );
  }

  Widget _statItem(String label, String value, IconData icon) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: AppTheme.primaryGold, size: 26),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.deepBrown),
          ),
          const SizedBox(height: 2),
          Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
        ],
      ),
    );
  }

  Widget _divider() {
    return Container(height: 40, width: 1, color: Colors.grey[200]);
  }

  Widget _buildSlotProgress(Bissi bissi) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Group Availability',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.deepBrown),
              ),
              Text(
                '${bissi.occupiedSlots}/${bissi.totalSlots} Slots',
                style: const TextStyle(color: AppTheme.darkGold, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: bissi.fillPercentage / 100,
            backgroundColor: Colors.grey[100],
            valueColor: AlwaysStoppedAnimation<Color>(
              bissi.hasAvailableSlots ? AppTheme.primaryGold : Colors.red,
            ),
            minHeight: 10,
            borderRadius: BorderRadius.circular(5),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${bissi.availableSlots} remaining',
                style: TextStyle(color: Colors.grey[600], fontSize: 13),
              ),
              Text(
                '${bissi.fillPercentage.toInt()}% Filled',
                style: TextStyle(color: Colors.grey[600], fontSize: 13),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMembershipStatus(BissiMember membership) {
    final bool isApproved = membership.isApproved;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isApproved ? Colors.green.withOpacity(0.05) : Colors.orange.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isApproved ? Colors.green.withOpacity(0.3) : Colors.orange.withOpacity(0.3),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isApproved ? Icons.check_circle : Icons.hourglass_empty,
                color: isApproved ? Colors.green : Colors.orange,
                size: 24,
              ),
              const SizedBox(width: 8),
              Text(
                membership.statusDisplay,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: isApproved ? Colors.green : Colors.orange,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Assigned Slot', style: TextStyle(color: Colors.grey, fontSize: 12)),
                  const SizedBox(height: 4),
                  Text(
                    membership.slotNumber != null ? 'Slot #${membership.slotNumber}' : 'TBD',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.deepBrown),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text('Joined On', style: TextStyle(color: Colors.grey, fontSize: 12)),
                  const SizedBox(height: 4),
                  Text(
                    membership.approvedAt != null 
                      ? membership.approvedAt!.toString().split(' ')[0] 
                      : (membership.joinedAt != null ? membership.joinedAt!.toString().split(' ')[0] : 'N/A'),
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.deepBrown),
                  ),
                ],
              ),
            ],
          ),
          if (isApproved) ...[
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Divider(),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Total Paid', style: TextStyle(color: Colors.grey, fontSize: 12)),
                    const SizedBox(height: 4),
                    Text(
                      '₹${membership.paidAmount?.toInt() ?? 0}',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.green),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text('Paid Months', style: TextStyle(color: Colors.grey, fontSize: 12)),
                    const SizedBox(height: 4),
                    Text(
                      '${membership.paidMonths} Months',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.deepBrown),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPaymentsList(BissiMember membership) {
    final payments = membership.payments;
    if (payments == null || payments.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Installments & Payments',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.deepBrown),
        ),
        const SizedBox(height: 12),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: payments.length,
          itemBuilder: (context, index) {
            final payment = payments[index];
            final bool isPaid = payment.isPaid;
            final bool isOverdue = payment.isOverdue;

            Color statusColor = Colors.orange;
            IconData statusIcon = Icons.pending_actions;
            if (isPaid) {
              statusColor = Colors.green;
              statusIcon = Icons.check_circle_outline;
            } else if (isOverdue) {
              statusColor = Colors.red;
              statusIcon = Icons.error_outline;
            }

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 8)],
                border: Border.all(
                  color: isPaid ? Colors.green.withOpacity(0.15) : (isOverdue ? Colors.red.withOpacity(0.15) : Colors.grey.withOpacity(0.1)),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(statusIcon, color: statusColor, size: 20),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Month ${payment.monthNumber}',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppTheme.deepBrown),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          payment.dueDate != null
                              ? 'Due: ${payment.dueDate!.toString().split(' ')[0]}'
                              : 'Due: N/A',
                          style: TextStyle(color: Colors.grey[600], fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '₹${payment.amount.toInt()}',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.deepBrown),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        payment.statusDisplay,
                        style: TextStyle(
                          color: statusColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  Future<void> _joinBissi(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppConstants.joinBhishi),
        content: const Text(
          'Your request will be sent to the admin for approval. Do you want to proceed?',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.darkGold),
            child: const Text('Submit Request'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final provider = Provider.of<BissiProvider>(context, listen: false);
      final success = await provider.joinBissi(widget.bissiId);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              success
                  ? 'Request submitted! Please wait for admin approval.'
                  : provider.error ?? 'Failed to submit request',
            ),
            backgroundColor: success ? Colors.green : Colors.red,
          ),
        );
      }
    }
  }
}
