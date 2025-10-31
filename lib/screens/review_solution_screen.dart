import 'package:flutter/material.dart';
import 'package:code_canvas/theme.dart';
import 'package:code_canvas/models/solution.dart';
import 'package:code_canvas/models/review.dart';
import 'package:code_canvas/services/review_service.dart';
import 'package:code_canvas/services/auth_service.dart';
import 'package:code_canvas/services/user_service.dart';

class ReviewSolutionScreen extends StatefulWidget {
  final Solution solution;

  const ReviewSolutionScreen({super.key, required this.solution});

  @override
  State<ReviewSolutionScreen> createState() => _ReviewSolutionScreenState();
}

class _ReviewSolutionScreenState extends State<ReviewSolutionScreen> {
  final _commentController = TextEditingController();
  int _score = 7;
  int _codeQuality = 7;
  int _efficiency = 7;
  int _readability = 7;
  bool _isSubmitting = false;

  Future<void> _submitReview() async {
    if (_commentController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please write a comment')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final authService = AuthService();
      final currentUser = await authService.getCurrentUser();
      
      if (currentUser == null) {
        throw Exception('User not logged in');
      }

      final now = DateTime.now();
      final review = Review(
        id: 'rev_${now.millisecondsSinceEpoch}',
        solutionId: widget.solution.id,
        reviewerId: currentUser.id,
        score: _score,
        comment: _commentController.text.trim(),
        codeQuality: _codeQuality,
        efficiency: _efficiency,
        readability: _readability,
        isApproved: true,
        createdAt: now,
        updatedAt: now,
      );

      final reviewService = ReviewService();
      await reviewService.submitReview(review);

      final userService = UserService();
      final updatedUser = currentUser.copyWith(
        totalReviews: currentUser.totalReviews + 1,
        updatedAt: now,
      );
      await userService.updateUser(updatedUser);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Review submitted successfully! 🎉')),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error submitting review: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Write Review'),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: (isDark ? AppColors.darkPrimary : AppColors.lightPrimary).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.rate_review,
                          color: isDark ? AppColors.darkPrimary : AppColors.lightPrimary,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Review this solution',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Overall Score',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  Container(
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
                        Text(
                          '$_score',
                          style: Theme.of(context).textTheme.displayMedium?.copyWith(
                            color: AppColors.mediumColor,
                          ),
                        ),
                        Slider(
                          value: _score.toDouble(),
                          min: 1,
                          max: 10,
                          divisions: 9,
                          label: '$_score',
                          onChanged: (value) => setState(() => _score = value.toInt()),
                        ),
                        Text(
                          'out of 10',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Detailed Ratings',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  _buildRatingSlider(
                    'Code Quality',
                    _codeQuality,
                    (value) => setState(() => _codeQuality = value.toInt()),
                    isDark,
                  ),
                  const SizedBox(height: 12),
                  _buildRatingSlider(
                    'Efficiency',
                    _efficiency,
                    (value) => setState(() => _efficiency = value.toInt()),
                    isDark,
                  ),
                  const SizedBox(height: 12),
                  _buildRatingSlider(
                    'Readability',
                    _readability,
                    (value) => setState(() => _readability = value.toInt()),
                    isDark,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Your Comment',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _commentController,
                    maxLines: 8,
                    decoration: const InputDecoration(
                      hintText: 'Share your feedback on this solution...',
                      alignLabelWithHint: true,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              border: Border(
                top: BorderSide(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                ),
              ),
            ),
            child: SafeArea(
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _submitReview,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 52),
                ),
                child: _isSubmitting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Text('Submit Review'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRatingSlider(
    String label,
    int value,
    ValueChanged<double> onChanged,
    bool isDark,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              Text(
                '$value/10',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: isDark ? AppColors.darkAccent : AppColors.lightAccent,
                ),
              ),
            ],
          ),
          Slider(
            value: value.toDouble(),
            min: 1,
            max: 10,
            divisions: 9,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
