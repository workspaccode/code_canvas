import 'package:flutter/material.dart';
import 'package:code_canvas/theme.dart';
import 'package:code_canvas/models/solution.dart';
import 'package:code_canvas/models/user.dart';
import 'package:code_canvas/models/problem.dart';
import 'package:code_canvas/services/solution_service.dart';
import 'package:code_canvas/services/user_service.dart';
import 'package:code_canvas/services/problem_service.dart';
import 'package:code_canvas/screens/solution_detail_screen.dart';

class SolutionsListScreen extends StatefulWidget {
  const SolutionsListScreen({super.key});

  @override
  State<SolutionsListScreen> createState() => _SolutionsListScreenState();
}

class _SolutionsListScreenState extends State<SolutionsListScreen> {
  final _solutionService = SolutionService();
  final _userService = UserService();
  final _problemService = ProblemService();
  List<Solution> _solutions = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSolutions();
  }

  Future<void> _loadSolutions() async {
    setState(() => _isLoading = true);
    await _problemService.initializeData();
    _solutions = await _solutionService.getPendingSolutions();
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Solutions'),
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
                        'No pending solutions',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Solutions waiting for review will appear here',
                        style: Theme.of(context).textTheme.bodyMedium,
                        textAlign: TextAlign.center,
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
                      future: Future.wait([
                        _userService.getUserById(solution.userId),
                        _problemService.getProblemById(solution.problemId),
                      ]),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) {
                          return Card(
                            margin: const EdgeInsets.only(bottom: 16),
                            child: const Padding(
                              padding: EdgeInsets.all(20),
                              child: Center(child: CircularProgressIndicator()),
                            ),
                          );
                        }
                        
                        final user = snapshot.data![0] as User?;
                        final problem = snapshot.data![1] as Problem?;
                        
                        if (user == null || problem == null) return const SizedBox();
                        
                        return Card(
                          margin: const EdgeInsets.only(bottom: 16),
                          child: InkWell(
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => SolutionDetailScreen(solution: solution),
                              ),
                            ).then((_) => _loadSolutions()),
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
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              user.username,
                                              style: Theme.of(context).textTheme.titleSmall,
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
                                      Icon(
                                        Icons.arrow_forward_ios,
                                        size: 16,
                                        color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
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
                                      Icon(
                                        Icons.rate_review_outlined,
                                        size: 14,
                                        color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${solution.totalReviews} reviews',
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
