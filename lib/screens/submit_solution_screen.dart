import 'package:flutter/material.dart';
import 'package:code_canvas/theme.dart';
import 'package:code_canvas/models/problem.dart';
import 'package:code_canvas/models/solution.dart';
import 'package:code_canvas/services/solution_service.dart';
import 'package:code_canvas/services/auth_service.dart';
import 'package:code_canvas/services/user_service.dart';

class SubmitSolutionScreen extends StatefulWidget {
  final Problem problem;

  const SubmitSolutionScreen({super.key, required this.problem});

  @override
  State<SubmitSolutionScreen> createState() => _SubmitSolutionScreenState();
}

class _SubmitSolutionScreenState extends State<SubmitSolutionScreen> {
  final _codeController = TextEditingController();
  final _timeComplexityController = TextEditingController();
  final _spaceComplexityController = TextEditingController();
  String _selectedLanguage = 'Python';
  bool _isSubmitting = false;

  final List<String> _languages = ['Python', 'JavaScript', 'Java', 'C++', 'Go', 'Dart'];

  Future<void> _submitSolution() async {
    if (_codeController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your solution code')),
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
      final solution = Solution(
        id: 'sol_${now.millisecondsSinceEpoch}',
        problemId: widget.problem.id,
        userId: currentUser.id,
        code: _codeController.text.trim(),
        language: _selectedLanguage,
        timeComplexity: _timeComplexityController.text.trim().isEmpty ? 'N/A' : _timeComplexityController.text.trim(),
        spaceComplexity: _spaceComplexityController.text.trim().isEmpty ? 'N/A' : _spaceComplexityController.text.trim(),
        createdAt: now,
        updatedAt: now,
      );

      final solutionService = SolutionService();
      await solutionService.submitSolution(solution);

      final userService = UserService();
      final updatedUser = currentUser.copyWith(
        totalSolutions: currentUser.totalSolutions + 1,
        updatedAt: now,
      );
      await userService.updateUser(updatedUser);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Solution submitted successfully! 🎉')),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error submitting solution: $e')),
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
    _codeController.dispose();
    _timeComplexityController.dispose();
    _spaceComplexityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Submit Solution'),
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
                          Icons.code,
                          color: isDark ? AppColors.darkPrimary : AppColors.lightPrimary,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            widget.problem.title,
                            style: Theme.of(context).textTheme.titleMedium,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Language',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedLanguage,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.language),
                    ),
                    items: _languages.map((lang) => DropdownMenuItem(
                      value: lang,
                      child: Text(lang),
                    )).toList(),
                    onChanged: (value) => setState(() => _selectedLanguage = value!),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Your Solution',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _codeController,
                    maxLines: 15,
                    decoration: InputDecoration(
                      hintText: 'Write your solution here...',
                      alignLabelWithHint: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: FontSizes.bodyMedium,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Complexity Analysis (Optional)',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _timeComplexityController,
                    decoration: const InputDecoration(
                      labelText: 'Time Complexity',
                      hintText: 'e.g., O(n)',
                      prefixIcon: Icon(Icons.timer_outlined),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _spaceComplexityController,
                    decoration: const InputDecoration(
                      labelText: 'Space Complexity',
                      hintText: 'e.g., O(1)',
                      prefixIcon: Icon(Icons.storage_outlined),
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
                onPressed: _isSubmitting ? null : _submitSolution,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 52),
                ),
                child: _isSubmitting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Text('Submit Solution'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
