import 'dart:convert';
import 'package:code_canvas/models/review.dart';
import 'package:code_canvas/services/solution_service.dart';
import 'package:code_canvas/services/secure_hive.dart';

class ReviewService {
  static const String _reviewsKey = 'reviews';

  Future<List<Review>> getAllReviews() async {
    final box = await SecureHive.openProblemsBox();
    final reviewsJson = box.get(_reviewsKey) as String?;
    if (reviewsJson == null) return [];
    try {
      final List<dynamic> decoded = jsonDecode(reviewsJson);
      return decoded.map((json) => Review.fromJson(json)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<List<Review>> getReviewsForSolution(String solutionId) async {
    final reviews = await getAllReviews();
    return reviews.where((r) => r.solutionId == solutionId).toList();
  }

  Future<List<Review>> getUserReviews(String reviewerId) async {
    final reviews = await getAllReviews();
    return reviews.where((r) => r.reviewerId == reviewerId).toList();
  }

  Future<void> submitReview(Review review) async {
    final reviews = await getAllReviews();
    reviews.add(review);
    await _saveReviews(reviews);
    await _updateSolutionScore(review.solutionId);
  }

  Future<void> _updateSolutionScore(String solutionId) async {
    final reviews = await getReviewsForSolution(solutionId);
    if (reviews.isEmpty) return;
    
    final totalScore = reviews.fold<int>(0, (sum, review) => sum + review.score);
    final averageScore = totalScore / reviews.length;
    
    final solutionService = SolutionService();
    await solutionService.updateSolutionScore(solutionId, averageScore, reviews.length);
  }

  Future<void> _saveReviews(List<Review> reviews) async {
    final box = await SecureHive.openProblemsBox();
    final reviewsJson = jsonEncode(reviews.map((r) => r.toJson()).toList());
    await box.put(_reviewsKey, reviewsJson);
  }
}
