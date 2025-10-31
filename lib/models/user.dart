class User {
  final String id;
  final String githubId;
  final String username;
  final String avatarUrl;
  final String email;
  final String role;
  final int totalSolutions;
  final int totalReviews;
  final double rating;
  final DateTime createdAt;
  final DateTime updatedAt;

  User({
    required this.id,
    required this.githubId,
    required this.username,
    required this.avatarUrl,
    required this.email,
    required this.role,
    this.totalSolutions = 0,
    this.totalReviews = 0,
    this.rating = 0.0,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'githubId': githubId,
    'username': username,
    'avatarUrl': avatarUrl,
    'email': email,
    'role': role,
    'totalSolutions': totalSolutions,
    'totalReviews': totalReviews,
    'rating': rating,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory User.fromJson(Map<String, dynamic> json) => User(
    id: json['id'],
    githubId: json['githubId'],
    username: json['username'],
    avatarUrl: json['avatarUrl'],
    email: json['email'],
    role: json['role'],
    totalSolutions: json['totalSolutions'] ?? 0,
    totalReviews: json['totalReviews'] ?? 0,
    rating: (json['rating'] ?? 0.0).toDouble(),
    createdAt: DateTime.parse(json['createdAt']),
    updatedAt: DateTime.parse(json['updatedAt']),
  );

  User copyWith({
    String? id,
    String? githubId,
    String? username,
    String? avatarUrl,
    String? email,
    String? role,
    int? totalSolutions,
    int? totalReviews,
    double? rating,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => User(
    id: id ?? this.id,
    githubId: githubId ?? this.githubId,
    username: username ?? this.username,
    avatarUrl: avatarUrl ?? this.avatarUrl,
    email: email ?? this.email,
    role: role ?? this.role,
    totalSolutions: totalSolutions ?? this.totalSolutions,
    totalReviews: totalReviews ?? this.totalReviews,
    rating: rating ?? this.rating,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
}
