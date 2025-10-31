import 'dart:convert';
import 'package:code_canvas/models/solution.dart';
import 'package:code_canvas/services/secure_hive.dart';

class SolutionService {
  static const String _solutionsKey = 'solutions';

  Future<List<Solution>> getAllSolutions() async {
    final box = await SecureHive.openProblemsBox();
    final solutionsJson = box.get(_solutionsKey) as String?;
    if (solutionsJson == null) return [];
    try {
      final List<dynamic> decoded = jsonDecode(solutionsJson);
      return decoded.map((json) => Solution.fromJson(json)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<Solution?> getSolutionById(String id) async {
    final solutions = await getAllSolutions();
    return solutions.where((s) => s.id == id).firstOrNull;
  }

  Future<List<Solution>> getSolutionsByProblem(String problemId) async {
    final solutions = await getAllSolutions();
    return solutions.where((s) => s.problemId == problemId).toList();
  }

  Future<List<Solution>> getUserSolutions(String userId) async {
    final solutions = await getAllSolutions();
    return solutions.where((s) => s.userId == userId).toList();
  }

  Future<void> submitSolution(Solution solution) async {
    final solutions = await getAllSolutions();
    solutions.add(solution);
    await _saveSolutions(solutions);
  }

  Future<void> updateSolution(Solution solution) async {
    final solutions = await getAllSolutions();
    final index = solutions.indexWhere((s) => s.id == solution.id);
    if (index != -1) {
      solutions[index] = solution;
      await _saveSolutions(solutions);
    }
  }

  Future<void> updateSolutionScore(String solutionId, double averageScore, int totalReviews) async {
    final solution = await getSolutionById(solutionId);
    if (solution != null) {
      final updated = solution.copyWith(
        averageScore: averageScore,
        totalReviews: totalReviews,
        status: totalReviews >= 3 ? 'reviewed' : 'pending',
        updatedAt: DateTime.now(),
      );
      await updateSolution(updated);
    }
  }

  Future<List<Solution>> getPendingSolutions() async {
    final solutions = await getAllSolutions();
    return solutions.where((s) => s.status == 'pending').toList();
  }

  Future<void> _saveSolutions(List<Solution> solutions) async {
    final box = await SecureHive.openProblemsBox();
    final solutionsJson = jsonEncode(solutions.map((s) => s.toJson()).toList());
    await box.put(_solutionsKey, solutionsJson);
  }
}
