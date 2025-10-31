import 'dart:convert';
import 'package:code_canvas/models/problem.dart';
import 'package:code_canvas/services/secure_hive.dart';

class ProblemService {
  static const String _problemsKey = 'problems';
  static bool _initialized = false;

  Future<void> initializeData() async {
    if (_initialized) return;
    final box = await SecureHive.openProblemsBox();
    if (!box.containsKey(_problemsKey)) {
      await _createSampleProblems();
    }
    _initialized = true;
  }

  Future<void> _createSampleProblems() async {
    final now = DateTime.now();
    final problems = [
      Problem(
        id: 'prob_1',
        title: 'Two Sum',
        description: 'Given an array of integers nums and an integer target, return indices of the two numbers such that they add up to target.\n\nYou may assume that each input would have exactly one solution, and you may not use the same element twice.',
        difficulty: 'Easy',
        category: 'Arrays',
        constraints: 'Time: O(n)\nSpace: O(n)',
        testCases: [
          TestCase(input: '[2,7,11,15], target = 9', expectedOutput: '[0,1]'),
          TestCase(input: '[3,2,4], target = 6', expectedOutput: '[1,2]'),
        ],
        totalSubmissions: 245,
        createdAt: now.subtract(const Duration(days: 60)),
        updatedAt: now,
      ),
      Problem(
        id: 'prob_2',
        title: 'Binary Tree Inorder Traversal',
        description: 'Given the root of a binary tree, return the inorder traversal of its nodes\' values.\n\nInorder traversal: Left -> Root -> Right',
        difficulty: 'Easy',
        category: 'Trees',
        constraints: 'The number of nodes in the tree is in the range [0, 100]',
        testCases: [
          TestCase(input: '[1,null,2,3]', expectedOutput: '[1,3,2]'),
          TestCase(input: '[1,2,3,4,5]', expectedOutput: '[4,2,5,1,3]'),
        ],
        totalSubmissions: 189,
        createdAt: now.subtract(const Duration(days: 55)),
        updatedAt: now,
      ),
      Problem(
        id: 'prob_3',
        title: 'Longest Substring Without Repeating Characters',
        description: 'Given a string s, find the length of the longest substring without repeating characters.',
        difficulty: 'Medium',
        category: 'Strings',
        constraints: '0 <= s.length <= 5 * 10^4\ns consists of English letters, digits, symbols and spaces.',
        testCases: [
          TestCase(input: '"abcabcbb"', expectedOutput: '3'),
          TestCase(input: '"bbbbb"', expectedOutput: '1'),
          TestCase(input: '"pwwkew"', expectedOutput: '3'),
        ],
        totalSubmissions: 312,
        createdAt: now.subtract(const Duration(days: 50)),
        updatedAt: now,
      ),
      Problem(
        id: 'prob_4',
        title: 'Valid Parentheses',
        description: 'Given a string s containing just the characters \'(\', \')\', \'{\', \'}\', \'[\' and \']\', determine if the input string is valid.\n\nAn input string is valid if:\n1. Open brackets must be closed by the same type of brackets.\n2. Open brackets must be closed in the correct order.',
        difficulty: 'Easy',
        category: 'Stack',
        constraints: '1 <= s.length <= 10^4\ns consists of parentheses only \'()[]{}\'.',
        testCases: [
          TestCase(input: '"()"', expectedOutput: 'true'),
          TestCase(input: '"()[]{}"', expectedOutput: 'true'),
          TestCase(input: '"(]"', expectedOutput: 'false'),
        ],
        totalSubmissions: 278,
        createdAt: now.subtract(const Duration(days: 45)),
        updatedAt: now,
      ),
      Problem(
        id: 'prob_5',
        title: 'Maximum Subarray',
        description: 'Given an integer array nums, find the contiguous subarray (containing at least one number) which has the largest sum and return its sum.',
        difficulty: 'Medium',
        category: 'Dynamic Programming',
        constraints: '1 <= nums.length <= 10^5\n-10^4 <= nums[i] <= 10^4',
        testCases: [
          TestCase(input: '[-2,1,-3,4,-1,2,1,-5,4]', expectedOutput: '6'),
          TestCase(input: '[1]', expectedOutput: '1'),
          TestCase(input: '[5,4,-1,7,8]', expectedOutput: '23'),
        ],
        totalSubmissions: 195,
        createdAt: now.subtract(const Duration(days: 40)),
        updatedAt: now,
      ),
      Problem(
        id: 'prob_6',
        title: 'Clone Graph',
        description: 'Given a reference of a node in a connected undirected graph, return a deep copy (clone) of the graph.',
        difficulty: 'Medium',
        category: 'Graphs',
        constraints: 'The number of nodes in the graph is in the range [0, 100]',
        testCases: [
          TestCase(input: '[[2,4],[1,3],[2,4],[1,3]]', expectedOutput: '[[2,4],[1,3],[2,4],[1,3]]'),
          TestCase(input: '[[]]', expectedOutput: '[[]]'),
        ],
        totalSubmissions: 167,
        createdAt: now.subtract(const Duration(days: 35)),
        updatedAt: now,
      ),
      Problem(
        id: 'prob_7',
        title: 'Merge K Sorted Lists',
        description: 'You are given an array of k linked-lists lists, each linked-list is sorted in ascending order. Merge all the linked-lists into one sorted linked-list and return it.',
        difficulty: 'Hard',
        category: 'Linked Lists',
        constraints: 'k == lists.length\n0 <= k <= 10^4\n0 <= lists[i].length <= 500',
        testCases: [
          TestCase(input: '[[1,4,5],[1,3,4],[2,6]]', expectedOutput: '[1,1,2,3,4,4,5,6]'),
          TestCase(input: '[]', expectedOutput: '[]'),
        ],
        totalSubmissions: 98,
        createdAt: now.subtract(const Duration(days: 30)),
        updatedAt: now,
      ),
      Problem(
        id: 'prob_8',
        title: 'Coin Change',
        description: 'You are given an integer array coins representing coins of different denominations and an integer amount representing a total amount of money. Return the fewest number of coins that you need to make up that amount.',
        difficulty: 'Medium',
        category: 'Dynamic Programming',
        constraints: '1 <= coins.length <= 12\n1 <= coins[i] <= 2^31 - 1\n0 <= amount <= 10^4',
        testCases: [
          TestCase(input: 'coins = [1,2,5], amount = 11', expectedOutput: '3'),
          TestCase(input: 'coins = [2], amount = 3', expectedOutput: '-1'),
        ],
        totalSubmissions: 156,
        createdAt: now.subtract(const Duration(days: 25)),
        updatedAt: now,
      ),
      Problem(
        id: 'prob_9',
        title: 'Binary Search',
        description: 'Given an array of integers nums which is sorted in ascending order, and an integer target, write a function to search target in nums. If target exists, then return its index. Otherwise, return -1.',
        difficulty: 'Easy',
        category: 'Binary Search',
        constraints: '1 <= nums.length <= 10^4\n-10^4 < nums[i], target < 10^4\nAll the integers in nums are unique.',
        testCases: [
          TestCase(input: 'nums = [-1,0,3,5,9,12], target = 9', expectedOutput: '4'),
          TestCase(input: 'nums = [-1,0,3,5,9,12], target = 2', expectedOutput: '-1'),
        ],
        totalSubmissions: 223,
        createdAt: now.subtract(const Duration(days: 20)),
        updatedAt: now,
      ),
      Problem(
        id: 'prob_10',
        title: 'Trapping Rain Water',
        description: 'Given n non-negative integers representing an elevation map where the width of each bar is 1, compute how much water it can trap after raining.',
        difficulty: 'Hard',
        category: 'Arrays',
        constraints: 'n == height.length\n1 <= n <= 2 * 10^4\n0 <= height[i] <= 10^5',
        testCases: [
          TestCase(input: '[0,1,0,2,1,0,1,3,2,1,2,1]', expectedOutput: '6'),
          TestCase(input: '[4,2,0,3,2,5]', expectedOutput: '9'),
        ],
        totalSubmissions: 78,
        createdAt: now.subtract(const Duration(days: 15)),
        updatedAt: now,
      ),
    ];
    await _saveProblems(problems);
  }

  Future<List<Problem>> getAllProblems() async {
    await initializeData();
    final box = await SecureHive.openProblemsBox();
    final problemsJson = box.get(_problemsKey) as String?;
    if (problemsJson == null) return [];
    try {
      final List<dynamic> decoded = jsonDecode(problemsJson);
      return decoded.map((json) => Problem.fromJson(json)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<Problem?> getProblemById(String id) async {
    final problems = await getAllProblems();
    return problems.where((p) => p.id == id).firstOrNull;
  }

  Future<List<Problem>> filterByDifficulty(String difficulty) async {
    final problems = await getAllProblems();
    return problems.where((p) => p.difficulty == difficulty).toList();
  }

  Future<List<Problem>> filterByCategory(String category) async {
    final problems = await getAllProblems();
    return problems.where((p) => p.category == category).toList();
  }

  Future<void> updateProblem(Problem problem) async {
    final problems = await getAllProblems();
    final index = problems.indexWhere((p) => p.id == problem.id);
    if (index != -1) {
      problems[index] = problem;
      await _saveProblems(problems);
    }
  }

  Future<void> _saveProblems(List<Problem> problems) async {
    final box = await SecureHive.openProblemsBox();
    final problemsJson = jsonEncode(problems.map((p) => p.toJson()).toList());
    await box.put(_problemsKey, problemsJson);
  }
}
