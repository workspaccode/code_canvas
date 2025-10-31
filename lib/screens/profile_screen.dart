import 'package:code_canvas/screens/login_screen.dart';
import 'package:code_canvas/services/auth_service.dart';
import 'package:code_canvas/services/review_service.dart';
import 'package:code_canvas/services/solution_service.dart';
import 'package:code_canvas/theme.dart';
import 'package:flutter/material.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _authService = AuthService();
  final _solutionService = SolutionService();
  final _reviewService = ReviewService();
  bool _isLoading = true;
  int _solutionsCount = 0;
  int _reviewsCount = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final currentUser = await _authService.getCurrentUser();
    if (currentUser != null) {
      final solutions = await _solutionService.getUserSolutions(currentUser.id);
      final reviews = await _reviewService.getUserReviews(currentUser.id);
      _solutionsCount = solutions.length;
      _reviewsCount = reviews.length;
    }
    setState(() => _isLoading = false);
  }

  Future<void> _handleLogout() async {
    await _authService.logout();
    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            icon: Icon(Icons.logout, color: AppColors.hardColor),
            onPressed: _handleLogout,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : FutureBuilder(
              future: _authService.getCurrentUser(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final user = snapshot.data!;

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 60,
                        backgroundImage: NetworkImage(user.avatarUrl),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        user.username,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        user.email,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color:
                              (isDark
                                      ? AppColors.darkPrimary
                                      : AppColors.lightPrimary)
                                  .withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          user.role == 'both'
                              ? 'Solver & Reviewer'
                              : user.role == 'solver'
                              ? 'Solver'
                              : 'Reviewer',
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(
                                color: isDark
                                    ? AppColors.darkPrimary
                                    : AppColors.lightPrimary,
                              ),
                        ),
                      ),
                      const SizedBox(height: 32),
                      Row(
                        children: [
                          Expanded(
                            child: _buildStatCard(
                              'Solutions',
                              _solutionsCount.toString(),
                              Icons.lightbulb,
                              isDark
                                  ? AppColors.darkAccent
                                  : AppColors.lightAccent,
                              isDark,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildStatCard(
                              'Reviews',
                              _reviewsCount.toString(),
                              Icons.rate_review,
                              isDark
                                  ? AppColors.darkPrimary
                                  : AppColors.lightPrimary,
                              isDark,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _buildStatCard(
                              'Rating',
                              user.rating.toStringAsFixed(1),
                              Icons.star,
                              AppColors.mediumColor,
                              isDark,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildStatCard(
                              'Rank',
                              '#${(user.totalSolutions / 10).ceil()}',
                              Icons.emoji_events,
                              AppColors.easyColor,
                              isDark,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardTheme.color,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isDark
                                ? AppColors.darkBorder
                                : AppColors.lightBorder,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.info_outline,
                                  color: isDark
                                      ? AppColors.darkAccent
                                      : AppColors.lightAccent,
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  'Account Info',
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            _buildInfoRow('GitHub ID', user.githubId, isDark),
                            const SizedBox(height: 12),
                            _buildInfoRow(
                              'Member Since',
                              _formatDate(user.createdAt),
                              isDark,
                            ),
                            const SizedBox(height: 12),
                            _buildInfoRow(
                              'Total Solutions',
                              user.totalSolutions.toString(),
                              isDark,
                            ),
                            const SizedBox(height: 12),
                            _buildInfoRow(
                              'Total Reviews',
                              user.totalReviews.toString(),
                              isDark,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }

  Widget _buildStatCard(
    String label,
    String value,
    IconData icon,
    Color color,
    bool isDark,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 12),
          Text(
            value,
            style: Theme.of(
              context,
            ).textTheme.headlineMedium?.copyWith(color: color),
          ),
          const SizedBox(height: 4),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, bool isDark) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodyMedium),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: isDark ? AppColors.darkPrimary : AppColors.lightPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
