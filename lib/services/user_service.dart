import 'dart:convert';
import 'package:code_canvas/models/user.dart';
import 'package:code_canvas/services/secure_hive.dart';

class UserService {
  static const String _usersKey = 'users';
  static bool _initialized = false;

  Future<void> initializeData() async {
    if (_initialized) return;
    final usersBox = await SecureHive.openUsersBox();
    if (!usersBox.containsKey(_usersKey)) {
      await _createSampleUsers();
    }
    _initialized = true;
  }

  Future<void> _createSampleUsers() async {
    final now = DateTime.now();
    final users = [
      User(
        id: 'user_1',
        githubId: 'gh_1',
        username: 'sarah_dev',
        avatarUrl: 'https://api.dicebear.com/7.x/avataaars/png?seed=sarah',
        email: 'sarah@github.com',
        role: 'both',
        totalSolutions: 45,
        totalReviews: 120,
        rating: 4.8,
        createdAt: now.subtract(const Duration(days: 180)),
        updatedAt: now,
      ),
      User(
        id: 'user_2',
        githubId: 'gh_2',
        username: 'alex_coder',
        avatarUrl: 'https://api.dicebear.com/7.x/avataaars/png?seed=alex',
        email: 'alex@github.com',
        role: 'solver',
        totalSolutions: 78,
        totalReviews: 0,
        rating: 4.6,
        createdAt: now.subtract(const Duration(days: 150)),
        updatedAt: now,
      ),
      User(
        id: 'user_3',
        githubId: 'gh_3',
        username: 'reviewer_pro',
        avatarUrl: 'https://api.dicebear.com/7.x/avataaars/png?seed=pro',
        email: 'pro@github.com',
        role: 'reviewer',
        totalSolutions: 0,
        totalReviews: 250,
        rating: 4.9,
        createdAt: now.subtract(const Duration(days: 200)),
        updatedAt: now,
      ),
      User(
        id: 'user_4',
        githubId: 'gh_4',
        username: 'code_master',
        avatarUrl: 'https://api.dicebear.com/7.x/avataaars/png?seed=master',
        email: 'master@github.com',
        role: 'both',
        totalSolutions: 120,
        totalReviews: 89,
        rating: 4.7,
        createdAt: now.subtract(const Duration(days: 220)),
        updatedAt: now,
      ),
      User(
        id: 'user_5',
        githubId: 'gh_5',
        username: 'algo_ninja',
        avatarUrl: 'https://api.dicebear.com/7.x/avataaars/png?seed=ninja',
        email: 'ninja@github.com',
        role: 'solver',
        totalSolutions: 95,
        totalReviews: 0,
        rating: 4.5,
        createdAt: now.subtract(const Duration(days: 90)),
        updatedAt: now,
      ),
    ];
    await _saveUsers(users);
  }

  Future<List<User>> getAllUsers() async {
    await initializeData();
    final box = await SecureHive.openUsersBox();
    final usersJson = box.get(_usersKey) as String?;
    if (usersJson == null) return [];
    try {
      final List<dynamic> decoded = jsonDecode(usersJson);
      return decoded.map((json) => User.fromJson(json)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<User?> getUserById(String id) async {
    final users = await getAllUsers();
    return users.where((u) => u.id == id).firstOrNull;
  }

  Future<void> createUser(User user) async {
    final users = await getAllUsers();
    users.add(user);
    await _saveUsers(users);
  }

  Future<void> updateUser(User user) async {
    final users = await getAllUsers();
    final index = users.indexWhere((u) => u.id == user.id);
    if (index != -1) {
      users[index] = user;
      await _saveUsers(users);
    }
  }

  Future<List<User>> getTopSolvers({int limit = 10}) async {
    final users = await getAllUsers();
    users.sort((a, b) => b.totalSolutions.compareTo(a.totalSolutions));
    return users.take(limit).toList();
  }

  Future<List<User>> getTopReviewers({int limit = 10}) async {
    final users = await getAllUsers();
    users.sort((a, b) => b.totalReviews.compareTo(a.totalReviews));
    return users.take(limit).toList();
  }

  Future<void> _saveUsers(List<User> users) async {
    final box = await SecureHive.openUsersBox();
    final usersJson = jsonEncode(users.map((u) => u.toJson()).toList());
    await box.put(_usersKey, usersJson);
  }
}
