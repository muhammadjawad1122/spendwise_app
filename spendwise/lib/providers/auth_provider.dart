import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/app_user.dart';
import '../services/api_client.dart';
import '../utils/money.dart';

/// Keeps the logged-in user and the saved token.
/// Screens read it with `context.watch<AuthProvider>()` or `context.read<AuthProvider>()`.
class AuthProvider extends ChangeNotifier {
  AuthProvider() {
    _api.onUnauthorized = _handleUnauthorized;
  }

  static const _tokenKey = 'auth_token';

  final ApiClient _api = ApiClient.instance;
  AppUser? _user;
  bool _initializing = true;
  bool _busy = false;

  AppUser? get user => _user;
  bool get isLoggedIn => _user != null;
  bool get initializing => _initializing;
  bool get busy => _busy;

  /// Stores the user and applies their currency everywhere.
  void _setUser(AppUser? user) {
    _user = user;
    Money.code = user?.currency ?? 'PKR';
  }

  /// Runs once at startup: if a token is saved, ask the server who we are.
  Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(_tokenKey);
      if (token != null && token.isNotEmpty) {
        _api.setToken(token);
        final data = await _api.get('/api/auth/me');
        _setUser(AppUser.fromJson(Map<String, dynamic>.from(data as Map)));
      }
    } on ApiException catch (e) {
      if (e.statusCode == 401) {
        await _clearToken(); // token expired
      } else {
        _api.setToken(null); // server unreachable: show login, keep token saved
      }
    } catch (_) {
      _api.setToken(null);
    }
    _initializing = false;
    notifyListeners();
  }

  /// Returns null on success, or an error message to show.
  Future<String?> login(String email, String password) {
    return _authenticate('/api/auth/login', {
      'email': email.trim(),
      'password': password,
    });
  }

  /// Returns null on success, or an error message to show.
  Future<String?> register(String name, String email, String password) {
    return _authenticate('/api/auth/register', {
      'name': name.trim(),
      'email': email.trim(),
      'password': password,
    });
  }

  Future<String?> _authenticate(String path, Map<String, dynamic> body) async {
    _busy = true;
    notifyListeners();
    try {
      final data =
          Map<String, dynamic>.from(await _api.post(path, body: body) as Map);
      final token = data['token'] as String?;
      if (token == null) {
        return 'The server did not return a token. Make sure the app backend (with the edits) is running.';
      }
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_tokenKey, token);
      _api.setToken(token);
      _setUser(AppUser.fromJson(Map<String, dynamic>.from(data['user'] as Map)));
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Something went wrong. Please try again.';
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  /// Changes the name and/or currency. Returns an error message or null.
  Future<String?> updateProfile({String? name, String? currency}) async {
    try {
      final body = <String, dynamic>{
        'name': ?name?.trim(),
        'currency': ?currency,
      };
      final data = Map<String, dynamic>.from(
          await _api.patch('/api/users/me', body: body) as Map);
      _setUser(AppUser.fromJson(Map<String, dynamic>.from(data['user'] as Map)));
      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Could not update your profile.';
    }
  }

  /// Returns an error message or null.
  Future<String?> changePassword(String current, String next) async {
    try {
      await _api.patch('/api/users/me/password', body: {
        'currentPassword': current,
        'newPassword': next,
      });
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Could not change the password.';
    }
  }

  Future<void> logout() async {
    try {
      await _api.post('/api/auth/logout');
    } catch (_) {
      // even if the server cannot be reached, log out on this device
    }
    await _clearToken();
    _setUser(null);
    notifyListeners();
  }

  Future<void> _handleUnauthorized() async {
    await _clearToken();
    _setUser(null);
    notifyListeners();
  }

  Future<void> _clearToken() async {
    _api.setToken(null);
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }
}
