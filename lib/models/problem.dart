class Problem {
  final String id;
  final String title;
  final String description;
  final String difficulty;
  final String category;
  final String constraints;
  final List<TestCase> testCases;
  final int totalSubmissions;
  final String? bestSolutionId;
  final DateTime createdAt;
  final DateTime updatedAt;

  Problem({
    required this.id,
    required this.title,
    required this.description,
    required this.difficulty,
    required this.category,
    required this.constraints,
    required this.testCases,
    this.totalSubmissions = 0,
    this.bestSolutionId,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'difficulty': difficulty,
    'category': category,
    'constraints': constraints,
    'testCases': testCases.map((tc) => tc.toJson()).toList(),
    'totalSubmissions': totalSubmissions,
    'bestSolutionId': bestSolutionId,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory Problem.fromJson(Map<String, dynamic> json) => Problem(
    id: json['id'],
    title: json['title'],
    description: json['description'],
    difficulty: json['difficulty'],
    category: json['category'],
    constraints: json['constraints'],
    testCases: (json['testCases'] as List).map((tc) => TestCase.fromJson(tc)).toList(),
    totalSubmissions: json['totalSubmissions'] ?? 0,
    bestSolutionId: json['bestSolutionId'],
    createdAt: DateTime.parse(json['createdAt']),
    updatedAt: DateTime.parse(json['updatedAt']),
  );

  Problem copyWith({
    String? id,
    String? title,
    String? description,
    String? difficulty,
    String? category,
    String? constraints,
    List<TestCase>? testCases,
    int? totalSubmissions,
    String? bestSolutionId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Problem(
    id: id ?? this.id,
    title: title ?? this.title,
    description: description ?? this.description,
    difficulty: difficulty ?? this.difficulty,
    category: category ?? this.category,
    constraints: constraints ?? this.constraints,
    testCases: testCases ?? this.testCases,
    totalSubmissions: totalSubmissions ?? this.totalSubmissions,
    bestSolutionId: bestSolutionId ?? this.bestSolutionId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
}

class TestCase {
  final String input;
  final String expectedOutput;

  TestCase({required this.input, required this.expectedOutput});

  Map<String, dynamic> toJson() => {
    'input': input,
    'expectedOutput': expectedOutput,
  };

  factory TestCase.fromJson(Map<String, dynamic> json) => TestCase(
    input: json['input'],
    expectedOutput: json['expectedOutput'],
  );
}
