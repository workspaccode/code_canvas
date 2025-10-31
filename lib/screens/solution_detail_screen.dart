import 'package:flutter/material.dart';
import 'package:code_canvas/theme.dart';
import 'package:code_canvas/models/solution.dart';
import 'package:code_canvas/models/review.dart';
import 'package:code_canvas/models/user.dart';
import 'package:code_canvas/models/problem.dart';
import 'package:code_canvas/services/user_service.dart';
import 'package:code_canvas/services/problem_service.dart';
import 'package:code_canvas/services/review_service.dart';
import 'package:code_canvas/screens/review_solution_screen.dart';

class SolutionDetailScreen extends StatefulWidget {
  final Solution solution;

  const SolutionDetailScreen({super.key, required this.solution});

  @override
  State<SolutionDetailScreen> createState() => _SolutionDetailScreenState();
}

class _SolutionDetailScreenState extends State<SolutionDetailScreen> {
  final _userService = UserService();
  final _problemService = ProblemService();
  final _reviewService = ReviewService();
  List<Review> _reviews = [];
  bool _isLoadingReviews = true;

  @override
  void initState() {
    super.initState();
    _loadReviews();
  }

  Future<void> _loadReviews() async {
    setState(() => _isLoadingReviews = true);
    _reviews = await _reviewService.getReviewsForSolution(widget.solution.id);
    setState(() => _isLoadingReviews = false);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Solution Details'),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FutureBuilder(
                    future: Future.wait([
                      _userService.getUserById(widget.solution.userId),
                      _problemService.getProblemById(widget.solution.problemId),
                    ]),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      
                      final user = snapshot.data![0] as User?;
                      final problem = snapshot.data![1] as Problem?;
                      
                      if (user == null || problem == null) {
                        return const Text('Error loading data');
                      }
                      
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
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
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 24,
                                      backgroundImage: NetworkImage(user.avatarUrl),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            user.username,
                                            style: Theme.of(context).textTheme.titleMedium,
                                          ),
                                          Text(
                                            problem.title,
                                            style: Theme.of(context).textTheme.bodySmall,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: (isDark ? AppColors.darkAccent : AppColors.lightAccent).withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        widget.solution.language,
                                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                          color: isDark ? AppColors.darkAccent : AppColors.lightAccent,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    if (widget.solution.timeComplexity != 'N/A')
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                        decoration: BoxDecoration(
                                          color: AppColors.easyColor.withValues(alpha: 0.1),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          'Time: ${widget.solution.timeComplexity}',
                                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                            color: AppColors.easyColor,
                                          ),
                                        ),
                                      ),
                                    const SizedBox(width: 8),
                                    if (widget.solution.spaceComplexity != 'N/A')
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                        decoration: BoxDecoration(
                                          color: AppColors.mediumColor.withValues(alpha: 0.1),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          'Space: ${widget.solution.spaceComplexity}',
                                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                            color: AppColors.mediumColor,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            'Solution Code',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 12),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: isDark ? AppColors.darkSurface : const Color(0xFFF5F5F5),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                              ),
                            ),
                            child: Text(
                              widget.solution.code,
                              style: TextStyle(
                                fontFamily: 'monospace',
                                fontSize: FontSizes.bodySmall,
                                color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Reviews (${_reviews.length})',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              if (widget.solution.averageScore > 0)
                                Row(
                                  children: [
                                    Icon(
                                      Icons.star,
                                      size: 20,
                                      color: AppColors.mediumColor,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      widget.solution.averageScore.toStringAsFixed(1),
                                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                        color: AppColors.mediumColor,
                                      ),
                                    ),
                                  ],
                                ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          _isLoadingReviews
                              ? const Center(child: CircularProgressIndicator())
                              : _reviews.isEmpty
                                  ? Container(
                                      padding: const EdgeInsets.all(32),
                                      decoration: BoxDecoration(
                                        color: Theme.of(context).cardTheme.color,
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(
                                          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                                        ),
                                      ),
                                      child: Center(
                                        child: Column(
                                          children: [
                                            Icon(
                                              Icons.rate_review_outlined,
                                              size: 48,
                                              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                                            ),
                                            const SizedBox(height: 12),
                                            Text(
                                              'No reviews yet',
                                              style: Theme.of(context).textTheme.bodyMedium,
                                            ),
                                          ],
                                        ),
                                      ),
                                    )
                                  : Column(
                                      children: _reviews.map((review) {
                                        return FutureBuilder(
                                          future: _userService.getUserById(review.reviewerId),
                                          builder: (context, snapshot) {
                                            if (!snapshot.hasData) return const SizedBox();
                                            final reviewer = snapshot.data;
                                            if (reviewer == null) return const SizedBox();
                                            
                                            return Container(
                                              margin: const EdgeInsets.only(bottom: 12),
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
                                                    children: [
                                                      CircleAvatar(
                                                        radius: 16,
                                                        backgroundImage: NetworkImage(reviewer.avatarUrl),
                                                      ),
                                                      const SizedBox(width: 8),
                                                      Expanded(
                                                        child: Text(
                                                          reviewer.username,
                                                          style: Theme.of(context).textTheme.titleSmall,
                                                        ),
                                                      ),
                                                      Row(
                                                        children: [
                                                          Icon(Icons.star, size: 16, color: AppColors.mediumColor),
                                                          const SizedBox(width: 4),
                                                          Text(
                                                            '${review.score}/10',
                                                            style: Theme.of(context).textTheme.labelMedium,
                                                          ),
                                                        ],
                                                      ),
                                                    ],
                                                  ),
                                                  const SizedBox(height: 12),
                                                  Text(
                                                    review.comment,
                                                    style: Theme.of(context).textTheme.bodyMedium,
                                                  ),
                                                  const SizedBox(height: 8),
                                                  Row(
                                                    children: [
                                                      Text(
                                                        'Quality: ${review.codeQuality}/10',
                                                        style: Theme.of(context).textTheme.bodySmall,
                                                      ),
                                                      const SizedBox(width: 16),
                                                      Text(
                                                        'Efficiency: ${review.efficiency}/10',
                                                        style: Theme.of(context).textTheme.bodySmall,
                                                      ),
                                                      const SizedBox(width: 16),
                                                      Text(
                                                        'Readability: ${review.readability}/10',
                                                        style: Theme.of(context).textTheme.bodySmall,
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            );
                                          },
                                        );
                                      }).toList(),
                                    ),
                        ],
                      );
                    },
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
              child: ElevatedButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ReviewSolutionScreen(solution: widget.solution),
                  ),
                ).then((_) => _loadReviews()),
                icon: const Icon(Icons.rate_review, color: Colors.white),
                label: const Text('Write Review'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 52),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
