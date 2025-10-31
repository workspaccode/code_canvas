import 'dart:convert';
import 'dart:math';

import 'package:code_canvas/models/user.dart';
import 'package:code_canvas/services/secure_hive.dart';
import 'package:code_canvas/services/session_manager.dart';
import 'package:code_canvas/services/user_service.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

class AuthService {
  static const String _currentUserKey = 'current_user';

  Future<User?> getCurrentUser() async {
    final app = await SecureHive.openAppBox();
    final userJson = app.get(_currentUserKey);
    if (userJson == null) return null;
    try {
      return User.fromJson(jsonDecode(userJson));
    } catch (_) {
      return null;
    }
  }

  // Generate a random state parameter for security
  String _generateState() {
    final random = Random.secure();
    final values = List<int>.generate(16, (i) => random.nextInt(256));
    return base64Url.encode(values);
  }

  // Generate a code verifier and challenge for PKCE
  Map<String, String> _generatePKCE() {
    final random = Random.secure();
    final codeVerifier = base64Url.encode(
      List<int>.generate(32, (i) => random.nextInt(256)),
    );
    final bytes = utf8.encode(codeVerifier);
    final digest = sha256.convert(bytes);
    final codeChallenge = base64Url.encode(digest.bytes).replaceAll('=', '');
    return {'code_verifier': codeVerifier, 'code_challenge': codeChallenge};
  }

  // Initiate GitHub OAuth flow
  Future<void> initiateGitHubLogin() async {
    // Load environment variables
    await dotenv.load(fileName: ".env");

    final githubClientId = dotenv.env['GITHUB_CLIENT_ID'] ?? '';
    final githubRedirectUri = dotenv.env['GITHUB_REDIRECT_URL'] ?? '';

    if (githubClientId.isEmpty || githubRedirectUri.isEmpty) {
      throw Exception('GitHub OAuth credentials not configured properly');
    }

    final state = _generateState();
    final pkce = _generatePKCE();

    // Save state and code verifier for later validation
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('github_oauth_state', state);
    await prefs.setString('github_oauth_code_verifier', pkce['code_verifier']!);

    // Build GitHub OAuth URL
    final url = Uri.https('github.com', '/login/oauth/authorize', {
      'client_id': githubClientId,
      'redirect_uri': githubRedirectUri,
      'scope': 'user:email',
      'state': state,
      'code_challenge': pkce['code_challenge'],
      'code_challenge_method': 'S256',
    });

    // Launch the URL
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      throw Exception('Could not launch GitHub login page');
    }
  }

  // Handle GitHub OAuth callback
  Future<User> handleGitHubCallback(String code, String state) async {
    // Load environment variables
    await dotenv.load(fileName: ".env");

    final githubClientId = dotenv.env['GITHUB_CLIENT_ID'] ?? '';
    final githubClientSecret = dotenv.env['GITHUB_CLIENT_SECRET'] ?? '';
    final githubRedirectUri = dotenv.env['GITHUB_REDIRECT_URL'] ?? '';

    if (githubClientId.isEmpty ||
        githubClientSecret.isEmpty ||
        githubRedirectUri.isEmpty) {
      throw Exception('GitHub OAuth credentials not configured properly');
    }

    // Verify state parameter
    final prefs = await SharedPreferences.getInstance();
    final savedState = prefs.getString('github_oauth_state');

    if (savedState == null || savedState != state) {
      throw Exception('Invalid state parameter');
    }

    final codeVerifier = prefs.getString('github_oauth_code_verifier');
    if (codeVerifier == null) {
      throw Exception('Missing code verifier');
    }

    // Exchange code for access token
    final tokenResponse = await http.post(
      Uri.https('github.com', '/login/oauth/access_token'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'client_id': githubClientId,
        'client_secret': githubClientSecret,
        'code': code,
        'redirect_uri': githubRedirectUri,
        'state': state,
        'code_verifier': codeVerifier,
      }),
    );

    if (tokenResponse.statusCode != 200) {
      throw Exception('Failed to get access token');
    }

    final tokenData = jsonDecode(tokenResponse.body);
    final accessToken = tokenData['access_token'];

    if (accessToken == null) {
      throw Exception('Access token not found in response');
    }

    // Get user info from GitHub
    final userResponse = await http.get(
      Uri.https('api.github.com', '/user'),
      headers: {
        'Authorization': 'Bearer $accessToken',
        'Accept': 'application/vnd.github+json',
        'X-GitHub-Api-Version': '2022-11-28',
        'User-Agent': 'AlgoArena-App',
      },
    );

    if (userResponse.statusCode != 200) {
      throw Exception('Failed to get user info from GitHub');
    }

    final githubUser = jsonDecode(userResponse.body);
    final username = githubUser['login'];
    final githubId = githubUser['id'].toString();
    final avatarUrl =
        githubUser['avatar_url'] ??
        'https://avatars.githubusercontent.com/u/$githubId?v=4';
    final email = githubUser['email'] ?? '$username@users.noreply.github.com';

    // Clear OAuth state data
    await prefs.remove('github_oauth_state');
    await prefs.remove('github_oauth_code_verifier');

    // Create or update user in our system
    final userService = UserService();
    await userService.initializeData();

    final users = await userService.getAllUsers();
    User? user = users.where((u) => u.githubId == githubId).firstOrNull;

    final now = DateTime.now();
    if (user == null) {
      user = User(
        id: 'user_${DateTime.now().millisecondsSinceEpoch}',
        githubId: githubId,
        username: username,
        avatarUrl: avatarUrl,
        email: email,
        role: 'both',
        createdAt: now,
        updatedAt: now,
      );
      await userService.createUser(user);
    } else {
      // Update existing user info
      user = user.copyWith(
        username: username,
        avatarUrl: avatarUrl,
        email: email,
        updatedAt: now,
      );
      await userService.updateUser(user);
    }

    // Enforce single session (local). For cross-device, wire to Supabase.
    final session = SessionManager();
    final ok = await session.claimSession(username);
    if (!ok) {
      throw Exception('This GitHub username is active on another device.');
    }

    final app = await SecureHive.openAppBox();
    await app.put(_currentUserKey, jsonEncode(user.toJson()));
    return user;
  }

  Future<void> logout() async {
    final user = await getCurrentUser();
    if (user != null) {
      await SessionManager().releaseSession(user.username);
    }
    final app = await SecureHive.openAppBox();
    await app.delete(_currentUserKey);
  }

  Future<bool> isLoggedIn() async {
    final user = await getCurrentUser();
    return user != null;
  }
}
