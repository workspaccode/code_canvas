import 'package:flutter/material.dart';
import 'package:code_canvas/theme.dart';
import 'package:code_canvas/models/problem.dart';
import 'package:code_canvas/services/problem_service.dart';
import 'package:code_canvas/widgets/problem_card.dart';
import 'package:code_canvas/screens/problem_detail_screen.dart';
import 'package:code_canvas/screens/leaderboard_screen.dart';

class ProblemsScreen extends StatefulWidget {
  const ProblemsScreen({super.key});

  @override
  State<ProblemsScreen> createState() => _ProblemsScreenState();
}

class _ProblemsScreenState extends State<ProblemsScreen> {
  final _problemService = ProblemService();
  List<Problem> _problems = [];
  List<Problem> _filteredProblems = [];
  bool _isLoading = true;
  String _selectedDifficulty = 'All';
  String _selectedCategory = 'All';

  @override
  void initState() {
    super.initState();
    _loadProblems();
  }

  Future<void> _loadProblems() async {
    setState(() => _isLoading = true);
    _problems = await _problemService.getAllProblems();
    _filteredProblems = _problems;
    setState(() => _isLoading = false);
  }

  void _applyFilters() {
    setState(() {
      _filteredProblems = _problems.where((problem) {
        final difficultyMatch = _selectedDifficulty == 'All' || problem.difficulty == _selectedDifficulty;
        final categoryMatch = _selectedCategory == 'All' || problem.category == _selectedCategory;
        return difficultyMatch && categoryMatch;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final categories = ['All', 'Arrays', 'Trees', 'Strings', 'Stack', 'Dynamic Programming', 'Graphs', 'Linked Lists', 'Binary Search'];
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Problems'),
        actions: [
          IconButton(
            icon: Icon(Icons.leaderboard, color: isDark ? AppColors.darkPrimary : AppColors.lightPrimary),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const LeaderboardScreen()),
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Ideas & Tips carousel
                SizedBox(
                  height: 110,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    children: [
                      _TipCard(
                        icon: Icons.flash_on,
                        title: 'Two pointers',
                        subtitle: 'Classic for sorted arrays & window problems',
                        isDark: isDark,
                      ),
                      _TipCard(
                        icon: Icons.account_tree,
                        title: 'DFS/BFS',
                        subtitle: 'Choose BFS for shortest path on unweighted graphs',
                        isDark: isDark,
                      ),
                      _TipCard(
                        icon: Icons.memory,
                        title: 'DP states',
                        subtitle: 'Define state transitions before coding',
                        isDark: isDark,
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    border: Border(
                      bottom: BorderSide(
                        color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                      ),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Difficulty',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 12),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: ['All', 'Easy', 'Medium', 'Hard'].map((difficulty) {
                            final isSelected = _selectedDifficulty == difficulty;
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(difficulty),
                                selected: isSelected,
                                onSelected: (selected) {
                                  setState(() => _selectedDifficulty = difficulty);
                                  _applyFilters();
                                },
                                backgroundColor: Theme.of(context).cardTheme.color,
                                selectedColor: (isDark ? AppColors.darkPrimary : AppColors.lightPrimary).withValues(alpha: 0.2),
                                labelStyle: TextStyle(
                                  color: isSelected
                                      ? (isDark ? AppColors.darkPrimary : AppColors.lightPrimary)
                                      : (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                                ),
                                side: BorderSide(
                                  color: isSelected
                                      ? (isDark ? AppColors.darkPrimary : AppColors.lightPrimary)
                                      : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Category',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 12),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: categories.map((category) {
                            final isSelected = _selectedCategory == category;
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(category),
                                selected: isSelected,
                                onSelected: (selected) {
                                  setState(() => _selectedCategory = category);
                                  _applyFilters();
                                },
                                backgroundColor: Theme.of(context).cardTheme.color,
                                selectedColor: (isDark ? AppColors.darkAccent : AppColors.lightAccent).withValues(alpha: 0.2),
                                labelStyle: TextStyle(
                                  color: isSelected
                                      ? (isDark ? AppColors.darkAccent : AppColors.lightAccent)
                                      : (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                                ),
                                side: BorderSide(
                                  color: isSelected
                                      ? (isDark ? AppColors.darkAccent : AppColors.lightAccent)
                                      : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
                                ),
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: _filteredProblems.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.search_off,
                                size: 64,
                                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No problems found',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(20),
                          itemCount: _filteredProblems.length,
                          itemBuilder: (context, index) {
                            final problem = _filteredProblems[index];
                            return ProblemCard(
                              problem: problem,
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ProblemDetailScreen(problem: problem),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}

class _TipCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool isDark;
  const _TipCard({required this.icon, required this.title, required this.subtitle, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 240,
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: (isDark ? AppColors.darkAccent : AppColors.lightAccent).withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: isDark ? AppColors.darkAccent : AppColors.lightAccent),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(subtitle, style: Theme.of(context).textTheme.labelSmall, maxLines: 2, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
