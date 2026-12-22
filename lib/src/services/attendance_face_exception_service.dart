import 'dart:convert';

import 'package:dms_anp/src/Helper/Provider.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AttendanceFaceExceptionService {
  static Future<bool> isExempt() async {
    final prefs = await SharedPreferences.getInstance();
    final kryid = (prefs.getString('kryid') ?? '').trim();
    if (kryid.isEmpty || kryid.toLowerCase() == 'null') {
      throw StateError('KRYID sesi tidak tersedia');
    }

    final uri = Uri.parse(
      '${GlobalData.baseUrlProd}api/absensi/face_exception.jsp',
    ).replace(queryParameters: {'kryid': kryid});
    final response = await http.get(uri, headers: {
      'Accept': 'application/json',
      'Connection': 'close',
    }).timeout(const Duration(seconds: 12));
    if (response.statusCode != 200) {
      throw StateError('HTTP ${response.statusCode} saat cek pengecualian wajah');
    }

    final result = jsonDecode(response.body);
    if (result is! Map || result['status_code'].toString() != '200') {
      throw const FormatException('Respons pengecualian wajah tidak valid');
    }
    final data = result['data'];
    if (data is! Map || data['exempt'] is! bool) {
      throw const FormatException('Status pengecualian wajah tidak tersedia');
    }
    return data['exempt'] == true;
  }
}
