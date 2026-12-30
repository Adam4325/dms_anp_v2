import 'dart:convert';

import 'package:dms_anp/src/Helper/Provider.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

enum SessionStatus { active, expired, unavailable }

class DmsSession {
  static const tokenKey = 'dms_session_id';
  static const _pendingLogout = 'dms_pending_logout';

  static Future<SessionStatus> _send(
    String method,
    String token,
    String device,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('${GlobalData.baseUrl}api/authorize_v19.jsp'),
        body: {'method': method, 'session_id': token, 'imeiid': device},
      ).timeout(const Duration(seconds: 8));
      if (response.statusCode != 200) return SessionStatus.unavailable;
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      switch (data['status_code'].toString()) {
        case '200':
          return SessionStatus.active;
        case '401':
          return SessionStatus.expired;
        default:
          return SessionStatus.unavailable;
      }
    } catch (_) {
      return SessionStatus.unavailable;
    }
  }

  static Future<SessionStatus> check(SharedPreferences prefs) async {
    final token = prefs.getString(tokenKey) ?? '';
    if (token.isEmpty) {
      return prefs.getString('loginname') == 'MECHANIC'
          ? SessionStatus.active
          : SessionStatus.expired;
    }
    final status = await _send('session-check', token, prefs.getString('androidID') ?? '');
    if (prefs.getString(tokenKey) != token) return SessionStatus.unavailable;
    return status;
  }

  static Future<void> retryLogout(SharedPreferences prefs) async {
    final pending = prefs.getStringList(_pendingLogout);
    if (pending == null || pending.length != 2) return;
    final status = await _send('session-logout', pending.first, pending.last);
    final current = prefs.getStringList(_pendingLogout);
    if (status != SessionStatus.unavailable &&
        current != null && current.length == 2 && current.first == pending.first) {
      await prefs.remove(_pendingLogout);
    }
  }

  static Future<void> logout(SharedPreferences prefs) async {
    final token = prefs.getString(tokenKey);
    final device = prefs.getString('androidID') ?? '';
    final pending = token == null ? prefs.getStringList(_pendingLogout) : [token, device];
    await prefs.clear();
    if (pending != null) {
      await prefs.setStringList(_pendingLogout, pending);
      await retryLogout(prefs);
    }
  }
}
