import 'package:dms_anp/src/pages/pb/PrCreateTab.dart' show PoCreateTab;
import 'package:dms_anp/src/Helper/Provider.dart';
import 'package:dms_anp/src/pages/ViewDashboard.dart';
import 'package:dms_anp/src/pages/po/PoDetail.dart';
import 'package:dms_anp/src/pages/po/PoReceiveDetailPage.dart';
import 'package:flutter/material.dart';
import 'package:dms_anp/src/pages/po/ViewDetailApproved.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:http/http.dart' as http;
import 'package:dms_anp/src/Helper/globals.dart' as globals;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:convert';
import 'dart:io';

import '../../flusbar.dart';

// Warna tema soft orange pastel
final Color primaryOrange = Color(0xFFFF8C69); // Soft orange
final Color lightOrange = Color(0xFFFFF4E6); // Very light orange
final Color accentOrange = Color(0xFFFFB347); // Peach orange
final Color darkOrange = Color(0xFFE07B39); // Darker orange
final Color backgroundColor = Color(0xFFFFFAF5); // Cream white
final Color cardColor = Color(0xFFFFF8F0); // Light cream
final Color shadowColor = Color(0x20FF8C69); // Soft orange shadow

class PoHeaderPage extends StatefulWidget {
  PoHeaderPage({Key? key}) : super(key: key);

  @override
  _PoHeaderPageState createState() => _PoHeaderPageState();
}

class _PoHeaderPageState extends State<PoHeaderPage> {
  GlobalKey globalScaffoldKey = GlobalKey<ScaffoldState>();
  List poList = []; //
  final _listRequests = <String, int>{};
  bool isLoading = true;
  String searchQuery = '';
  List poApprovedListGte5jt = [];
  List poApprovedListLt5jt = [];
  bool isLoadingApprovedGte5jt = true;
  bool isLoadingApprovedLt5jt = true;
  String searchApprovedQueryGte5jt = '';
  String searchApprovedQueryLt5jt = '';
  List poPrintList = [];
  bool isLoadingPoPrint = true;
  String searchPoPrintQuery = '';
  List poReceiveList = [];
  bool isLoadingPoReceive = false;
  String searchPoReceiveQuery = '';
  List outstandingPrList = [];
  bool isLoadingOutstandingPr = true;
  String searchOutstandingPrQuery = '';
  List<Map<String, dynamic>> outstandingPrDetailList = [];

  String _j(dynamic row, List<String> keys) {
    if (row is! Map) return '';
    for (final k in keys) {
      final v = row[k];
      if (v != null && v.toString().trim().isNotEmpty) {
        return v.toString();
      }
    }
    return '';
  }

  @override
  void initState() {
    super.initState();
    fetchOutstandingPrData('');
    fetchPoData('');
    fetchPoApprovedDataLt5jt('');
    fetchPoApprovedDataGte5jt('');
    fetchPoReceiveHeader('');
    fetchPoPrintData('');
    if (EasyLoading.isShow) {
      EasyLoading.dismiss();
    }
  }

  _goBack(BuildContext context) {
    Navigator.pushReplacement(
        context, MaterialPageRoute(builder: (context) => ViewDashboard()));
  }

  Future<void> fetchPoData(String search) async {
    const key = 'fetchPoData';
    final request = (_listRequests[key] ?? 0) + 1;
    _listRequests[key] = request;
    //OUTSTANDING
    SharedPreferences prefs = await SharedPreferences.getInstance();
    if (!mounted || _listRequests[key] != request) return;
    var username = prefs.getString('name');
    setState(() {
      isLoading = true;
    });
    // final hasAksesPO = globals.akses_pages != null &&
    //     globals.akses_pages.where((x) => (x == "PO" && username=="ADMIN") || (x == "PO" && username=="ETIENNE") || (x == "PO" && username=="BUDI")).isNotEmpty;
    final hasAksesPO = globals.akses_pages != null &&
        globals.akses_pages
            .where((x) => x == "PO" || username == "ADMIN")
            .isNotEmpty;
    print('hakases ${username}');
    if (hasAksesPO) {
      try {
        var baseUrl = GlobalData.baseUrl +
            'api/po/po_header.jsp?method=list-po-header&search=${Uri.encodeQueryComponent(search.trim())}';
        print("po_header");
        print(baseUrl);
        var url = Uri.parse(baseUrl);
        var res = await http.get(url);
        if (!mounted || _listRequests[key] != request) return;

        if (res.statusCode == 200) {
          setState(() {
            poList = json.decode(res.body);
            isLoading = false;
          });
        } else {
          throw Exception("Failed to load data");
        }
      } catch (e) {
        if (!mounted || _listRequests[key] != request) return;
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Future<void> fetchOutstandingPrData(String search) async {
    const key = 'fetchOutstandingPrData';
    final request = (_listRequests[key] ?? 0) + 1;
    _listRequests[key] = request;
    SharedPreferences prefs = await SharedPreferences.getInstance();
    if (!mounted || _listRequests[key] != request) return;
    var username = prefs.getString('name');
    final hasAksesPO = globals.akses_pages != null &&
        globals.akses_pages
            .where((x) => x == "PO" || username == "ADMIN")
            .isNotEmpty;
    if (hasAksesPO) {
      setState(() {
        isLoadingOutstandingPr = true;
      });
      try {
        print('${GlobalData.baseUrl}api/po/list_header_oustanding_pr.jsp');
        final url = Uri.parse(
                '${GlobalData.baseUrl}api/po/list_header_oustanding_pr.jsp')
            .replace(queryParameters: {
          if (search.trim().isNotEmpty) 'search': search.trim(),
        });
        print(url);
        final res = await http.get(url);
        if (!mounted || _listRequests[key] != request) return;
        if (res.statusCode == 200) {
          final body = json.decode(res.body);
          if (body is Map &&
              (body['status']?.toString().toLowerCase() == 'success' ||
                  body['status_code']?.toString() == '200')) {
            setState(() {
              outstandingPrList = body['data'] is List ? body['data'] : [];
              isLoadingOutstandingPr = false;
            });
            return;
          } else if (body is List) {
            setState(() {
              outstandingPrList = body;
              isLoadingOutstandingPr = false;
            });
            return;
          }
        }
      } catch (e) {
        if (!mounted || _listRequests[key] != request) return;
        // Endpoint belum ada, fallback ke list kosong.
      }
    }
    setState(() {
      outstandingPrList = [];
      isLoadingOutstandingPr = false;
    });
  }

  Future<void> fetchOutstandingPrDetail(String pbnbr) async {
    setState(() {
      outstandingPrDetailList = [];
    });
    try {
      final url = Uri.parse(
              '${GlobalData.baseUrl}api/po/list_detail_outsanding_pr.jsp') //ponbr=ANPR26002728&method=getDetailPR
          .replace(queryParameters: {
        'method': 'getDetailPR',
        'pbnbr': pbnbr,
      });
      print(url);
      final res = await http.get(url);
      if (res.statusCode == 200) {
        final body = json.decode(res.body);
        if (body is Map &&
            (body['status']?.toString().toLowerCase() == 'success' ||
                body['status_code']?.toString() == '200')) {
          final data = body['data'];
          if (data is List) {
            setState(() {
              outstandingPrDetailList = data
                  .whereType<Map>()
                  .map((e) => Map<String, dynamic>.from(e))
                  .toList();
            });
            return;
          }
        } else if (body is List) {
          setState(() {
            outstandingPrDetailList = body
                .whereType<Map>()
                .map((e) => Map<String, dynamic>.from(e))
                .toList();
          });
          return;
        }
      }
    } catch (_) {}
    setState(() {
      outstandingPrDetailList = [];
    });
  }

  Widget _buildSearchFieldBox({
    required String hintText,
    required ValueChanged<String> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: TextField(
        style: const TextStyle(fontSize: 13, color: Colors.black87),
        cursorColor: primaryOrange,
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: TextStyle(fontSize: 12, color: Colors.grey.shade500),
          filled: true,
          fillColor: lightOrange,
          isDense: true,
          contentPadding:
              const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0x59FFB347), width: 1),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0x59FFB347), width: 1),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: primaryOrange, width: 1.5),
          ),
          prefixIcon: Icon(Icons.search, color: primaryOrange, size: 20),
        ),
        onChanged: onChanged,
      ),
    );
  }

  Widget buildSearchField() {
    return _buildSearchFieldBox(
      hintText: "Cari Vendor / PO Number",
      onChanged: (val) {
        searchQuery = val;
        fetchPoData(searchQuery);
      },
    );
  }

  Widget buildSearchFieldOutstandingPr() {
    return _buildSearchFieldBox(
      hintText: "Cari PR Number / Warehouse / User",
      onChanged: (val) {
        searchOutstandingPrQuery = val;
        fetchOutstandingPrData(searchOutstandingPrQuery);
      },
    );
  }

  Future<void> _showOutstandingPrDetailDialog(String pbnbr) async {
    if (!EasyLoading.isShow) {
      EasyLoading.show();
    }
    await fetchOutstandingPrDetail(pbnbr);
    if (EasyLoading.isShow) {
      EasyLoading.dismiss();
    }
    if (!mounted) return;
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor: cardColor,
        titlePadding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        contentPadding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
        actionsPadding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
        title: Text(
          'Detail Outstanding PR ($pbnbr)',
          style: TextStyle(
            color: darkOrange,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: outstandingPrDetailList.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text('Tidak ada detail untuk $pbnbr',
                      style: const TextStyle(color: Colors.grey)),
                )
              : ListView.separated(
                  shrinkWrap: true,
                  itemCount: outstandingPrDetailList.length,
                  separatorBuilder: (_, __) =>
                      const Divider(height: 14, color: Color(0x25FFB347)),
                  itemBuilder: (context, idx) {
                    final d = outstandingPrDetailList[idx];
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _kv('PBNBR', _j(d, ['pbnbr', 'PBNBR'])),
                        _kv('PBLINENBR', _j(d, ['pblinenbr', 'PBLINENBR'])),
                        _kv('ITDITEMID', _j(d, ['itditemid', 'ITDITEMID'])),
                        _kv('PARTNAME', _j(d, ['partname', 'PARTNAME'])),
                        _kv('MERK', _j(d, ['merk', 'MERK'])),
                        _kv('GENUINENO', _j(d, ['genuineno', 'GENUINENO'])),
                        _kv('IDTYPE', _j(d, ['idtype', 'IDTYPE'])),
                        _kv('IDACCESS', _j(d, ['idaccess', 'IDACCESS'])),
                        _kv('TYPEPO', _j(d, ['typepo', 'TYPEPO'])),
                        _kv('TOWAREHOUSE',
                            _j(d, ['towarehouse', 'TOWAREHOUSE'])),
                        _kv('QTY', _j(d, ['qty', 'QTY'])),
                        _kv('UOMID', _j(d, ['uomid', 'UOMID'])),
                        _kv('PBNOTES', _j(d, ['pbnotes', 'PBNOTES'])),
                      ],
                    );
                  },
                ),
        ),
        actions: [
          ElevatedButton.icon(
            icon: const Icon(Icons.close, size: 16, color: Colors.white),
            label: const Text('Tutup',
                style: TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold)),
            style: pmBtnStyle(accentOrange),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  Future<void> fetchPoApprovedDataGte5jt(String search) async {
    const key = 'fetchPoApprovedDataGte5jt';
    final request = (_listRequests[key] ?? 0) + 1;
    _listRequests[key] = request;
    SharedPreferences prefs = await SharedPreferences.getInstance();
    if (!mounted || _listRequests[key] != request) return;
    var username = prefs.getString('name');
    // final hasAksesPO = globals.akses_pages != null &&
    //     globals.akses_pages
    //         .where((x) => (x == "PO" && (
    //             username == "ADMIN" ||
    //             username == "ETIENNE" ||
    //             username == "BUDI")))
    //         .isNotEmpty;

    final hasAksesPO = globals.akses_pages != null &&
        globals.akses_pages.where((x) => (x == "PO")).isNotEmpty;
    print('hasAksesPO Approved');
    print('username ${username}');
    if (hasAksesPO) {
      setState(() {
        isLoadingApprovedGte5jt = true;
      });
      try {
        var baseUrl = GlobalData.baseUrl +
            'api/po/list_approved_po.jsp?method=list-po&userid=${Uri.encodeQueryComponent(username ?? "")}' +
            (search.isNotEmpty ? '&search=${Uri.encodeQueryComponent(search.trim())}' : '');
        print(baseUrl);
        var url = Uri.parse(baseUrl);
        var res = await http.get(url);
        if (!mounted || _listRequests[key] != request) return;
        if (res.statusCode == 200) {
          var body = json.decode(res.body);
          if (body is Map &&
              (body['status_code'] == '200' || body['status_code'] == 200)) {
            setState(() {
              poApprovedListGte5jt = body['data'] ?? [];
              isLoadingApprovedGte5jt = false;
            });
          } else {
            setState(() {
              poApprovedListGte5jt = [];
              isLoadingApprovedGte5jt = false;
            });
          }
        } else {
          throw Exception("Failed to load approved data");
        }
      } catch (e) {
        if (!mounted || _listRequests[key] != request) return;
        setState(() {
          isLoadingApprovedGte5jt = false;
        });
      }
    } else {
      setState(() {
        poApprovedListGte5jt = [];
        isLoadingApprovedGte5jt = false;
      });
    }
  }

  Future<void> fetchPoApprovedDataLt5jt(String search) async {
    const key = 'fetchPoApprovedDataLt5jt';
    final request = (_listRequests[key] ?? 0) + 1;
    _listRequests[key] = request;
    SharedPreferences prefs = await SharedPreferences.getInstance();
    if (!mounted || _listRequests[key] != request) return;
    var username = prefs.getString('name');
    final hasAksesPO = globals.akses_pages != null &&
        globals.akses_pages
            .where((x) => (x == "PO" || username == "ADMIN"))
            .isNotEmpty;
    print('hasAksesPO Approved');
    print('username ${username}');
    if (hasAksesPO) {
      setState(() {
        isLoadingApprovedLt5jt = true;
      });
      try {
        var baseUrl = GlobalData.baseUrl +
            'api/po/list_approved_po2.jsp?method=list-po' +
            (search.isNotEmpty ? '&search=${Uri.encodeQueryComponent(search.trim())}' : '');
        print(baseUrl);
        var url = Uri.parse(baseUrl);
        var res = await http.get(url);
        if (!mounted || _listRequests[key] != request) return;
        if (res.statusCode == 200) {
          var body = json.decode(res.body);
          if (body is Map &&
              (body['status_code'] == '200' || body['status_code'] == 200)) {
            setState(() {
              poApprovedListLt5jt = body['data'] ?? [];
              print("poApprovedListLt5jt");
              print(poApprovedListLt5jt);
              isLoadingApprovedLt5jt = false;
            });
          } else {
            setState(() {
              poApprovedListLt5jt = [];
              isLoadingApprovedLt5jt = false;
            });
          }
        } else {
          throw Exception("Failed to load approved data");
        }
      } catch (e) {
        if (!mounted || _listRequests[key] != request) return;
        setState(() {
          isLoadingApprovedLt5jt = false;
        });
      }
    } else {
      setState(() {
        poApprovedListLt5jt = [];
        isLoadingApprovedLt5jt = false;
      });
    }
  }

  Future<void> fetchPoPrintData(String search, {String? ponbr}) async {
    const key = 'fetchPoPrintData';
    final request = (_listRequests[key] ?? 0) + 1;
    _listRequests[key] = request;
    SharedPreferences prefs = await SharedPreferences.getInstance();
    if (!mounted || _listRequests[key] != request) return;
    var username = prefs.getString('name');
    final hasAksesPO = globals.akses_pages != null &&
        globals.akses_pages
            .where((x) => x == "PO" || username == "ADMIN")
            .isNotEmpty;
    if (hasAksesPO) {
      setState(() {
        isLoadingPoPrint = true;
      });
      try {
        final queryParams = <String, String>{
          'method': 'list-print-po',
        };
        if (search.trim().isNotEmpty) {
          queryParams['search'] = search.trim();
        }
        //ponbr = "ANPO26001086";//
        if (ponbr != null && ponbr.trim().isNotEmpty) {
          queryParams['ponbr'] = ponbr.trim();
        }

        final url = Uri.parse('${GlobalData.baseUrl}api/po/list_print_po.jsp')
            .replace(queryParameters: queryParams);
        final res = await http.get(url);
        if (!mounted || _listRequests[key] != request) return;
        if (res.statusCode == 200) {
          final body = json.decode(res.body);
          if (body is Map && body['status'] == 'success') {
            final fetchedList = body['data'] is List ? body['data'] : [];
            setState(() {
              poPrintList = fetchedList;
              isLoadingPoPrint = false;
            });
          } else {
            setState(() {
              poPrintList = [];
              isLoadingPoPrint = false;
            });
          }
        } else {
          throw Exception("Failed to load print data");
        }
      } catch (e) {
        if (!mounted || _listRequests[key] != request) return;
        setState(() {
          isLoadingPoPrint = false;
        });
      }
    } else {
      setState(() {
        poPrintList = [];
        isLoadingPoPrint = false;
      });
    }
  }

  Future<void> fetchPoReceiveHeader(String search) async {
    const key = 'fetchPoReceiveHeader';
    final request = (_listRequests[key] ?? 0) + 1;
    _listRequests[key] = request;
    SharedPreferences prefs = await SharedPreferences.getInstance();
    if (!mounted || _listRequests[key] != request) return;
    var username = prefs.getString('name');
    final hasAksesPO = globals.akses_pages != null &&
        globals.akses_pages
            .where((x) => x == "PO" || username == "ADMIN")
            .isNotEmpty;
    if (!hasAksesPO) {
      setState(() {
        poReceiveList = [];
        isLoadingPoReceive = false;
      });
      return;
    }
    setState(() {
      isLoadingPoReceive = true;
    });
    try {
      final url = Uri.parse('${GlobalData.baseUrl}api/po/po_receive_header.jsp')
          .replace(queryParameters: {
        if (search.trim().isNotEmpty) 'search': search.trim(),
      });
      final res = await http.get(url);
        if (!mounted || _listRequests[key] != request) return;
      if (res.statusCode == 200) {
        final body = json.decode(res.body);
        if (body is Map &&
            (body['status_code'] == 200 ||
                body['status_code']?.toString() == '200')) {
          final fetched = body['data'] is List ? body['data'] : [];
          setState(() {
            poReceiveList = fetched;
            isLoadingPoReceive = false;
          });
          return;
        }
        if (body is Map && body['data'] is List) {
          setState(() {
            poReceiveList = body['data'];
            isLoadingPoReceive = false;
          });
          return;
        }
        if (body is List) {
          setState(() {
            poReceiveList = body;
            isLoadingPoReceive = false;
          });
          return;
        }
      }
    } catch (e) {
      if (!mounted || _listRequests[key] != request) return;
      // ignore
    }
    setState(() {
      poReceiveList = [];
      isLoadingPoReceive = false;
    });
  }

  String _buildPoPrintReportUrl(String ponbr, String cpyname) {
    final uri = Uri.parse(
            '${GlobalData.baseUrlOri}reporting/report_it_po_mobile.jsp') //
        //final uri = Uri.parse('${GlobalData.baseUrl}api/po/report_it_po_mobile.jsp')//
        .replace(queryParameters: {
      'method': 'print-po-view-pdf',
      //'jasperFile': 'rpt_order_barang',
      'jasperFile': 'rpt_order_barangap_DMS',
      'viewer': 'pdf',
      'fieldName': 'PONBR',
      'fieldValue': ponbr, //ANPO26001086
      'viewName': 'vpoprintnew',
      'cpyname': cpyname,
    }); //
    print(uri.toString());
    return uri.toString();
  }

  Future<String> _downloadPoPrintPdfToTempFile(String ponbr) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String cpyname = prefs.getString('cpyname').toString() ?? "";
    final reportUrl = _buildPoPrintReportUrl(ponbr, cpyname);
    print("PO Print PDF URL: $reportUrl");
    final uri = Uri.parse(reportUrl);
    final res = await http.get(uri);
    if (res.statusCode != 200) {
      throw Exception("HTTP ${res.statusCode}");
    }
    final tempDir = await getTemporaryDirectory();
    final safeName =
        'po_print_${ponbr.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_')}.pdf';
    final file = File('${tempDir.path}/$safeName');
    await file.writeAsBytes(res.bodyBytes, flush: true);
    return file.path;
  }

  Future<void> _sendPoPrintToEmail(
      {required String ponbr,
      required String email,
      required String cpyname}) async {
    final safePonbr = ponbr.trim();
    final safeEmail = email.trim();
    if (safePonbr.isEmpty) {
      alert(
          globalScaffoldKey.currentContext!, 2, "PONBR tidak valid", "warning");
      return;
    }
    if (safeEmail.isEmpty) {
      alert(globalScaffoldKey.currentContext!, 2, "Email tujuan kosong",
          "warning");
      return;
    }
    try {
      final sendUri =
          Uri.parse('${GlobalData.baseUrlOri}reporting/send_po_print_email.jsp')
              .replace(queryParameters: {
        'ponbr': safePonbr,
        'email': safeEmail,
        'cpyname': cpyname,
      });
      print("PO Send Email URL: $sendUri");
      final res = await http.get(sendUri);
      if (res.statusCode == 200) {
        final body = json.decode(res.body);
        final isSuccess = (body is Map &&
            ((body['status'] == 'success') ||
                (body['status_code'] == 200) ||
                (body['status_code'] == '200')));
        if (isSuccess) {
          alert(globalScaffoldKey.currentContext!, 1,
              "Email PO $safePonbr berhasil dikirim ke $safeEmail", "success");
        } else {
          final message = body is Map
              ? (body['message']?.toString() ?? 'Gagal kirim email')
              : 'Gagal kirim email';
          alert(globalScaffoldKey.currentContext!, 0, message, "error");
        }
      } else {
        String serverMessage = 'Gagal kirim email. HTTP ${res.statusCode}';
        try {
          final body = json.decode(res.body);
          if (body is Map && body['message'] != null) {
            serverMessage = body['message'].toString();
          }
        } catch (_) {}
        alert(globalScaffoldKey.currentContext!, 0, serverMessage, "error");
      }
    } catch (e) {
      alert(globalScaffoldKey.currentContext!, 0,
          "Gagal kirim email: ${e.toString()}", "error");
    }
  }

  Future<bool> _confirmSendPoPrintEmail(
      BuildContext ctx, String ponbr, String email) async {
    final result = await showDialog<bool>(
      context: ctx,
      builder: (dialogContext) => AlertDialog(
        title: Text('Konfirmasi'),
        content: Text('Kirim email PO $ponbr ke $email?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text('No'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text('Yes'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  Future<void> _showPoPrintPdfDialog({
    required String ponbr,
    required String email,
  }) async {
    final safePonbr = ponbr.trim();
    if (safePonbr.isEmpty) {
      alert(globalScaffoldKey.currentContext!, 2, "PONBR tidak valid",
          "warning"); //
      return;
    }

    final pdfFuture = _downloadPoPrintPdfToTempFile(safePonbr);

    bool isSending = false;
    await showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              insetPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 20),
              title: Text("View PDF - $safePonbr"),
              contentPadding: EdgeInsets.fromLTRB(12, 12, 12, 8),
              content: SizedBox(
                width: double.maxFinite,
                height: MediaQuery.of(ctx).size.height * 0.72,
                child: Column(
                  mainAxisSize: MainAxisSize.max,
                  children: [
                    Expanded(
                      child: FutureBuilder<String>(
                        future: pdfFuture,
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  CircularProgressIndicator(
                                      color: primaryOrange),
                                  SizedBox(height: 8),
                                  Text("Menyiapkan PDF..."),
                                ],
                              ),
                            );
                          }
                          if (snapshot.hasError || !snapshot.hasData) {
                            return Center(
                              child: Padding(
                                padding: const EdgeInsets.all(12.0),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.picture_as_pdf_outlined,
                                        size: 40, color: Colors.grey),
                                    SizedBox(height: 8),
                                    Text(
                                      "PDF tidak dapat ditampilkan di dialog.",
                                      textAlign: TextAlign.center,
                                    ),
                                    SizedBox(height: 8),
                                    ElevatedButton(
                                      onPressed: () async {
                                        SharedPreferences prefs =
                                            await SharedPreferences
                                                .getInstance();
                                        String cpyname = prefs
                                                .getString('cpyname')
                                                .toString() ??
                                            "";
                                        final uri = Uri.parse(
                                            _buildPoPrintReportUrl(
                                                safePonbr, cpyname));
                                        if (await canLaunchUrl(uri)) {
                                          await launchUrl(uri,
                                              mode: LaunchMode
                                                  .externalApplication);
                                        }
                                      },
                                      child: Text("Buka di Browser"),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 25),
                            child: PDFView(
                              filePath: snapshot.data!,
                              enableSwipe: true,
                              swipeHorizontal: false,
                              autoSpacing: false,
                              pageFling: false,
                            ),
                          );
                        },
                      ),
                    ),
                    SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: darkOrange,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: isSending
                            ? null
                            : () async {
                                SharedPreferences prefs =
                                    await SharedPreferences.getInstance();
                                String cpyname =
                                    prefs.getString('cpyname').toString() ?? "";
                                final confirmed =
                                    await _confirmSendPoPrintEmail(
                                        ctx, safePonbr, email);
                                if (!confirmed) return;
                                setDialogState(() => isSending = true);

                                await _sendPoPrintToEmail(
                                    ponbr: safePonbr,
                                    email: email,
                                    cpyname: cpyname);
                                if (ctx.mounted) {
                                  setDialogState(() => isSending = false);
                                }
                              },
                        icon: isSending
                            ? SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.white),
                              )
                            : Icon(Icons.email_outlined, size: 18),
                        label: Text(isSending ? "Sending..." : "Send to Email"),
                      ),
                    ),
                    SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: Text("Close"),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget buildSearchFieldApprovedLesThan5jt() {
    return _buildSearchFieldBox(
      hintText: "Cari Vendor / Nomor PO < 5jt",
      onChanged: (val) {
        searchApprovedQueryLt5jt = val;
        fetchPoApprovedDataLt5jt(searchApprovedQueryLt5jt);
      },
    );
  }

  Widget buildSearchFieldApproved() {
    return _buildSearchFieldBox(
      hintText: "Cari Vendor / Nomor PO >= 5jt",
      onChanged: (val) {
        searchApprovedQueryGte5jt = val;
        fetchPoApprovedDataGte5jt(searchApprovedQueryGte5jt);
      },
    );
  }

  Widget buildSearchFieldPoPrint() {
    return _buildSearchFieldBox(
      hintText: "Cari PO Number / Email",
      onChanged: (val) {
        searchPoPrintQuery = val;
        fetchPoPrintData(searchPoPrintQuery);
      },
    );
  }

  Widget buildSearchFieldPoReceive() {
    return _buildSearchFieldBox(
      hintText: "Cari trx / PO / vendor / nota",
      onChanged: (val) {
        searchPoReceiveQuery = val;
        fetchPoReceiveHeader(searchPoReceiveQuery);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, dynamic result) {
        if (didPop) return;
        _goBack(context);
      },
      child: DefaultTabController(
        key: globalScaffoldKey,
        length: 7,
        child: Scaffold(
          backgroundColor: backgroundColor,
          appBar: AppBar(
            elevation: 2,
            backgroundColor: primaryOrange,
            foregroundColor: Colors.white,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios, size: 20, color: Colors.white),
              onPressed: () {
                _goBack(context);
              },
            ),
            title: const Text("PO",
                style: TextStyle(
                    fontWeight: FontWeight.bold, color: Colors.white)),
            bottom: TabBar(
              indicatorColor: Colors.white,
              indicatorWeight: 3,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white70,
              labelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
              unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 12),
              isScrollable: true,
              labelPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              onTap: (index) async {
                final refresh = switch (index) {
                  1 => () => fetchPoApprovedDataLt5jt(searchApprovedQueryLt5jt),
                  2 => () => fetchPoApprovedDataGte5jt(searchApprovedQueryGte5jt),
                  3 => () => fetchPoData(searchQuery),
                  4 => () => fetchOutstandingPrData(searchOutstandingPrQuery),
                  5 => () => fetchPoPrintData(searchPoPrintQuery),
                  6 => () => fetchPoReceiveHeader(searchPoReceiveQuery),
                  _ => null,
                };
                if (refresh == null) return;
                if (!EasyLoading.isShow) EasyLoading.show();
                try {
                  await refresh();
                } finally {
                  if (EasyLoading.isShow) EasyLoading.dismiss();
                }
              },
              tabs: const [
                Tab(
                  icon: Icon(Icons.add_circle_outline, size: 20, color: Colors.white),
                  text: 'Create PO',
                ),
                Tab(
                  icon: Icon(Icons.check_circle_outline, size: 20, color: Colors.white),
                  text: 'PO Appv < 5jt',
                ),
                Tab(
                  icon: Icon(Icons.verified_outlined, size: 20, color: Colors.white),
                  text: 'PO Appv >= 5jt',
                ),
                Tab(
                  icon: Icon(Icons.assignment_outlined, size: 20, color: Colors.white),
                  text: 'Outstanding PO',
                ),
                Tab(
                  icon: Icon(Icons.pending_actions_outlined, size: 20, color: Colors.white),
                  text: 'Outstanding PR',
                ),
                Tab(
                  icon: Icon(Icons.print_outlined, size: 20, color: Colors.white),
                  text: 'PO Print',
                ),
                Tab(
                  icon: Icon(Icons.inventory_2_outlined, size: 20, color: Colors.white),
                  text: 'PO Receive',
                ),
              ],
            ),
          ),
          body: TabBarView(
            children: [
              const PoCreateTab(),
              Column(
                children: <Widget>[
                  buildSearchFieldApprovedLesThan5jt(),
                  Expanded(
                    child: isLoadingApprovedLt5jt
                        ? Center(
                            child:
                                CircularProgressIndicator(color: primaryOrange))
                        : poApprovedListLt5jt.isEmpty
                            ? Center(
                                child: Text("Tidak ada data",
                                    style: TextStyle(color: Colors.grey)))
                            : ListView.builder(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                itemCount: poApprovedListLt5jt.length,
                                itemBuilder: (context, index) {
                                  var po = poApprovedListLt5jt[index];
                                  final ponbr =
                                      (po['ponbr'] ?? '').toString();
                                  return _pmListCard(
                                    title: ponbr,
                                    trailing: _badge("< 5JT",
                                        bg: const Color(0xFFE8F5E9),
                                        fg: const Color(0xFF2E7D32)),
                                    children: [
                                      _kv("Warehouse",
                                          (po['towarehouse'] ?? '').toString()),
                                      _kv("Po Date",
                                          (po['podate'] ?? '').toString()),
                                      _kv("Vendor ID",
                                          (po['vendorid'] ?? '').toString()),
                                      _kv("Po Notes",
                                          (po['ponotes'] ?? '').toString()),
                                      _kv("Notes",
                                          (po['notes'] ?? '').toString()),
                                    ],
                                    action: Row(
                                      children: [
                                        ElevatedButton.icon(
                                          icon: const Icon(
                                              Icons.visibility_outlined,
                                              size: 16,
                                              color: Colors.white),
                                          label: const Text("Detail",
                                              style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.white)),
                                          style: pmBtnStyle(accentOrange),
                                          onPressed: () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) =>
                                                    ViewDetailApproved(
                                                        ponbr: ponbr),
                                              ),
                                            );
                                          },
                                        ),
                                        const SizedBox(width: 8),
                                        ElevatedButton.icon(
                                          icon: const Icon(
                                              Icons.check_circle_outline,
                                              size: 16,
                                              color: Colors.white),
                                          label: const Text("Approve",
                                              style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.white)),
                                          style: pmBtnStyle(
                                              const Color(0xFF2E7D32)),
                                          onPressed: () async {
                                            showDialog(
                                              context: context,
                                              builder: (ctx) => AlertDialog(
                                                shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            16)),
                                                backgroundColor: cardColor,
                                                titlePadding:
                                                    const EdgeInsets.fromLTRB(
                                                        16, 16, 16, 0),
                                                contentPadding:
                                                    const EdgeInsets.fromLTRB(
                                                        16, 12, 16, 8),
                                                actionsPadding:
                                                    const EdgeInsets.fromLTRB(
                                                        16, 0, 16, 12),
                                                title: Row(
                                                  children: [
                                                    Icon(
                                                        Icons
                                                            .check_circle_outline,
                                                        color: darkOrange,
                                                        size: 22),
                                                    const SizedBox(width: 8),
                                                    Text('Konfirmasi Approve',
                                                        style: TextStyle(
                                                            color: darkOrange,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            fontSize: 16)),
                                                  ],
                                                ),
                                                content: Text(
                                                    'Approve PO $ponbr?'),
                                                actions: [
                                                  TextButton(
                                                    onPressed: () =>
                                                        Navigator.pop(ctx),
                                                    child: Text('Batal',
                                                        style: TextStyle(
                                                            color: Colors
                                                                .grey
                                                                .shade700)),
                                                  ),
                                                  ElevatedButton(
                                                    style: pmBtnStyle(
                                                        const Color(0xFF2E7D32)),
                                                    onPressed: () async {
                                                      Navigator.pop(ctx);
                                                      SharedPreferences prefs =
                                                          await SharedPreferences
                                                              .getInstance();
                                                      var username =
                                                          prefs.getString(
                                                              'name');
                                                      if (!EasyLoading
                                                          .isShow) {
                                                        EasyLoading.show();
                                                      }
                                                      try {
                                                        final uri = Uri.parse(
                                                            GlobalData.baseUrl +
                                                                'api/po/approved_po.jsp?method=approve-po&ponbr=$ponbr&userid=${Uri.encodeQueryComponent(username ?? "")}');
                                                        final res = await http
                                                            .get(uri)
                                                            .timeout(const Duration(
                                                                seconds: 30));
                                                        if (res.statusCode ==
                                                            200) {
                                                          final body =
                                                              json.decode(
                                                                  res.body);
                                                          final code = body
                                                                  is Map
                                                              ? body[
                                                                  'status_code']
                                                              : null;
                                                          final msg = body is Map
                                                              ? (body['message']
                                                                      ?.toString() ??
                                                                  '')
                                                              : '';
                                                          if (code == '200' ||
                                                              code == 200) {
                                                            alert(
                                                                globalScaffoldKey
                                                                    .currentContext!,
                                                                1,
                                                                msg.isNotEmpty
                                                                    ? msg
                                                                    : 'PO berhasil di-approve',
                                                                'success');
                                                            await fetchPoApprovedDataLt5jt(
                                                                searchApprovedQueryLt5jt);
                                                            await fetchPoData(
                                                                searchQuery);
                                                          } else {
                                                            alert(
                                                                globalScaffoldKey
                                                                    .currentContext!,
                                                                0,
                                                                msg.isNotEmpty
                                                                    ? msg
                                                                    : 'Gagal approve PO',
                                                                'error');
                                                          }
                                                        } else {
                                                          alert(
                                                              globalScaffoldKey
                                                                  .currentContext!,
                                                              0,
                                                              'Server error: ${res.statusCode}',
                                                              'error');
                                                        }
                                                      } catch (e) {
                                                        alert(
                                                            globalScaffoldKey
                                                                .currentContext!,
                                                            2,
                                                            'Please check your internet connection.',
                                                            'warning');
                                                      } finally {
                                                        if (EasyLoading
                                                            .isShow) {
                                                          EasyLoading.dismiss();
                                                        }
                                                      }
                                                    },
                                                    child: const Text('Approve',
                                                        style: TextStyle(
                                                            color: Colors.white,
                                                            fontWeight:
                                                                FontWeight
                                                                    .bold)),
                                                  ),
                                                ],
                                              ),
                                            );
                                          },
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                  ),
                ],
              ),
              Column(
                children: <Widget>[
                  buildSearchFieldApproved(),
                  Expanded(
                    child: isLoadingApprovedGte5jt
                        ? Center(
                            child: CircularProgressIndicator(
                                color: primaryOrange)) //
                        : poApprovedListGte5jt.isEmpty
                            ? Center(
                                child: Text("Tidak ada data",
                                    style: TextStyle(color: Colors.grey)))
                            : ListView.builder(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                itemCount: poApprovedListGte5jt.length,
                                itemBuilder: (context, index) {
                                  var po = poApprovedListGte5jt[index];
                                  final ponbr =
                                      (po['ponbr'] ?? '').toString();
                                  return _pmListCard(
                                    title: ponbr,
                                    trailing: _badge(">= 5JT",
                                        bg: const Color(0xFFE1F5FE),
                                        fg: const Color(0xFF0277BD)),
                                    children: [
                                      _kv("Warehouse",
                                          (po['towarehouse'] ?? '').toString()),
                                      _kv("Po Date",
                                          (po['podate'] ?? '').toString()),
                                      _kv("Vendor ID",
                                          (po['vendorid'] ?? '').toString()),
                                      _kv("Po Notes",
                                          (po['ponotes'] ?? '').toString()),
                                      _kv("Notes",
                                          (po['notes'] ?? '').toString()),
                                    ],
                                    action: Row(
                                      children: [
                                        ElevatedButton.icon(
                                          icon: const Icon(
                                              Icons.visibility_outlined,
                                              size: 16,
                                              color: Colors.white),
                                          label: const Text("Detail",
                                              style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.white)),
                                          style: pmBtnStyle(accentOrange),
                                          onPressed: () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) =>
                                                    ViewDetailApproved(
                                                        ponbr: ponbr),
                                              ),
                                            );
                                          },
                                        ),
                                        const SizedBox(width: 8),
                                        ElevatedButton.icon(
                                          icon: const Icon(
                                              Icons.check_circle_outline,
                                              size: 16,
                                              color: Colors.white),
                                          label: const Text("Approve",
                                              style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.white)),
                                          style: pmBtnStyle(
                                              const Color(0xFF2E7D32)),
                                          onPressed: () async {
                                            showDialog(
                                              context: context,
                                              builder: (ctx) => AlertDialog(
                                                shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            16)),
                                                backgroundColor: cardColor,
                                                titlePadding:
                                                    const EdgeInsets.fromLTRB(
                                                        16, 16, 16, 0),
                                                contentPadding:
                                                    const EdgeInsets.fromLTRB(
                                                        16, 12, 16, 8),
                                                actionsPadding:
                                                    const EdgeInsets.fromLTRB(
                                                        16, 0, 16, 12),
                                                title: Row(
                                                  children: [
                                                    Icon(
                                                        Icons
                                                            .check_circle_outline,
                                                        color: darkOrange,
                                                        size: 22),
                                                    const SizedBox(width: 8),
                                                    Text('Konfirmasi Approve',
                                                        style: TextStyle(
                                                            color: darkOrange,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            fontSize: 16)),
                                                  ],
                                                ),
                                                content: Text(
                                                    'Approve PO $ponbr?'),
                                                actions: [
                                                  TextButton(
                                                    onPressed: () =>
                                                        Navigator.pop(ctx),
                                                    child: Text('Batal',
                                                        style: TextStyle(
                                                            color: Colors
                                                                .grey
                                                                .shade700)),
                                                  ),
                                                  ElevatedButton(
                                                    style: pmBtnStyle(
                                                        const Color(0xFF2E7D32)),
                                                    onPressed: () async {
                                                      Navigator.pop(ctx);
                                                      SharedPreferences prefs =
                                                          await SharedPreferences
                                                              .getInstance();
                                                      var username =
                                                          prefs.getString(
                                                              'name');
                                                      if (!EasyLoading
                                                          .isShow) {
                                                        EasyLoading.show();
                                                      }
                                                      try {
                                                        final uri = Uri.parse(
                                                            GlobalData.baseUrl +
                                                                'api/po/approved_po.jsp?method=approve-po&ponbr=$ponbr&userid=${Uri.encodeQueryComponent(username ?? "")}');
                                                        final res = await http
                                                            .get(uri)
                                                            .timeout(const Duration(
                                                                seconds: 30));
                                                        if (res.statusCode ==
                                                            200) {
                                                          final body =
                                                              json.decode(
                                                                  res.body);
                                                          final code = body
                                                                  is Map
                                                              ? body[
                                                                  'status_code']
                                                              : null;
                                                          final msg = body is Map
                                                              ? (body['message']
                                                                      ?.toString() ??
                                                                  '')
                                                              : '';
                                                          if (code == '200' ||
                                                              code == 200) {
                                                            alert(
                                                                globalScaffoldKey
                                                                    .currentContext!,
                                                                1,
                                                                msg.isNotEmpty
                                                                    ? msg
                                                                    : 'PO berhasil di-approve',
                                                                'success');
                                                            await fetchPoApprovedDataGte5jt(
                                                                searchApprovedQueryGte5jt);
                                                            await fetchPoData(
                                                                searchQuery);
                                                          } else {
                                                            alert(
                                                                globalScaffoldKey
                                                                    .currentContext!,
                                                                0,
                                                                msg.isNotEmpty
                                                                    ? msg
                                                                    : 'Gagal approve PO',
                                                                'error');
                                                          }
                                                        } else {
                                                          alert(
                                                              globalScaffoldKey
                                                                  .currentContext!,
                                                              0,
                                                              'Server error: ${res.statusCode}',
                                                              'error');
                                                        }
                                                      } catch (e) {
                                                        alert(
                                                            globalScaffoldKey
                                                                .currentContext!,
                                                            2,
                                                            'Please check your internet connection.',
                                                            'warning');
                                                      } finally {
                                                        if (EasyLoading
                                                            .isShow) {
                                                          EasyLoading.dismiss();
                                                        }
                                                      }
                                                    },
                                                    child: const Text('Approve',
                                                        style: TextStyle(
                                                            color: Colors.white,
                                                            fontWeight:
                                                                FontWeight
                                                                    .bold)),
                                                  ),
                                                ],
                                              ),
                                            );
                                          },
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                  ),
                ],
              ),
              Column(
                children: <Widget>[
                  buildSearchField(),
                  Expanded(
                    child: isLoading
                        ? Center(
                            child:
                                CircularProgressIndicator(color: primaryOrange))
                        : poList.isEmpty
                            ? Center(
                                child: Text("Tidak ada data",
                                    style: TextStyle(color: Colors.grey)))
                            : ListView.builder(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                itemCount: poList.length,
                                itemBuilder: (context, index) {
                                  var po = poList[index];
                                  final ponbr =
                                      (po['ponbr'] ?? '').toString();
                                  return _pmListCard(
                                    title: ponbr,
                                    trailing: _badge("OUTSTANDING",
                                        bg: const Color(0xFFFFF3E0),
                                        fg: const Color(0xFFE65100)),
                                    children: [
                                      _kv("CpyName",
                                          (po['cpyname'] ?? '').toString()),
                                      _kv("PoNBR", ponbr),
                                      _kv("Warehouse",
                                          (po['towarehouse'] ?? '').toString()),
                                      _kv("Po Date",
                                          (po['podate'] ?? '').toString()),
                                      _kv("Loc",
                                          (po['locid'] ?? '').toString()),
                                      _kv("Notes",
                                          (po['notes'] ?? '').toString()),
                                    ],
                                    action: Row(
                                      children: [
                                        ElevatedButton.icon(
                                          icon: const Icon(Icons.info_outline,
                                              size: 16, color: Colors.white),
                                          label: const Text("Detail",
                                              style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.white)),
                                          style: pmBtnStyle(accentOrange),
                                          onPressed: () {
                                            if (!EasyLoading.isShow) {
                                              EasyLoading.show();
                                            }
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) =>
                                                    PoDetail(ponbr: ponbr),
                                              ),
                                            );
                                          },
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                  ),
                ],
              ),
              Column(
                children: <Widget>[
                  buildSearchFieldOutstandingPr(),
                  Expanded(
                    child: isLoadingOutstandingPr
                        ? Center(
                            child:
                                CircularProgressIndicator(color: primaryOrange))
                        : outstandingPrList.isEmpty
                            ? Center(
                                child: Text("Tidak ada data",
                                    style: TextStyle(color: Colors.grey)))
                            : ListView.builder(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                itemCount: outstandingPrList.length,
                                itemBuilder: (context, index) {
                                  final pr = outstandingPrList[index];
                                  final pbnbr = _j(pr, ['pbnbr', 'PBNBR']);
                                  return _pmListCard(
                                    title: pbnbr,
                                    trailing: _badge("PR",
                                        bg: const Color(0xFFE3F2FD),
                                        fg: const Color(0xFF1565C0)),
                                    children: [
                                      _kv("PBDATE",
                                          _j(pr, ['pbdate', 'PBDATE'])),
                                      _kv("PBNBR", pbnbr),
                                      _kv("TYPEPO",
                                          _j(pr, ['typepo', 'TYPEPO'])),
                                      _kv(
                                          "TOWAREHOUSE",
                                          _j(pr, [
                                            'towarehouse',
                                            'TOWAREHOUSE'
                                          ])),
                                      _kv("PBNOTES",
                                          _j(pr, ['pbnotes', 'PBNOTES'])),
                                      _kv(
                                          "CREATED_USER",
                                          _j(pr, [
                                            'created_user',
                                            'CREATED_USER'
                                          ])),
                                      _kv(
                                          "CREATED_DATETIME",
                                          _j(pr, [
                                            'created_datetime',
                                            'CREATED_DATETIME'
                                          ])),
                                    ],
                                    action: Row(
                                      children: [
                                        ElevatedButton.icon(
                                          icon: const Icon(
                                              Icons.visibility_outlined,
                                              size: 16,
                                              color: Colors.white),
                                          label: const Text("View Detail",
                                              style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.white)),
                                          style: pmBtnStyle(accentOrange),
                                          onPressed: () {
                                            _showOutstandingPrDetailDialog(
                                                pbnbr);
                                          },
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                  ),
                ],
              ),
              Column(
                children: <Widget>[
                  buildSearchFieldPoPrint(),
                  Expanded(
                    child: isLoadingPoPrint
                        ? Center(
                            child:
                                CircularProgressIndicator(color: primaryOrange))
                        : poPrintList.isEmpty
                            ? Center(
                                child: Text("Tidak ada data",
                                    style: TextStyle(color: Colors.grey)))
                            : ListView.builder(
                                padding: EdgeInsets.fromLTRB(
                                  8,
                                  4,
                                  8,
                                  28 + MediaQuery.of(context).padding.bottom,
                                ),
                                itemCount: poPrintList.length,
                                itemBuilder: (context, index) {
                                  var po = poPrintList[index];
                                  final ponbr =
                                      (po['ponbr'] ?? '').toString().trim();
                                  final cpyemail =
                                      (po['cpyemail'] ?? '').toString().trim();
                                  return _pmListCard(
                                    title: ponbr,
                                    trailing: _badge("PRINT",
                                        bg: const Color(0xFFEDE7F6),
                                        fg: const Color(0xFF512DA8)),
                                    children: [
                                      _kv("Po Date",
                                          (po['podate'] ?? '').toString()),
                                      _kv("Warehouse",
                                          (po['towarehouse'] ?? '').toString()),
                                      _kv("Vendor ID",
                                          (po['vendorid'] ?? '').toString()),
                                      _kv("Po Notes",
                                          (po['ponotes'] ?? '').toString()),
                                      _kv("Email",
                                          (po['cpyemail'] ?? '').toString()),
                                    ],
                                    action: Row(
                                      children: [
                                        ElevatedButton.icon(
                                          icon: const Icon(
                                              Icons.picture_as_pdf_outlined,
                                              size: 16,
                                              color: Colors.white),
                                          label: const Text("View PDF",
                                              style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.white)),
                                          style: pmBtnStyle(accentOrange),
                                          onPressed: () => _showPoPrintPdfDialog(
                                              ponbr: ponbr, email: cpyemail),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                  ),
                ],
              ),
              Column(
                children: <Widget>[
                  buildSearchFieldPoReceive(),
                  Expanded(
                    child: isLoadingPoReceive
                        ? Center(
                            child:
                                CircularProgressIndicator(color: primaryOrange))
                        : poReceiveList.isEmpty
                            ? Center(
                                child: Text("Tidak ada data",
                                    style: TextStyle(color: Colors.grey)))
                            : ListView.builder(
                                padding: EdgeInsets.fromLTRB(
                                  8,
                                  4,
                                  8,
                                  28 + MediaQuery.of(context).padding.bottom,
                                ),
                                itemCount: poReceiveList.length,
                                itemBuilder: (context, index) {
                                  final row = poReceiveList[index];
                                  final trx = _j(
                                      row, ['itxinvtrannbr', 'ITXINVTRANNBR']);
                                  final trxd = _j(row,
                                      ['itxinvtrandate', 'ITXINVTRANDATE']);
                                  final wh =
                                      _j(row, ['towarehouse', 'TOWAREHOUSE']);
                                  final nota =
                                      _j(row, ['notanumber', 'NOTANUMBER']);
                                  final pon = _j(row, ['ponbr', 'PONBR']);
                                  final vendor = _j(row, ['vendor', 'VENDOR']);
                                  final cu =
                                      _j(row, ['created_user', 'CREATED_USER']);
                                  return _pmListCard(
                                    title: trx.isNotEmpty ? trx : pon,
                                    trailing: _badge("RECEIVE",
                                        bg: const Color(0xFFE0F2F1),
                                        fg: const Color(0xFF00695C)),
                                    children: [
                                      _kv("Tanggal", trxd),
                                      _kv("Warehouse", wh),
                                      _kv("Nota", nota),
                                      _kv("PO", pon),
                                      _kv("Vendor", vendor),
                                      _kv("User", cu),
                                    ],
                                    action: Row(
                                      children: [
                                        ElevatedButton.icon(
                                          icon: const Icon(
                                              Icons.receipt_long_outlined,
                                              size: 16,
                                              color: Colors.white),
                                          label: const Text("Detail",
                                              style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.white)),
                                          style: pmBtnStyle(accentOrange),
                                          onPressed: trx.isEmpty
                                              ? null
                                              : () {
                                                  Navigator.push(
                                                    context,
                                                    MaterialPageRoute(
                                                      builder: (ctx) =>
                                                          PoReceiveDetailPage(
                                                        itxinvtrannbr: trx,
                                                      ),
                                                    ),
                                                  );
                                                },
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class FrmPoHeader extends StatefulWidget {
  final Map<String, dynamic> po;
  const FrmPoHeader({Key? key, required this.po}) : super(key: key);
  @override
  State<FrmPoHeader> createState() => _FrmPoHeaderState();
}

Widget _pmListCard({
  required String title,
  Widget? trailing,
  required List<Widget> children,
  Widget? action,
}) {
  return Container(
    margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: cardColor,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: const Color(0x59FFB347), width: 0.8),
      boxShadow: const [
        BoxShadow(
          color: Color(0x20FF8C69),
          spreadRadius: 1,
          blurRadius: 6,
          offset: Offset(0, 3),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: const BoxDecoration(
            color: Color(0xFFFFF4E6),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(14),
              topRight: Radius.circular(14),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFE07B39),
                    fontSize: 15,
                  ),
                ),
              ),
              if (trailing != null) trailing,
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ...children,
              if (action != null) ...[
                const SizedBox(height: 10),
                const Divider(height: 1, color: Color(0x25FF8C69)),
                const SizedBox(height: 10),
                action,
              ],
            ],
          ),
        ),
      ],
    ),
  );
}

Widget _badge(String text,
    {Color bg = const Color(0xFFFFE8D6), Color fg = const Color(0xFFE07B39)}) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(6),
    ),
    child: Text(
      text,
      style: TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.bold),
    ),
  );
}

ButtonStyle pmBtnStyle(Color bg) => ElevatedButton.styleFrom(
      backgroundColor: bg,
      foregroundColor: Colors.white,
      elevation: 0,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    );

Widget _kv(String label, String value) {
  if (value.trim().isEmpty || value == 'null') return const SizedBox.shrink();
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 2.5),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 4,
          child: Text(
            label,
            style: TextStyle(
              color: Colors.grey.shade700,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const SizedBox(
          width: 10,
          child: Text(
            ":",
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey, fontSize: 12),
          ),
        ),
        Expanded(
          flex: 6,
          child: Text(
            value,
            textAlign: TextAlign.left,
            style: const TextStyle(
              color: Colors.black87,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );
}

class _FrmPoHeaderState extends State<FrmPoHeader> {
  final TextEditingController txtPonbr = TextEditingController();
  final TextEditingController txtPodate = TextEditingController();
  final TextEditingController txtPembayaran = TextEditingController();
  final TextEditingController txtNotes = TextEditingController();
  String selVendor = "[select]";
  List<String> vendorItems = ["[select]"];
  String selWarehouse = "";
  String selTypePo = "INVENTORY";

  @override
  void initState() {
    super.initState();
    txtPonbr.text = widget.po['ponbr']?.toString() ?? '';
    final podate =
        widget.po['podate']?.toString() ?? _formatDate(DateTime.now());
    txtPodate.text = podate;
    txtPembayaran.text = widget.po['pembayaran']?.toString() ?? '';
    txtNotes.text = widget.po['notes']?.toString() ?? '';
    selVendor = widget.po['vendorid']?.toString() ?? "[select]";
    if (selVendor != "[select]" && !vendorItems.contains(selVendor)) {
      vendorItems = ["[select]", selVendor];
    }
    selWarehouse = widget.po['towarehouse']?.toString() ?? "";
    selTypePo = widget.po['typepo']?.toString().isNotEmpty == true
        ? widget.po['typepo'].toString()
        : "INVENTORY";
  }

  String _formatDate(DateTime d) {
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final dd = d.day.toString().padLeft(2, '0');
    return "$y-$m-$dd";
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final selected = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year - 10),
      lastDate: DateTime(now.year + 10),
    );
    if (selected != null) {
      setState(() {
        txtPodate.text = _formatDate(selected);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: primaryOrange,
        foregroundColor: Colors.white,
        title: Text("FrmPoHeader"),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(12),
        child: Container(
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(color: shadowColor, blurRadius: 8, offset: Offset(0, 4))
            ],
          ),
          padding: EdgeInsets.all(12),
          child: Column(
            children: [
              _buildRowField("Purchase Order Number",
                  _buildReadonly(txtPonbr, "* Auto Generate")),
              SizedBox(height: 10),
              _buildRowField("Purchase Order Date", _buildDate(txtPodate)),
              SizedBox(height: 10),
              _buildRowField(
                  "Vendor",
                  _buildDropdown(
                    value: selVendor,
                    items: vendorItems,
                    onChanged: (v) =>
                        setState(() => selVendor = v ?? selVendor),
                    trailing: Material(
                      color: accentOrange,
                      borderRadius: BorderRadius.circular(6),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(6),
                        onTap: () async {
                          final res = await Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => FrmMasterVendor()),
                          );
                          if (res != null && res is String && res.isNotEmpty) {
                            setState(() {
                              selVendor = res;
                              if (!vendorItems.contains(res)) {
                                vendorItems = ["[select]", res];
                              }
                            });
                          }
                        },
                        child: Padding(
                          padding:
                              EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          child: Center(
                              child: Text("Add Vendor",
                                  style: TextStyle(
                                      color: Colors.white, fontSize: 12))),
                        ),
                      ),
                    ),
                  )),
              SizedBox(height: 10),
              _buildRowField(
                  "To Warehouse",
                  _buildDropdown(
                    value: selWarehouse.isEmpty ? "" : selWarehouse,
                    items: [""],
                    onChanged: (v) =>
                        setState(() => selWarehouse = v ?? selWarehouse),
                  )),
              SizedBox(height: 10),
              _buildRowField(
                  "Type Po",
                  _buildDropdown(
                    value: selTypePo,
                    items: [
                      "INVENTORY",
                      "OPEX",
                      "CAPEX",
                      "INVESTASI",
                      "STOCK",
                      "BK",
                      "RND",
                      "MATERIAL"
                    ],
                    onChanged: (v) =>
                        setState(() => selTypePo = v ?? selTypePo),
                  )),
              SizedBox(height: 10),
              _buildRowField("Pembayaran", _buildNumber(txtPembayaran)),
              SizedBox(height: 10),
              _buildRowField("Notes", _buildSingleLine(txtNotes)),
              SizedBox(height: 16),
              Row(
                children: [
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) =>
                                PoDetail(ponbr: txtPonbr.text)),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accentOrange,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding:
                          EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6)),
                    ),
                    child: Text("Transaction Detail"),
                  ),
                  SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accentOrange,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding:
                          EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6)), //
                    ),
                    child: Text("PO Approve"),
                  ),
                  SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryOrange,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding:
                          EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6)),
                    ),
                    child: Text("Edit"),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRowField(String label, Widget field) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: 170,
          child: Text(label,
              style: TextStyle(fontSize: 13, color: Colors.black87)),
        ),
        Expanded(child: field),
      ],
    );
  }

  Widget _buildReadonly(TextEditingController c, String helper) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: c,
            readOnly: true,
            decoration: InputDecoration(
              filled: true,
              fillColor: lightOrange,
              isDense: true,
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none),
            ),
          ),
        ),
        SizedBox(width: 8),
        Text(helper, style: TextStyle(fontSize: 12, color: Colors.black54)),
      ],
    );
  }

  Widget _buildDate(TextEditingController c) {
    return TextField(
      controller: c,
      readOnly: true,
      decoration: InputDecoration(
        filled: true,
        fillColor: lightOrange,
        isDense: true,
        contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        suffixIcon: IconButton(
            icon: Icon(Icons.date_range, color: primaryOrange),
            onPressed: _pickDate),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide.none),
      ),
    );
  }

  Widget _buildDropdown({
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
    Widget? trailing,
  }) {
    return Row(
      children: [
        Expanded(
          child: DropdownButtonFormField<String>(
            //
            initialValue: items.contains(value) ? value : null,
            items: items
                .map((e) => DropdownMenuItem<String>(
                      value: e,
                      child: Text(e.isEmpty ? "" : e),
                    ))
                .toList(),
            onChanged: onChanged,
            isDense: true,
            decoration: InputDecoration(
              filled: true,
              fillColor: lightOrange,
              isDense: true,
              contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none),
            ),
          ),
        ),
        if (trailing != null) ...[
          SizedBox(width: 8),
          ConstrainedBox(
            constraints: BoxConstraints.tightFor(width: 110, height: 36),
            child: trailing,
          ),
        ]
      ],
    );
  }

  Widget _buildNumber(TextEditingController c) {
    return TextField(
      controller: c,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        filled: true,
        fillColor: lightOrange,
        isDense: true,
        contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide.none),
      ),
    );
  } //

  Widget _buildSingleLine(TextEditingController c) {
    return TextField(
      controller: c,
      decoration: InputDecoration(
        filled: true,
        fillColor: lightOrange,
        isDense: true,
        contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide.none),
      ),
    );
  }
}

class FrmMasterVendor extends StatefulWidget {
  const FrmMasterVendor({Key? key}) : super(key: key);
  @override
  State<FrmMasterVendor> createState() => _FrmMasterVendorState();
}

class _FrmMasterVendorState extends State<FrmMasterVendor> {
  final TextEditingController txtVendorId = TextEditingController();
  final TextEditingController txtNamaVendor = TextEditingController();
  final TextEditingController txtAlamatVendor = TextEditingController();
  final TextEditingController txtContactPerson = TextEditingController();
  final TextEditingController txtTelp = TextEditingController();
  String selStatus = "Non Active";

  @override
  void initState() {
    super.initState();
    txtVendorId.text = "";
    txtNamaVendor.text = "";
    txtAlamatVendor.text = "";
    txtContactPerson.text = "";
    txtTelp.text = "";
    selStatus = "Non Active";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: primaryOrange,
        foregroundColor: Colors.white,
        title: Text("FrmMasterVendor"),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(12),
        child: Container(
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(color: shadowColor, blurRadius: 8, offset: Offset(0, 4))
            ],
          ),
          padding: EdgeInsets.all(12),
          child: Column(
            children: [
              _buildRowField(
                  "ID Vendor", _buildReadonly(txtVendorId, "* Auto Generate")),
              SizedBox(height: 10),
              _buildRowField("Nama Vendor", _buildSingleLine(txtNamaVendor)),
              SizedBox(height: 10),
              _buildRowField(
                  "Address Vendor", _buildSingleLine(txtAlamatVendor)),
              SizedBox(height: 10),
              _buildRowField(
                  "Contact Person", _buildSingleLine(txtContactPerson)),
              SizedBox(height: 10),
              _buildRowField("Tlp", _buildSingleLine(txtTelp)), //
              SizedBox(height: 10),
              _buildRowField(
                  "Status",
                  _buildDropdown(
                    value: selStatus,
                    items: ["Active", "Non Active"],
                    onChanged: (v) =>
                        setState(() => selStatus = v ?? selStatus),
                  )),
              SizedBox(height: 16),
              Row(
                children: [
                  ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accentOrange,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding:
                          EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6)),
                    ),
                    child: Text("View Report"),
                  ),
                  Spacer(),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context, txtVendorId.text);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: darkOrange,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding:
                          EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6)),
                    ),
                    child: Text("Select"),
                  ),
                  SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryOrange,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding:
                          EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6)),
                    ),
                    child: Text("Add"),
                  ),
                  SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryOrange,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding:
                          EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6)),
                    ),
                    child: Text("Edit"),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRowField(String label, Widget field) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: 170,
          child: Text(label,
              style: TextStyle(fontSize: 13, color: Colors.black87)),
        ),
        Expanded(child: field),
      ],
    );
  }

  Widget _buildReadonly(TextEditingController c, String helper) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: c,
            readOnly: true,
            decoration: InputDecoration(
              filled: true,
              fillColor: lightOrange,
              isDense: true,
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none),
            ),
          ),
        ),
        SizedBox(width: 8),
        Text(helper, style: TextStyle(fontSize: 12, color: Colors.black54)),
      ],
    );
  }

  Widget _buildSingleLine(TextEditingController c) {
    return TextField(
      controller: c,
      decoration: InputDecoration(
        filled: true,
        fillColor: lightOrange,
        isDense: true,
        contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide.none),
      ),
    );
  }

  Widget _buildDropdown({
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
    Widget? trailing,
  }) {
    return Row(
      children: [
        Expanded(
          child: DropdownButtonFormField<String>(
            initialValue: items.contains(value) ? value : null,
            items: items
                .map((e) => DropdownMenuItem<String>(
                      value: e,
                      child: Text(e.isEmpty ? "" : e),
                    ))
                .toList(),
            onChanged: onChanged,
            isDense: true,
            decoration: InputDecoration(
              filled: true,
              fillColor: lightOrange,
              isDense: true,
              contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none),
            ),
          ),
        ),
        if (trailing != null) ...[
          SizedBox(width: 8),
          ConstrainedBox(
            constraints: BoxConstraints.tightFor(width: 110, height: 36),
            child: trailing,
          ),
        ]
      ],
    );
  }
}
