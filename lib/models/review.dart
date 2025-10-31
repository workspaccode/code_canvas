class Review {
  final String id;
  final String solutionId;
  final String reviewerId;
  final int score;
  final String comment;
  final int codeQuality;
  final int efficiency;
  final int readability;
  final bool isApproved;
  final DateTime createdAt;
  final DateTime updatedAt;

  Review({
    required this.id,
    required this.solutionId,
    required this.reviewerId,
    required this.score,
    required this.comment,
    required this.codeQuality,
    required this.efficiency,
    required this.readability,
    this.isApproved = false,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'solutionId': solutionId,
    'reviewerId': reviewerId,
    'score': score,
    'comment': comment,
    'codeQuality': codeQuality,
    'efficiency': efficiency,
    'readability': readability,
    'isApproved': isApproved,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory Review.fromJson(Map<String, dynamic> json) => Review(
    id: json['id'],
    solutionId: json['solutionId'],
    reviewerId: json['reviewerId'],
    score: json['score'],
    comment: json['comment'],
    codeQuality: json['codeQuality'],
    efficiency: json['efficiency'],
    readability: json['readability'],
    isApproved: json['isApproved'] ?? false,
    createdAt: DateTime.parse(json['createdAt']),
    updatedAt: DateTime.parse(json['updatedAt']),
  );

  Review copyWith({
    String? id,
    String? solutionId,
    String? reviewerId,
    int? score,
    String? comment,
    int? codeQuality,
    int? efficiency,
    int? readability,
    bool? isApproved,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Review(
    id: id ?? this.id,
    solutionId: solutionId ?? this.solutionId,
    reviewerId: reviewerId ?? this.reviewerId,
    score: score ?? this.score,
    comment: comment ?? this.comment,
    codeQuality: codeQuality ?? this.codeQuality,
    efficiency: efficiency ?? this.efficiency,
    readability: readability ?? this.readability,
    isApproved: isApproved ?? this.isApproved,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
}
