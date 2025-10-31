import 'package:flutter/material.dart';
import 'package:code_canvas/theme.dart';
import 'package:code_canvas/models/problem.dart';
import 'package:code_canvas/models/solution.dart';
import 'package:code_canvas/services/solution_service.dart';
import 'package:code_canvas/services/user_service.dart';
import 'package:code_canvas/screens/solution_detail_screen.dart';

class SolutionListForProblemScreen extends StatefulWidget {
  final Problem problem;

  const SolutionListForProblemScreen({super.key, required this.problem});

  @override
  State<SolutionListForProblemScreen> createState() => _SolutionListForProblemScreenState();
}

class _SolutionListForProblemScreenState extends State<SolutionListForProblemScreen> {
  final _solutionService = SolutionService();
  final _userService = UserService();
  List<Solution> _solutions = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSolutions();
  }

  Future<void> _loadSolutions() async {
    setState(() => _isLoading = true);
    _solutions = await _solutionService.getSolutionsByProblem(widget.problem.id);
    _solutions.sort((a, b) => b.averageScore.compareTo(a.averageScore));
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      appBar: AppBar(
        title: Text('Solutions: ${widget.problem.title}'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _solutions.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.lightbulb_outline,
                        size: 64,
                        color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No solutions yet',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Be the first to submit a solution!',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: _solutions.length,
                  itemBuilder: (context, index) {
                    final solution = _solutions[index];
                    return FutureBuilder(
                      future: _userService.getUserById(solution.userId),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) {
                          return const SizedBox();
                        }
                        
                        final user = snapshot.data;
                        if (user == null) return const SizedBox();
                        
                        return Card(
                          margin: const EdgeInsets.only(bottom: 16),
                          child: InkWell(
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => SolutionDetailScreen(solution: solution),
                              ),
                            ),
                            borderRadius: BorderRadius.circular(16),
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      CircleAvatar(
                                        radius: 20,
                                        backgroundImage: NetworkImage(user.avatarUrl),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          user.username,
                                          style: Theme.of(context).textTheme.titleMedium,
                                        ),
                                      ),
                                      if (solution.averageScore > 0)
                                        Row(
                                          children: [
                                            Icon(
                                              Icons.star,
                                              size: 18,
                                              color: AppColors.mediumColor,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              solution.averageScore.toStringAsFixed(1),
                                              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                                color: AppColors.mediumColor,
                                              ),
                                            ),
                                          ],
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: (isDark ? AppColors.darkAccent : AppColors.lightAccent).withValues(alpha: 0.1),
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          solution.language,
                                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                            color: isDark ? AppColors.darkAccent : AppColors.lightAccent,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      if (solution.timeComplexity != 'N/A')
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: AppColors.easyColor.withValues(alpha: 0.1),
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            solution.timeComplexity,
                                            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                              color: AppColors.easyColor,
                                            ),
                                          ),
                                        ),
                                      const Spacer(),
                                      Icon(
                                        Icons.rate_review_outlined,
                                        size: 14,
                                        color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${solution.totalReviews}',
                                        style: Theme.of(context).textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
    );
  }
}
