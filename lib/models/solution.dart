class Solution {
  final String id;
  final String problemId;
  final String userId;
  final String code;
  final String language;
  final String status;
  final double averageScore;
  final int totalReviews;
  final String timeComplexity;
  final String spaceComplexity;
  final DateTime createdAt;
  final DateTime updatedAt;

  Solution({
    required this.id,
    required this.problemId,
    required this.userId,
    required this.code,
    required this.language,
    this.status = 'pending',
    this.averageScore = 0.0,
    this.totalReviews = 0,
    this.timeComplexity = 'N/A',
    this.spaceComplexity = 'N/A',
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'problemId': problemId,
    'userId': userId,
    'code': code,
    'language': language,
    'status': status,
    'averageScore': averageScore,
    'totalReviews': totalReviews,
    'timeComplexity': timeComplexity,
    'spaceComplexity': spaceComplexity,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory Solution.fromJson(Map<String, dynamic> json) => Solution(
    id: json['id'],
    problemId: json['problemId'],
    userId: json['userId'],
    code: json['code'],
    language: json['language'],
    status: json['status'] ?? 'pending',
    averageScore: (json['averageScore'] ?? 0.0).toDouble(),
    totalReviews: json['totalReviews'] ?? 0,
    timeComplexity: json['timeComplexity'] ?? 'N/A',
    spaceComplexity: json['spaceComplexity'] ?? 'N/A',
    createdAt: DateTime.parse(json['createdAt']),
    updatedAt: DateTime.parse(json['updatedAt']),
  );

  Solution copyWith({
    String? id,
    String? problemId,
    String? userId,
    String? code,
    String? language,
    String? status,
    double? averageScore,
    int? totalReviews,
    String? timeComplexity,
    String? spaceComplexity,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Solution(
    id: id ?? this.id,
    problemId: problemId ?? this.problemId,
    userId: userId ?? this.userId,
    code: code ?? this.code,
    language: language ?? this.language,
    status: status ?? this.status,
    averageScore: averageScore ?? this.averageScore,
    totalReviews: totalReviews ?? this.totalReviews,
    timeComplexity: timeComplexity ?? this.timeComplexity,
    spaceComplexity: spaceComplexity ?? this.spaceComplexity,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
}
