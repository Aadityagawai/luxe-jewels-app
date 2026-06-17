import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/bissi_provider.dart';
import '../providers/auth_provider.dart';
import '../models/bissi.dart';
import '../theme/app_theme.dart';
import '../utils/app_constants.dart';
import 'bissi_detail_screen.dart';

class BissiListScreen extends StatefulWidget {
  const BissiListScreen({super.key});

  @override
  State<BissiListScreen> createState() => _BissiListScreenState();
}

class _BissiListScreenState extends State<BissiListScreen> with SingleTickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeIn,
    );

    Future.microtask(() {
      Provider.of<BissiProvider>(context, listen: false)
          .fetchBissiList(refresh: true)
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
      appBar: AppBar(
        title: Text(
          AppConstants.bhishiGroups,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: AppTheme.deepBrown,
            letterSpacing: 0.5,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: Consumer2<BissiProvider, AuthProvider>(
        builder: (context, provider, authProvider, child) {
          if (provider.isLoading && provider.bissiList.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(color: AppTheme.primaryGold),
            );
          }

          if (provider.error != null && provider.bissiList.isEmpty) {
            final isLoggedIn = authProvider.isLoggedIn;
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      isLoggedIn ? Icons.error_outline : Icons.lock_outline,
                      size: 64,
                      color: isLoggedIn ? Colors.red : AppTheme.primaryGold,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      isLoggedIn
                          ? provider.error!
                          : 'Please login to view Bhisi Groups',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: isLoggedIn ? Colors.red : Colors.grey[700],
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 24),
                    if (isLoggedIn)
                      ElevatedButton.icon(
                        onPressed: () => provider.fetchBissiList(refresh: true),
                        icon: const Icon(Icons.refresh),
                        label: const Text('Retry'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.darkGold,
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                      )
                    else
                      ElevatedButton.icon(
                        onPressed: () => Navigator.pushNamed(context, '/login'),
                        icon: const Icon(Icons.login),
                        label: const Text('Login'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.darkGold,
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
          }

          if (provider.bissiList.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.groups_outlined, size: 72, color: AppTheme.lightGold),
                  SizedBox(height: 16),
                  Text(
                    AppConstants.noBhishiGroups,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.deepBrown),
                  ),
                  SizedBox(height: 4),
                  Text('Check back later for new groups', style: TextStyle(color: Colors.grey)),
                ],
              ),
            );
          }

          // Trigger animation once data is loaded successfully
          if (!_fadeController.isAnimating && !_fadeController.isCompleted) {
            _fadeController.forward();
          }

          return FadeTransition(
            opacity: _fadeAnimation,
            child: RefreshIndicator(
              color: AppTheme.primaryGold,
              onRefresh: () => provider.fetchBissiList(refresh: true),
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: provider.bissiList.length + (provider.hasMore ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index >= provider.bissiList.length) {
                    provider.fetchBissiList();
                    return const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(child: CircularProgressIndicator(color: AppTheme.primaryGold)),
                    );
                  }
                  return _buildBissiCard(provider.bissiList[index]);
                },
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBissiCard(Bissi bissi) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => BissiDetailScreen(bissiId: bissi.id)),
              );
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    if (bissi.imageUrl.isNotEmpty)
                      Image.network(
                        bissi.imageUrl,
                        height: 160,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          height: 160,
                          color: AppTheme.lightGold,
                          child: const Center(
                            child: Icon(Icons.groups, size: 54, color: AppTheme.primaryGold),
                          ),
                        ),
                      )
                    else
                      Container(
                        height: 120,
                        decoration: const BoxDecoration(
                          color: AppTheme.lightGold,
                        ),
                        child: const Center(
                          child: Icon(Icons.groups, size: 54, color: AppTheme.primaryGold),
                        ),
                      ),
                    Positioned(
                      top: 12,
                      right: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4),
                          ],
                        ),
                        child: Text(
                          bissi.statusLabel,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: bissi.hasAvailableSlots ? Colors.green[700] : Colors.red[700],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              bissi.title,
                              style: const TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.deepBrown,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (bissi.description != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          bissi.description!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: Colors.grey[700], fontSize: 14, height: 1.4),
                        ),
                      ],
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppTheme.cream.withOpacity(0.5),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _infoColumn(Icons.currency_rupee, '₹${bissi.monthlyAmount.toInt()}', 'Monthly'),
                            _verticalDivider(),
                            _infoColumn(Icons.calendar_today, '${bissi.totalMonths} mo', 'Duration'),
                            _verticalDivider(),
                            _infoColumn(Icons.people_outline, '${bissi.occupiedSlots}/${bissi.totalSlots}', 'Slots'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Total Value', style: TextStyle(color: Colors.grey, fontSize: 11)),
                              Text(
                                '₹${bissi.totalAmount.toInt()}',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.darkGold,
                                ),
                              ),
                            ],
                          ),
                          if (bissi.userHasMembership == true)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.green.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Row(
                                children: [
                                  Icon(Icons.check_circle, color: Colors.green, size: 14),
                                  SizedBox(width: 4),
                                  Text(
                                    'Joined',
                                    style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _infoColumn(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, size: 18, color: AppTheme.darkGold),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.deepBrown)),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 10)),
      ],
    );
  }

  Widget _verticalDivider() {
    return Container(
      height: 30,
      width: 1,
      color: Colors.grey.withOpacity(0.2),
    );
  }
}
