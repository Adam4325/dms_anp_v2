import 'dart:async';
import 'package:dms_anp/src/pages/inventory/ListInventory.dart';
import 'package:dms_anp/src/pages/inventory/ListInventoryDetail.dart';
import 'package:dms_anp/src/pages/inventory/ListInventoryTransNew.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:dms_anp/src/Helper/Provider.dart';
import 'package:dms_anp/src/Theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:dms_anp/src/Color/hex_color.dart';
import 'package:progress_dialog_null_safe/progress_dialog_null_safe.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:dms_anp/src/Helper/scanner_helper.dart';
import 'package:dms_anp/src/Helper/globals.dart' as globals;
import 'package:awesome_select/awesome_select.dart';

import '../../flusbar.dart';


class FrmInventory extends StatefulWidget {
  final String invTrxStatusBarang;
  const FrmInventory({Key? key, required this.invTrxStatusBarang})
      : super(key: key);

  @override
  _FrmInventoryState createState() => _FrmInventoryState();
}

//final globalScaffoldKey = GlobalKey<ScaffoldState>();

class _FrmInventoryState extends State<FrmInventory> {
  GlobalKey globalScaffoldKey = GlobalKey<ScaffoldState>();
  String BASE_URL =
      GlobalData.baseUrl; //"http://apps.tuluatas.com:8085/cemindo";
  FocusNode myFocusNode = FocusNode();

  /// Normalize qty: "1,2" / "1.2" -> "1.2". Returns null if invalid / <= 0.
  String? _normalizeQty(String? raw) {
    if (raw == null) return null;
    var s = raw.trim().replaceAll(' ', '').replaceAll('\u00A0', '');
    if (s.isEmpty) return null;
    // Indonesian decimal comma -> dot
    if (s.contains(',') && !s.contains('.')) {
      s = s.replaceAll(',', '.');
    } else if (s.contains(',') && s.contains('.')) {
      // e.g. 1.234,5 -> 1234.5
      s = s.replaceAll('.', '').replaceAll(',', '.');
    }
    final v = double.tryParse(s);
    if (v == null || v <= 0) return null;
    // Always send dot-decimal to API (MaxDB FLOAT)
    return v.toString();
  }

  String _bodyStr(dynamic v) {
    if (v == null) return '';
    return v.toString();
  }

  Map<String, dynamic>? _safeJsonDecode(String body) {
    try {
      final cleaned = body.trim();
      if (cleaned.isEmpty) return null;
      final decoded = json.decode(cleaned);
      if (decoded is Map<String, dynamic>) return decoded;
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
      return null;
    } catch (_) {
      return null;
    }
  }

  // Orange Soft Theme Colors (sesuai INSTRUCTIONS.md)
  final Color primaryOrange = Color(0xFFFF8C69); // Soft orange
  final Color lightOrange = Color(0xFFFFF4E6); // Very light orange
  final Color accentOrange = Color(0xFFFFB347); // Peach orange
  final Color darkOrange = Color(0xFFE07B39); // Darker orange
  final Color backgroundColor = Color(0xFFFFFAF5); // Cream white
  final Color cardColor = Color(0xFFF8F0); // Light cream
  final Color shadowColor = Color(0x20FF8C69); // Soft orange shadow

  TextEditingController txtInvNumber = new TextEditingController();
  TextEditingController txtItemID = new TextEditingController();
  TextEditingController txtPartName = new TextEditingController();
  TextEditingController txtMerk = new TextEditingController();
  TextEditingController txtType = new TextEditingController();
  TextEditingController txtGenuineNo = new TextEditingController();
  TextEditingController txtVHTID = new TextEditingController();
  TextEditingController txtTypeAccess = new TextEditingController();
  TextEditingController txtQuantity = new TextEditingController();
  TextEditingController txtSnTyre = new TextEditingController();
  TextEditingController txtUnitCost = new TextEditingController();
  TextEditingController txtExtendedCost = new TextEditingController();
  TextEditingController txtUomID = new TextEditingController();

  // 2 Field Baru yang diminta
  TextEditingController txtRealQtyBekas =
      new TextEditingController(); // Quantity Barang Bekas
  String txtKondisiBarangBekas =
      ""; // Select kondisi (''=Pilih Status, 0=Rusak, 1=Tidak Rusak)

  var type_transaction = ""; //IS-M; IR-P
  String selUomID = "";
  List<Map<String, dynamic>> lstSelUomID = [];
  GlobalKey<ScaffoldState> scafoldGlobal = new GlobalKey<ScaffoldState>();
  int status_code = 0;
  String message = "";
  int _ocrCamera = 0; // Camera back (0 = back, 1 = front)
  String _text = "TEXT";

  String userid = "";
  String scanResult = '';
  String ititemidOri = '';
  String selitdlinenbr = '';
  String selitem_size = '';
  String seltowarehouseid = '';
  String selunitpricce = '';

  bool isNumeric(String? s) {
    if (s == null || s.isEmpty) {
      return false;
    }
    try {
      double.parse(s);
      return true;
    } catch (e) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
        canPop: false,
        onPopInvokedWithResult: (bool didPop, dynamic result) {//
          if (didPop) return;
          Navigator.pushReplacement(
              context, MaterialPageRoute(builder: (context) =>ListInventoryDetail(tabName: '', invTrxStatusBarang: '',)));
        },
        child: Scaffold(
      key: globalScaffoldKey,
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: primaryOrange,
        elevation: 3.0,
        shadowColor: shadowColor,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            _goBack(context);
          },
        ),
        centerTitle: true,
        title: Text(
          'Form Input Inventory',
          style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600),
        ),
      ),
      body: Container(
        constraints: BoxConstraints.expand(),
        color: const Color(0xFFFFFAF5),
        child: Stack(
          children: <Widget>[
            ImgHeader1(context),
            ImgHeader2(context),
            BuildHeader(context),
            _getContent(context),
          ],
        ),
      ),
    ));
  }

  void reseTeks() {
    setState(() {
      txtItemID.text = "";
      ititemidOri = "";
      txtQuantity.text = "1";
      txtUomID.text = "";
      selUomID = "";
      txtType.text = "";
      txtTypeAccess.text = "";
      txtPartName.text = "";
      txtMerk.text = "";
      txtSnTyre.text = "";
      txtGenuineNo.text = "";
      txtVHTID.text = "";
      selitdlinenbr = '';
      selitem_size = '';
      seltowarehouseid = '';
      txtRealQtyBekas.text = ''; // Reset field baru
      txtKondisiBarangBekas = ''; // Reset field baru ke "Pilih Status"
      // if(globals.inv_back_page!="form"){
      //   globals.inv_itdlinenbr = "";
      //   globals.inv_method = "";
      //   globals.inv_vendorid = "";
      //   globals.inv_towarehouse = "";
      //   globals.inv_back_page_detail = "";
      //   globals.inv_back_page = "";
      // }
    });
  }

  Future<String> getListUomId() async {
    String status = "";
    var urlData =
        "${BASE_URL}api/inventory/list_uom.jsp?method=list-items-uom-v1";

    var encoded = Uri.encodeFull(urlData);
    Uri myUri = Uri.parse(encoded);
    print(encoded);
    var response =
        await http.get(myUri, headers: {"Accept": "application/json"});

    setState(() {
      var data = json.decode(response.body);
      if (data != null && data.length > 0) {
        lstSelUomID = (jsonDecode(response.body) as List)
            .map((dynamic e) => e as Map<String, dynamic>)
            .toList();
        //print("lstVheicleType");
        //print(lstVheicleType);
      }
    });
    return status;
  }

  void CreateInventory(String usr) async {
    try {
      var itdinvtrannbr = txtInvNumber.text;
      var ititemid = txtItemID.text;
      var idqty = txtQuantity.text;
      var uomid = txtUomID.text.trim().isNotEmpty
          ? txtUomID.text.trim()
          : selUomID;
      var username = usr;
      var idtype = txtType.text;
      print(type_transaction);
      var idaccess = txtTypeAccess.text;
      var part_name = txtPartName.text;
      var locid = globals.inv_locid == 'null' ||
              globals.inv_locid == '' ||
              globals.inv_locid == null
          ? ''
          : globals.inv_locid;
      var merk = txtMerk.text;
      var sntyre = txtSnTyre.text;
      var genuine_no = globals.inv_genuine_no == 'null' ||
              globals.inv_genuine_no == '' ||
              globals.inv_genuine_no == null
          ? txtGenuineNo.text
          : globals.inv_genuine_no; //txtGenuineNo.text;
      var vhtid = globals.inv_vhtid == 'null' ||
              globals.inv_vhtid == null ||
              globals.inv_vhtid == null
          ? txtVHTID.text
          : globals.inv_vhtid;

      if (itdinvtrannbr == null || itdinvtrannbr == "") {
        final ctx = globalScaffoldKey.currentContext;
        if (ctx != null) {
          alert(ctx, 0, "Number tidak boleh kosong", "error");
        }
      } else if (ititemid == null || ititemid == "") {
        final ctx = globalScaffoldKey.currentContext;
        if (ctx != null) {
          alert(ctx, 0, "ItemID tidak boleh kosong", "error");
        }
      } else if (uomid == null || uomid == "") {
        final ctx = globalScaffoldKey.currentContext;
        if (ctx != null) {
          alert(ctx, 0, "UOMID tidak boleh kosong", "error");
        }
      } else if (idtype == null || idtype == "") {
        final ctx = globalScaffoldKey.currentContext;
        if (ctx != null) {
          alert(ctx, 0, "Type tidak boleh kosong", "error");
        }
      }
      // else if (vhtid == null || vhtid == "") {
      //   alert(scafoldGlobal.currentContext, 0, "INVENTORY SEARCHVHTID tidak boleh kosong",
      //       "error");
      // }
      else if (idaccess == null || idaccess == "") {
        final ctx = globalScaffoldKey.currentContext;
        if (ctx != null) {
          alert(ctx, 0, "Accessories tidak boleh kosong", "error");
        }
      } else if (part_name == null || part_name == "") {
        final ctx = globalScaffoldKey.currentContext;
        if (ctx != null) {
          alert(ctx, 0, "Part name tidak boleh kosong", "error");
        }
      } else if (idqty == null || idqty == "") {
        final ctx = globalScaffoldKey.currentContext;
        if (ctx != null) {
          alert(ctx, 0, "Quantity (QTY) tidak boleh kosong", "error");
        }
      } else if (_normalizeQty(idqty) == null) {
        final ctx = globalScaffoldKey.currentContext;
        if (ctx != null) {
          alert(ctx, 0, "Quantity (QTY) harus angka > 0 (contoh: 1.2 atau 1,2)", "error");
        }
      } else if (_validateSnTyreIfBanLuar() != null) {
        final ctx = globalScaffoldKey.currentContext;
        if (ctx != null) {
          alert(ctx, 0, _validateSnTyreIfBanLuar()!, "error");
        }
      } else {
        idqty = _normalizeQty(idqty)!;
        if (globals.inv_trx_type == 'IS-M') {
          final isAllowed = await _isItemAllowedForIsm(ititemid);
          if (!isAllowed) {
            final ctx = globalScaffoldKey.currentContext ?? context;
            alert(ctx, 2, "itemID tidak ditemukan", "warning");
            return;
          }
        }

        EasyLoading.show();
        final urlEncode =
            Uri.parse("${BASE_URL}api/inventory/create_inv_detail.jsp");
        print(urlEncode);
        final data = <String, String>{
          'method': 'create-inv-detail-v1',
          'itdinvtrannbr': _bodyStr(itdinvtrannbr),
          'inv_vendorid': _bodyStr(globals.inv_vendorid),
          'type_transaction': _bodyStr(type_transaction),
          'ititemid': _bodyStr(ititemid),
          'idqty': _bodyStr(idqty),
          'unitprice': _bodyStr(selunitpricce),
          'uomid': _bodyStr(uomid),
          'username': _bodyStr(username),
          'idtype': _bodyStr(idtype),
          'idaccess': _bodyStr(idaccess),
          'part_name': _bodyStr(part_name),
          'locid': _bodyStr(locid),
          'merk': _bodyStr(merk),
          'sntyre': _bodyStr(sntyre),
          'genuine_no': _bodyStr(genuine_no),
          'vhtid': _bodyStr(vhtid),
          'towarehouseid': _bodyStr(seltowarehouseid),
          'item_size': _bodyStr(selitem_size),
          'itdlinenbr': _bodyStr(selitdlinenbr),
          'vendorid': _bodyStr(globals.inv_vendorid),
          'real_qty_bekas': _bodyStr(txtRealQtyBekas.text),
          'kondisi_barang_bekas': _bodyStr(txtKondisiBarangBekas),
          'userid': _bodyStr(username),
        };
        print(data);
        final response = await http.post(
          urlEncode,
          body: data,
          headers: {
            "Content-Type": "application/x-www-form-urlencoded",
          },
          encoding: utf8,
        );
        print(response.body);
        if (EasyLoading.isShow) {
          EasyLoading.dismiss();
        }
        if (response.statusCode == 200) {
          final parsed = _safeJsonDecode(response.body);
          if (parsed == null) {
            final ctx = globalScaffoldKey.currentContext;
            if (ctx != null) {
              alert(ctx, 0,
                  "Respon server tidak valid: ${response.body.length > 120 ? response.body.substring(0, 120) : response.body}",
                  "error");
            }
            return;
          }
          final codeRaw = parsed["status_code"];
          status_code = codeRaw is int
              ? codeRaw
              : int.tryParse(codeRaw?.toString() ?? '') ?? 0;
          message = parsed["message"]?.toString() ?? '';
          if (status_code == 200) {
            if (!mounted) return;
            showDialog(
              context: globalScaffoldKey.currentContext!,
              builder: (context) => new AlertDialog(
                title: new Text('Information'),
                content: new Text("$message"),
                actions: <Widget>[
                  new ElevatedButton.icon(
                    icon: Icon(
                      Icons.info,
                      color: Colors.white,
                      size: 18.0,
                    ),
                    label: Text("Ok"),
                    onPressed: () {
                      Navigator.of(context, rootNavigator: true).pop();
                      reseTeks();
                    },
                    style: ElevatedButton.styleFrom(
                        elevation: 2.0,
                        backgroundColor: primaryOrange,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding:
                            EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        textStyle: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            );
          } else {
            final ctx = globalScaffoldKey.currentContext;
            if (ctx != null) {
              alert(ctx, 0, "Gagal menyimpan ${message}", "error");
            }
          }
        } else {
          final ctx = globalScaffoldKey.currentContext;
          if (ctx != null) {
            alert(ctx, 0, "Gagal menyimpan HTTP ${response.statusCode}", "error");
          }
        }
      }
    } catch (e, st) {
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
      print(e.toString());
      print(st.toString());
      final ctx = globalScaffoldKey.currentContext;
      if (ctx != null) {
        alert(ctx, 0, "Client, Gagal Menyimpan Data: $e", "error");
      }
    }
  }

  void UpdateInventory(String usr) async {
    try {
      var itdinvtrannbr = txtInvNumber.text;
      var ititemid = txtItemID.text;
      var idqty = txtQuantity.text;
      var uomid = txtUomID.text.trim().isNotEmpty
          ? txtUomID.text.trim()
          : selUomID;
      var username = usr;
      var idtype = txtType.text;
      var idaccess = txtTypeAccess.text;
      var part_name = txtPartName.text;
      var locid = globals.inv_locid;
      var merk = txtMerk.text;
      var sntyre = txtSnTyre.text;
      var genuine_no = txtGenuineNo.text;
      var vhtid = txtVHTID.text;
      var itdlinenbr = globals.inv_itdlinenbr;

      if (itdinvtrannbr == null || itdinvtrannbr == "") {
        final ctx = globalScaffoldKey.currentContext;
        if (ctx != null) {
          alert(ctx, 0, "Number tidak boleh kosong", "error");
        }
      } else if (itdlinenbr == null || itdlinenbr == "") {
        final ctx = globalScaffoldKey.currentContext;
        if (ctx != null) {
          alert(ctx, 0, "Line Number tidak boleh kosong", "error");
        }
      } else if (ititemid == null || ititemid == "") {
        final ctx = globalScaffoldKey.currentContext;
        if (ctx != null) {
          alert(ctx, 0, "ItemID tidak boleh kosong", "error");
        }
      } else if (uomid == null || uomid == "") {
        final ctx = globalScaffoldKey.currentContext;
        if (ctx != null) {
          alert(ctx, 0, "UOMID tidak boleh kosong", "error");
        }
      } else if (idtype == null || idtype == "") {
        final ctx = globalScaffoldKey.currentContext;
        if (ctx != null) {
          alert(ctx, 0, "Type tidak boleh kosong", "error");
        }
      }
      // else if (genuine_no == null || genuine_no == "") {
      //   alert(scafoldGlobal.currentContext, 0, "Genuineno tidak boleh kosong",
      //       "error");
      // }else if (vhtid == null || vhtid == "") {
      //   alert(scafoldGlobal.currentContext, 0, "VHTID tidak boleh kosong",
      //       "error");
      // }
      else if (idaccess == null || idaccess == "") {
        final ctx = globalScaffoldKey.currentContext;
        if (ctx != null) {
          alert(ctx, 0, "Accessories tidak boleh kosong", "error");
        }
      } else if (part_name == null || part_name == "") {
        final ctx = globalScaffoldKey.currentContext;
        if (ctx != null) {
          alert(ctx, 0, "Part name tidak boleh kosong", "error");
        }
      } else if (idqty == null || idqty == "") {
        final ctx = globalScaffoldKey.currentContext;
        if (ctx != null) {
          alert(ctx, 0, "Quantity (QTY) tidak boleh kosong", "error");
        }
      } else if (_normalizeQty(idqty) == null) {
        final ctx = globalScaffoldKey.currentContext;
        if (ctx != null) {
          alert(ctx, 0, "Quantity (QTY) harus angka > 0 (contoh: 1.2 atau 1,2)", "error");
        }
      } else if (_validateSnTyreIfBanLuar() != null) {
        final ctx = globalScaffoldKey.currentContext;
        if (ctx != null) {
          alert(ctx, 0, _validateSnTyreIfBanLuar()!, "error");
        }
      } else {
        idqty = _normalizeQty(idqty)!;
        EasyLoading.show();
        final urlEncode =
            Uri.parse("${BASE_URL}api/inventory/create_inv_detail.jsp");
        print(urlEncode);
        final data = <String, String>{
          'method': 'update-inv-detail-v1',
          'itdinvtrannbr': _bodyStr(itdinvtrannbr),
          'ititemid': _bodyStr(ititemid),
          'ititemidori': _bodyStr(ititemidOri),
          'idqty': _bodyStr(idqty),
          'uomid': _bodyStr(uomid),
          'itdlinenbr': _bodyStr(itdlinenbr),
          'username': _bodyStr(username),
          'idtype': _bodyStr(idtype),
          'idaccess': _bodyStr(idaccess),
          'part_name': _bodyStr(part_name),
          'locid': _bodyStr(locid),
          'merk': _bodyStr(merk),
          'sntyre': _bodyStr(sntyre),
          'genuine_no': _bodyStr(genuine_no),
          'vhtid': _bodyStr(vhtid),
          'itdunitcost': _bodyStr(txtUnitCost.text),
          'real_qty_bekas': _bodyStr(txtRealQtyBekas.text),
          'kondisi_barang_bekas': _bodyStr(txtKondisiBarangBekas),
        };
        print("UPDATE DATA");
        print(data);
        final response = await http.post(
          urlEncode,
          body: data,
          headers: {
            "Content-Type": "application/x-www-form-urlencoded",
          },
          encoding: utf8,
        );
        print(response.body);
        if (EasyLoading.isShow) {
          EasyLoading.dismiss();
        }
        if (response.statusCode == 200) {
          final parsed = _safeJsonDecode(response.body);
          if (parsed == null) {
            final ctx = globalScaffoldKey.currentContext;
            if (ctx != null) {
              alert(ctx, 0,
                  "Respon server tidak valid: ${response.body.length > 120 ? response.body.substring(0, 120) : response.body}",
                  "error");
            }
            return;
          }
          final codeRaw = parsed["status_code"];
          status_code = codeRaw is int
              ? codeRaw
              : int.tryParse(codeRaw?.toString() ?? '') ?? 0;
          message = parsed["message"]?.toString() ?? '';
          if (status_code == 200) {
            if (!mounted) return;
            showDialog(
              context: globalScaffoldKey.currentContext!,
              builder: (context) => new AlertDialog(
                title: new Text('Information'),
                content: new Text("$message"),
                actions: <Widget>[
                  new ElevatedButton.icon(
                    icon: Icon(
                      Icons.info,
                      color: Colors.white,
                      size: 24.0,
                    ),
                    label: Text("Ok"),
                    onPressed: () {
                      Navigator.of(context).pop(false);
                    },
                    style: ElevatedButton.styleFrom(
                        elevation: 0.0,
                        backgroundColor: const Color(0xFFFF8C69),
                        padding:
                            EdgeInsets.symmetric(horizontal: 5, vertical: 0),
                        textStyle: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            );
          } else {
            final ctx = globalScaffoldKey.currentContext;
            if (ctx != null) {
              alert(ctx, 0, "Gagal update inventory ${message}", "error");
            }
          }
        } else {
          final ctx = globalScaffoldKey.currentContext;
          if (ctx != null) {
            alert(ctx, 0, "Gagal update HTTP ${response.statusCode}", "error");
          }
          print("Gagal menyimpan ${response.statusCode}");
        }
      }
    } catch (e, st) {
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
      print(e.toString());
      print(st.toString());
      final ctx = globalScaffoldKey.currentContext;
      if (ctx != null) {
        alert(ctx, 0, "Client, Gagal Update Inventory Data: $e", "error");
      }
    }
  }

  Future scanQRCode() async {
    if (!mounted) return;

    final String? scanResult = await openQrScanner(context);

    if (scanResult == null || scanResult.isEmpty) {
      if (mounted) {
        final ctx = globalScaffoldKey.currentContext ?? context;
        alert(ctx, 0, "Scan Item ID gagal!", "error");
      }
      return;
    }

    if (globals.inv_trx_type == 'IS-M') {
      print("globals.inv_trx_type");
      print(globals.inv_trx_type);
      final isAllowed = await _isItemAllowedForIsm(scanResult);
      if (!isAllowed) {
        if (mounted) {
          final ctx = globalScaffoldKey.currentContext ?? context;
          alert(ctx, 2, "itemID tidak ditemukan", "warning");
        }
        return;
      }
    }

    setState(() {
      this.scanResult = scanResult;
      txtItemID.text = scanResult;
    });

    // Jika scan berhasil, ambil data item
    if (scanResult.isNotEmpty) {
      var itemID = scanResult;
      if (itemID != null && itemID != '') {
        var url =
            "${BASE_URL}api/inventory/list_item_barcode_mobile.jsp?method=list-items-v1&trx_type=${type_transaction}&warehouseid=${globals.from_ware_house}&towarehouseid=${globals.inv_towarehouse}&vendor=${globals.inv_vendorid}&search=$itemID&is_barcode=1";
        print("SCAN BARCODE");
        print(url);
        getItemBarcode(url, itemID);
      } else {
        final ctx = globalScaffoldKey.currentContext ?? context;
        alert(ctx, 0, "Item ID kosong", "error");
      }
    }
  }

  Future<bool> _isItemAllowedForIsm(String itemId) async {
    try {
      // globals.inv_trx_type!,
      // globals.inv_wonumber!,
      // globals.inv_trx_number!,
      // globals.from_ware_house!
      //print(globals.inv_wonumber);
      print(globals.inv_trx_number);
      print(globals.from_ware_house);
      var _inv_wonumber = globals.inv_wonumber ?? '';
      final _inv_trx_number = globals.inv_trx_number ?? '';
      final _from_ware_house = globals.from_ware_house ?? '';
      if (_inv_trx_number.isEmpty || _from_ware_house.isEmpty) {

        print("SCAN BARCODE wonumber.isEmpty");
        return false;
      }

      final url =
          "${BASE_URL}api/inventory/list_item_sr_katalog_ism_isw.jsp?method=list-items-v1&type=IS-M&wonumber=${Uri.encodeComponent(_inv_wonumber)}&invnumber=${Uri.encodeComponent(_inv_trx_number)}&warehouseid=${Uri.encodeComponent(_from_ware_house)}";
     print("SCAN BARCODE");
     print(url);
      final myUri = Uri.parse(url);
      final response =
          await http.get(myUri, headers: {"Accept": "application/json"});
      if (response.statusCode != 200) {
        return false;
      }

      final body = jsonDecode(response.body);
      if (body is! List) {
        return false;
      }

      final target = itemId.trim().toUpperCase();
      for (final row in body) {
        if (row is Map) {
          final map = row as Map;
          final itemIdVal = (map['item_id'] ?? '').toString().trim().toUpperCase();
          final itemId2Val = (map['item_id2'] ?? '').toString().trim().toUpperCase();
          if (itemIdVal == target || itemId2Val == target) {
            return true;
          }
        }
      }
      return false;
    } catch (e) {
      print("isItemAllowedForIsm error: $e");
      return false;
    }
  }


  Future scanQRCodeDev() async {
    //TEST
    setState(() {
      var itemID = "10-10-68-50"; //scanResult;
      var url =
          "${BASE_URL}api/inventory/list_item_barcode_mobile.jsp?method=list-items-v1&trx_type=${type_transaction}&warehouseid=${globals.from_ware_house}&towarehouseid=${globals.inv_towarehouse}&vendor=${globals.inv_vendorid}&search=${itemID}&is_barcode=1";
      print(url);
      getItemBarcode(url, "10-10-68-50");
    });
  }

  var selvendorid = '';
  // selitem_size = '';
  // seltowarehouseid = '';
  // selunitpricce = '0';
  // selitdlinenbr = '';
  void getItemBarcode(String url, String itemid) async {
    //print("getItemBarcode ${getItemBarcode}");
    var urlData = url;
    var encoded = Uri.encodeFull(urlData);
    Uri myUri = Uri.parse(encoded);
    print('getItemBarcode ${encoded}');
    http.Response response = await http.get(myUri);
    print(response.body.toString());
    setState(() {
      if (response.statusCode == 200) {
        List result = json.decode(response.body);
        print(result.length);
        if (result != null && result.length > 0) {
          txtItemID.text = itemid;
          txtPartName.text = result[0]['part_name'];
          txtQuantity.text = "1"; //result[0]['quantity'];
          selUomID = result[0]['uom_id'];
          txtUnitCost.text = '0';
          txtUnitCost.text = result[0]['cost'];
          txtType.text = result[0]['type'];
          txtTypeAccess.text = result[0]['accessories'];
          txtMerk.text = result[0]['merk'];
          txtUomID.text = result[0]['uom_id'];

          ///txtUomID.text = result[0]['genuien'];
          txtGenuineNo.text = result[0]['genuine_no'];
          txtVHTID.text = result[0]['vhtid'];
          selitem_size = result[0]['item_size'];
          selitdlinenbr = result[0]['itdlinenbr'];
          seltowarehouseid = result[0]['towarehouse'];
          selvendorid = result[0]['vendorid'];
          selunitpricce = '0';
          selunitpricce = result[0]['cost'];
          print(globals.inv_locid);
          myFocusNode.requestFocus();
        } else {
          final ctx = globalScaffoldKey.currentContext;
          if (ctx != null) {
            alert(ctx, 2, "Data inventory tidak ditemukan", "warning");
          }
        }
      } else {
        final ctx = globalScaffoldKey.currentContext;
        if (ctx != null) {
          alert(
              ctx, 0, "Error,Response server ${response.statusCode}", "error");
        }
      }
    });
  }

  @override
  void initState() {
    print('inv_back_page; ${globals.inv_back_page}');
    print('print(globals.inv_locid); ${globals.inv_locid}');
    print('FORM INVENTORY');
    print('inv_trx_type ${globals.inv_trx_type}');
    if (globals.inv_trx_type != null && globals.inv_trx_type != '') {
      type_transaction = globals.inv_trx_type!;
    }
    print('globals.inv_trx_number ${globals.inv_trx_number}');
    // if(globals.inv_back_page=="form"){
    //   reseTeks();
    // }else{
    //
    // }
    txtInvNumber.text = globals.inv_trx_number ?? '';
    txtItemID.text = globals.inv_ititemid ?? '';
    ititemidOri = globals.inv_ititemid ?? '';
    txtPartName.text = globals.inv_partname ?? '';
    if (globals.inv_method == "edit") {
      txtQuantity.text = globals.inv_idqty ?? '0';
    } else {
      txtQuantity.text = "0";
    }

    selUomID = globals.inv_uomid ?? '';
    txtUomID.text = globals.inv_uomid ?? '';
    txtUnitCost.text = globals.inv_itdunitcost ?? '0';
    txtExtendedCost.text = globals.inv_idtextcost ?? '0';
    //globals.inv_itdinvtrannbr;
    txtType.text = globals.inv_idtype ?? '';
    txtTypeAccess.text = globals.inv_idaccess ?? '';
    txtMerk.text = globals.inv_merk ?? '';
    txtSnTyre.text = globals.inv_sntyre ?? '';
    txtGenuineNo.text = globals.inv_genuine_no ?? '';
    txtVHTID.text = globals.inv_vhtid ?? '';
    getListUomId();
    print('widget.invTrxStatusBarang');
    print(widget.invTrxStatusBarang);//
    print('widget');
    if (EasyLoading.isShow) {
      EasyLoading.dismiss();
    }
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  _goBack(BuildContext context) {
    reseTeks();
    globals.inv_itdlinenbr = "";
    globals.inv_method = "";
    globals.inv_vendorid = "";
    globals.inv_towarehouse = "";
    globals.inv_back_page_detail = "";
    globals.inv_back_page = "";
    if (globals.inv_back_page == "detail") {
      // Navigator.pushReplacement(context,
      //     MaterialPageRoute(builder: (context) => ListInventoryDetail({tabName:"wid_list_inventory"})));
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const ListInventoryDetail(
            tabName: "wid_list_inventory",
            invTrxStatusBarang: '',
          ),
        ),
      );
    } else {
      Navigator.pushReplacement(
          context,
          MaterialPageRoute(
              builder: (context) =>
                  ListInventoryTransNew(tabName: "wid_list_inventory")));
    }
    globals.inv_back_page = "";
  }

  /// SN Tyre editable hanya jika part name / type mengandung ban luar.
  bool _isBanLuarItem() {
    final text =
        '${txtPartName.text} ${txtType.text} ${txtItemID.text}'.toLowerCase();
    return text.contains('ban luar') ||
        text.contains('ban-luar') ||
        text.contains('banluar');
  }

  /// Return pesan error jika ban luar & SN Tyre invalid; null jika OK.
  String? _validateSnTyreIfBanLuar() {
    if (!_isBanLuarItem()) return null;
    final sn = txtSnTyre.text.trim();
    if (sn.isEmpty) {
      return "SN Tyre (No Stample Ban) tidak boleh kosong untuk Ban Luar";
    }
    if (sn.length < 5) {
      return "SN Tyre (No Stample Ban) minimal 5 karakter";
    }
    return null;
  }

  // Custom TextField with orange theme (sesuai INSTRUCTIONS.md)
  Widget buildTextField({
    String labelText = '',
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    bool readOnly = false,
    Widget? suffixIcon,
    required Function(String) onTap,
    required Function(String) onChanged,
    FocusNode? focusNode,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return Container(
      margin: EdgeInsets.only(left: 10, top: 10, right: 10, bottom: 10),
      child: TextField(
        readOnly: readOnly,
        cursorColor: primaryOrange, // ✅ Orange cursor
        style: TextStyle(color: Colors.grey.shade800),
        controller: controller,
        keyboardType: keyboardType,
        focusNode: focusNode,
        inputFormatters: inputFormatters,
        onChanged: onChanged,
        onTap: onTap != null ? () => onTap('') : null,
        decoration: InputDecoration(
          suffixIcon: suffixIcon,
          fillColor:
              readOnly ? cardColor : Colors.white, // ✅ Light cream for readonly
          filled: true,
          labelText: labelText,
          labelStyle: TextStyle(color: Colors.grey.shade600),
          isDense: true,
          contentPadding: EdgeInsets.all(12.0),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade300, width: 1),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide:
                BorderSide(color: primaryOrange, width: 2), // ✅ Orange focus
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.red.shade400, width: 1),
          ),
        ),
      ),
    );
  }

  ProgressDialog? pr;
  // @override
  // Widget build(BuildContext context) {
  //   // pr = new ProgressDialog(context,
  //   //     type: ProgressDialogType.Normal, isDismissible: true);
  //   //
  //   // pr.style(
  //   //   message: 'Wait...',
  //   //   borderRadius: 10.0,
  //   //   backgroundColor: const Color(0xFFFFFAF5),
  //   //   elevation: 10.0,
  //   //   insetAnimCurve: Curves.easeInOut,
  //   //   progress: 0.0,
  //   //   maxProgress: 100.0,
  //   //   progressTextStyle: TextStyle(
  //   //       color: Colors.black, fontSize: 13.0, fontWeight: FontWeight.w400),
  //   //   messageTextStyle: TextStyle(
  //   //       color: Colors.black, fontSize: 19.0, fontWeight: FontWeight.w600),
  //   // );
  //   return new WillPopScope(
  //     onWillPop: () {
  //       // globals.inv_itdlinenbr = "";
  //       // globals.inv_method = "";
  //       // globals.inv_vendorid = "";
  //       // globals.inv_towarehouse = "";
  //       // globals.inv_back_page_detail = "";
  //       // globals.inv_back_page = "";
  //       //
  //       // if (globals.inv_back_page == "detail") {
  //       //   globals.inv_back_page = "";
  //       //   Navigator.pushReplacement(context,
  //       //       MaterialPageRoute(builder: (context) => ListInventoryDetail()));
  //       //   return Future.value(false);
  //       // } else {
  //       //   globals.inv_back_page = "";
  //       //   Navigator.pushReplacement(context,
  //       //       MaterialPageRoute(builder: (context) => ListInventoryTransNew()));
  //       //   return Future.value(false);
  //       // }
  //       _goBack(context);
  //       return Future.value(false);
  //     },
  //     child: new Scaffold(
  //       backgroundColor: backgroundColor, // ✅ Cream background
  //       appBar: AppBar(
  //           backgroundColor: primaryOrange, // ✅ Orange AppBar
  //           elevation: 3.0,
  //           shadowColor: shadowColor, // ✅ Orange shadow
  //           leading: IconButton(
  //             icon: Icon(Icons.arrow_back, color: Colors.white),
  //             iconSize: 22.0,
  //             onPressed: () {
  //               _goBack(context);
  //             },
  //           ),
  //           centerTitle: true,
  //           title: Text('Form Input Inventory',
  //               style: TextStyle(
  //                   color: Colors.white,
  //                   fontSize: 18,
  //                   fontWeight: FontWeight.w600))),
  //       body: Container(
  //         key: globalScaffoldKey, //scafoldGlobal,
  //         constraints: BoxConstraints.expand(),
  //         color: const Color(0xFFFFFAF5),
  //         child: Stack(
  //           children: <Widget>[
  //             ImgHeader1(context),
  //             ImgHeader2(context),
  //             BuildHeader(context),
  //             _getContent(context),
  //             // _getContentNewDriver(context),
  //           ],
  //         ),
  //       ),
  //     ),
  //   );
  // }

  Widget _buildUOMID(BuildContext context) {
    // Selalu tampil sebagai teks dari detail item, tidak bisa diubah.
    return buildTextField(
      labelText: 'UOM ID',
      controller: txtUomID,
      readOnly: true,
      onTap: (String p1) {},
      onChanged: (String p1) {},
      focusNode: null,
    );
  }

  Widget _builButtonUpdate(BuildContext context) {
    if (globals.inv_method == "edit") {
      return new ElevatedButton.icon(
        icon: Icon(
          Icons.save,
          color: Colors.white,
          size: 15.0,
        ),
        label: Text("Update Inv.",style: TextStyle(color:Colors.white)),
        onPressed: () async {
          SharedPreferences prefs =
              await SharedPreferences.getInstance(); //SEMENTARA
          showDialog(
            context: context,
            builder: (context) => new AlertDialog(
              title: new Text('Information'),
              content: new Text("Update data Inventory ?"),
              actions: <Widget>[
                new ElevatedButton.icon(
                  icon: Icon(
                    Icons.close,
                    color: Colors.white,
                    size: 20.0,
                  ),
                  label: Text("No"),
                  onPressed: () {
                    Navigator.of(context).pop(false);
                  },
                  style: ElevatedButton.styleFrom(
                      elevation: 2.0,
                      backgroundColor:
                          Colors.grey.shade500, // ✅ Gray for No/Cancel
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding:
                          EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      textStyle:
                          TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                ),
                new ElevatedButton.icon(
                  icon: Icon(
                    Icons.save,
                    color: Colors.white,
                    size: 20.0,
                  ),
                  label: Text("Ok"),
                  onPressed: () async {
                    Navigator.of(context).pop(false);
                    SharedPreferences prefs =
                        await SharedPreferences.getInstance();
                    var username = prefs.getString("name") ?? "";
                    print('globals.inv_method ${globals.inv_method}');
                    if (globals.inv_method == "edit") {
                      UpdateInventory(username);
                      print('globals.inv_method 2 ${globals.inv_method}');
                    } else {
                      final ctx = globalScaffoldKey.currentContext;
                      if (ctx != null) {
                        alert(
                            ctx, 2, "Pilih Item Id yang akan dipilih", "error");
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                      elevation: 2.0,
                      backgroundColor: primaryOrange, // ✅ Orange for Ok/Confirm
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding:
                          EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      textStyle:
                          TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          );
        },
        style: ElevatedButton.styleFrom(
            elevation: 2.0,
            backgroundColor: primaryOrange, // ✅ Orange background
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            textStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
      );
    } else {
      return new Container();
    }
  }

  Widget _buildButtonCreateOrUpdate(BuildContext context) {
    if (globals.inv_method == "edit") {
      return new ElevatedButton.icon(
          icon: Icon(
            Icons.add,
            color: Colors.white,
            size: 15.0,
          ),
          label: Text("Add",style: TextStyle(color: Colors.white)),
          onPressed: () async {
            setState(() {
              globals.inv_method = "";
            });
          },
          style: ElevatedButton.styleFrom(
              elevation: 2.0,
              backgroundColor: accentOrange, // ✅ Accent orange for Add
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              textStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)));
    } else {
      return new ElevatedButton.icon(
          icon: Icon(
            Icons.save,
            color: Colors.white,
            size: 15.0,
          ),
          label: Text("Save"),
          onPressed: () async {
            SharedPreferences prefs =
                await SharedPreferences.getInstance(); //SEMENTARA
            showDialog(
              context: context,
              builder: (context) => new AlertDialog(
                title: new Text('Information'),
                content: new Text("Input Inventory?"),
                actions: <Widget>[
                  new ElevatedButton.icon(
                    icon: Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 20.0,
                    ),
                    label: Text("No"),
                    onPressed: () {
                      Navigator.of(context).pop(false);
                    },
                    style: ElevatedButton.styleFrom(
                        elevation: 2.0,
                        backgroundColor:
                            Colors.grey.shade500, // ✅ Gray for No/Cancel
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),//
                        ),
                        padding:
                            EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        textStyle: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w600)),
                  ),
                  new ElevatedButton.icon(
                    icon: Icon(
                      Icons.save,
                      color: Colors.white,
                      size: 20.0,
                    ),
                    label: Text("Ok"),
                    onPressed: () async {
                      Navigator.of(context).pop(false);
                      SharedPreferences prefs =
                          await SharedPreferences.getInstance();
                      var username = prefs.getString("name") ?? "";
                      if (globals.inv_method == "") {
                        print(globals.inv_vendorid);
                        CreateInventory(username);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                        elevation: 2.0,
                        backgroundColor:
                            primaryOrange, // ✅ Orange for Ok/Confirm
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding:
                            EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        textStyle: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            );
          },
          style: ElevatedButton.styleFrom(
              elevation: 2.0,
              backgroundColor: primaryOrange, // ✅ Orange for Save
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              textStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)));
    }
  }

  List<Map<String, dynamic>> dataListItemSearch = [];
  List<Map<String, dynamic>> dataListBarcodeSearch = [];
  TextEditingController txtSearchPartname = new TextEditingController();

  /// API baru khusus Search By Name (bukan barcode).
  /// trucking: web/mobile/api/inventory/list_item_search_mobile.jsp
  String _buildListItemSearchUrl(String search) {
    final uri = Uri.parse('${BASE_URL}api/inventory/list_item_search_mobile.jsp')
        .replace(queryParameters: {
      'method': 'search-items-by-name-v1',
      'trx_type': type_transaction,
      'warehouseid': (globals.from_ware_house ?? '').toString(),
      'towarehouseid': (globals.inv_towarehouse ?? '').toString(),
      'vendor': (globals.inv_vendorid ?? '').toString(),
      'search': search,
    });
    return uri.toString();
  }

  void _applyBarcodeItem(Map item) {
    final itemId = (item['item_id'] ?? '').toString();
    setState(() {
      txtItemID.text = itemId;
      txtPartName.text = (item['part_name'] ?? '').toString();
      txtQuantity.text = '1';
      selUomID = (item['uom_id'] ?? '').toString();
      txtUnitCost.text = (item['cost'] ?? '0').toString();
      txtType.text = (item['type'] ?? '').toString();
      txtTypeAccess.text = (item['accessories'] ?? '').toString();
      txtMerk.text = (item['merk'] ?? '').toString();
      txtUomID.text = (item['uom_id'] ?? '').toString();
      txtGenuineNo.text = (item['genuine_no'] ?? '').toString();
      txtVHTID.text = (item['vhtid'] ?? '').toString();
      selitem_size = (item['item_size'] ?? '').toString();
      selitdlinenbr = (item['itdlinenbr'] ?? '').toString();
      seltowarehouseid = (item['towarehouse'] ?? '').toString();
      selvendorid = (item['vendorid'] ?? '').toString();
      selunitpricce = (item['cost'] ?? '0').toString();
    });
    myFocusNode.requestFocus();
  }

  Future<void> getListItemBarcodeBySearch(String search) async {
    try {
      EasyLoading.show();
      setState(() {
        dataListBarcodeSearch = [];
      });
      final url = _buildListItemSearchUrl(search);
      print('search item by name: $url');
      final response =
          await http.get(Uri.parse(url), headers: {"Accept": "application/json"});
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        if (body is List && body.isNotEmpty) {
          setState(() {
            dataListBarcodeSearch = body
                .map((dynamic e) => e as Map<String, dynamic>)
                .toList();
          });
        } else {
          setState(() {
            dataListBarcodeSearch = [];
          });
          final ctx = globalScaffoldKey.currentContext;
          if (ctx != null) {
            alert(ctx, 2, "Data inventory tidak ditemukan", "warning");
          }
        }
      } else {
        final ctx = globalScaffoldKey.currentContext;
        if (ctx != null) {
          alert(ctx, 0, "Gagal load data item", "error");
        }
      }
    } catch (e) {
      final ctx = globalScaffoldKey.currentContext;
      if (ctx != null) {
        alert(ctx, 0, "Client, Load data item", "error");
      }
      print(e.toString());
    } finally {
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
    }
  }

  /// Tunggu overlay benar-benar hilang sebelum aksi berikutnya.
  Future<void> _waitDialogDisposed() async {//
    await Future<void>.delayed(const Duration(milliseconds: 50));
    await WidgetsBinding.instance.endOfFrame;
  }

  /// Tombol solid berwarna (bukan transparan / bordered). Pakai di list/dialog action.
  Widget _solidActionButton({
    required IconData icon,
    required String label,
    required Color bgColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,//
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        decoration: BoxDecoration(//
          color: bgColor,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: shadowColor,
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 16),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Confirm Scan / Search — PageRoute + GestureDetector (tanpa Material button).
  Future<void> _showItemIdChoiceDialog() async {
    if (!mounted) {
      return;
    }
    final String? choice =
        await Navigator.of(context, rootNavigator: true).push<String>(
      PageRouteBuilder<String>(
        opaque: false,
        barrierDismissible: true,
        barrierColor: Colors.black54,
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
        pageBuilder: (routeCtx, animation, secondaryAnimation) {
          return SafeArea(
            child: Center(
              child: Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 340),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: lightOrange,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(Icons.qr_code_scanner,
                                  color: darkOrange, size: 22),
                            ),
                            const SizedBox(width: 10),
                            const Expanded(
                              child: Text(
                                'Search Barcode',
                                style: TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.w700),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Scan item ID via barcode / QR, atau cari by name.',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade700,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: _solidActionButton(
                            icon: Icons.qr_code_scanner,
                            label: 'Scan By Barcode',
                            bgColor: primaryOrange,
                            onTap: () {
                              Navigator.of(routeCtx).pop('scan');
                            },
                          ),
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          child: _solidActionButton(
                            icon: Icons.search,
                            label: 'Search By Name',
                            bgColor: accentOrange,
                            onTap: () {
                              Navigator.of(routeCtx).pop('search');
                            },
                          ),
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          child: _solidActionButton(
                            icon: Icons.close,
                            label: 'Cancel',
                            bgColor: Colors.grey.shade500,
                            onTap: () {
                              Navigator.of(routeCtx).pop();
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );

    await _waitDialogDisposed();
    if (!mounted || choice == null || choice == '') {
      return;
    }

    if (choice == 'scan') {
      await scanQRCode();
      return;
    }

    if (choice == 'search') {
      txtSearchPartname.text = '';
      await Navigator.of(context, rootNavigator: true).push(
        PageRouteBuilder(
          opaque: false,
          barrierDismissible: true,
          barrierColor: Colors.black54,
          transitionDuration: Duration.zero,
          reverseTransitionDuration: Duration.zero,
          pageBuilder: (routeCtx, animation, secondaryAnimation) {
            return SafeArea(
              child: Center(
                child: Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 360),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Expanded(
                                child: Text(
                                  'Search Item',
                                  style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600),
                                ),
                              ),
                              GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () => Navigator.of(routeCtx).pop(),
                                child: const Padding(
                                  padding: EdgeInsets.all(8.0),
                                  child: Icon(Icons.close),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          setupAlertSearchItemContainer(routeCtx),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      );
    }
  }

  Future<void> searchItemByPartNameInv(BuildContext dialogContext) async {
    final searchText = txtSearchPartname.text.trim();
    if (searchText.isEmpty) {
      if (mounted) {
        alert(context, 2, "Part name / Item ID tidak boleh kosong", "error");
      }
      return;
    }
    final warehouse = (globals.from_ware_house ?? '').toString();
    if (warehouse.isEmpty && type_transaction != 'IR-P') {
      if (mounted) {
        alert(context, 2, "Warehouse tidak boleh kosong", "error");
      }
      return;
    }

    await getListItemBarcodeBySearch(searchText);
    if (!mounted) {
      return;
    }
    if (dataListBarcodeSearch.isEmpty) {
      return;
    }

    if (dialogContext.mounted) {
      Navigator.of(dialogContext).pop();
    }
    await _waitDialogDisposed();
    if (!mounted) {
      return;
    }

    final mq = MediaQueryData.fromView(
        WidgetsBinding.instance.platformDispatcher.views.first);
    await Navigator.of(context, rootNavigator: true).push(
      PageRouteBuilder(
        opaque: false,
        barrierDismissible: true,
        barrierColor: Colors.black54,
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
        pageBuilder: (routeCtx, animation, secondaryAnimation) {
          return SafeArea(
            child: Center(
              child: Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                child: SizedBox(
                  height: mq.size.height * 0.7,
                  width: mq.size.width * 0.92,
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 8, 4, 0),
                        child: Row(
                          children: [
                            const Expanded(
                              child: Text(
                                'List Item 2',
                                style: TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.w600),
                              ),
                            ),
                            GestureDetector(////
                              behavior: HitTestBehavior.opaque,
                              onTap: () => Navigator.of(routeCtx).pop(),
                              child: const Padding(
                                padding: EdgeInsets.all(8.0),
                                child: Icon(Icons.close),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Divider(height: 1),
                      Expanded(
                        child: ListView.builder(
                          padding: const EdgeInsets.all(2.0),
                          itemCount: dataListBarcodeSearch.length,
                          itemBuilder: (listCtx, int index) {
                            return _buildDListBarcodeSearchItem(
                                routeCtx, dataListBarcodeSearch[index], index);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget setupAlertSearchItemContainer(BuildContext dialogContext) {
    return Padding(
      padding: const EdgeInsets.all(2.0),
      child: TextField(
        cursorColor: Colors.black,
        style: TextStyle(color: Colors.grey.shade800),
        controller: txtSearchPartname,
        keyboardType: TextInputType.text,
        textInputAction: TextInputAction.search,
        onSubmitted: (_) => searchItemByPartNameInv(dialogContext),
        decoration: InputDecoration(
          suffixIcon: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              searchItemByPartNameInv(dialogContext);
            },
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Image.asset(
                "assets/img/search.png",
                width: 28.0,
                height: 28.0,
              ),
            ),
          ),
          fillColor: Colors.white,
          filled: true,
          labelText: 'Search',
          isDense: true,
          contentPadding: const EdgeInsets.all(8.0),
        ),
      ),
    );
  }

  Widget _buildDListBarcodeSearchItem(
      BuildContext routeCtx, dynamic item, int index) {
    return Card(
      elevation: 4.0,
      margin: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 4.0),
      child: Column(
        children: <Widget>[
          ListTile(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 10.0, vertical: 6.0),
            title: Text(
              "Item ID : ${item['item_id']}",
              style:
                  const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              "Partname : ${item['part_name']}\n"
              "Type : ${item['type']} | Merk : ${item['merk']}\n"
              "UOM: ${item['uom_id']}\n"
              "Genuino: ${item['genuine_no']}\n"
              "Size: ${item['item_size']}\n"
              "IDAccess: ${item['accessories']}",
              style: const TextStyle(color: Colors.black),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: _solidActionButton(
                    icon: Icons.edit,
                    label: 'Pilih',
                    bgColor: primaryOrange,
                    onTap: () async {
                      final selected = Map<String, dynamic>.from(item as Map);
                      if (routeCtx.mounted) {
                        Navigator.of(routeCtx).pop();
                      }
                      await _waitDialogDisposed();
                      if (!mounted) {
                        return;
                      }
                      _applyBarcodeItem(selected);
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _solidActionButton(
                    icon: Icons.close,
                    label: 'Close',
                    bgColor: Colors.grey.shade600,
                    onTap: () {
                      if (routeCtx.mounted) {
                        Navigator.of(routeCtx).pop();
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future getListDataItem(String type, String wonumber, String invnumber,
      String warehouseid) async {
    try {
      EasyLoading.show();

      var url =
          "${BASE_URL}api/inventory/list_item_sr_katalog_ism_isw.jsp?method=list-items-v1&type=${type}&wonumber=${wonumber}&invnumber=${invnumber}&warehouseid=${warehouseid}";

      var urlData = Uri.parse(url);
      //var encoded = Uri.encodeFull(urlData);
      print(urlData);
      Uri myUri = urlData;
      var response =
          await http.get(myUri, headers: {"Accept": "application/json"});
      if (response.statusCode == 200) {
        //print(jsonDecode(response.body));
        setState(() {
          dataListItemSearch = (jsonDecode(response.body) as List)
              .map((dynamic e) => e as Map<String, dynamic>)
              .toList();
        });
      } else {
        final ctx = globalScaffoldKey.currentContext;
        if (ctx != null) {
          alert(ctx, 0, "Gagal load data item", "error");
        }
      }
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
    } catch (e) {
      final ctx = globalScaffoldKey.currentContext;
      if (ctx != null) {
        alert(ctx, 0, "Client, Load data item", "error");
      }
      print(e.toString());
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
    }
  }

  bool _canShowOpnameSelectButtons(dynamic item) {
    final trx = (globals.inv_trx_type ?? '').toString().trim();
    // Selain IS-M: selalu tampilkan Pilih/Close
    if (trx != 'IS-M') return true;

    final parent = (item['parentitemid'] ?? '').toString().trim();
    // PARENTITEMID null/kosong/bukan 1: tampilkan button
    if (parent.isEmpty || parent.toLowerCase() == 'null' || parent != '1') {
      return true;
    }

    // PARENTITEMID=1: hanya boleh jika APV_USER sudah terisi
    final apv = (item['apv_user'] ?? '').toString().trim();
    return apv.isNotEmpty && apv.toLowerCase() != 'null';
  }

  String _itemField(dynamic item, String key) {
    final v = (item[key] ?? '').toString().trim();
    if (v.isEmpty || v.toLowerCase() == 'null') return '-';
    return v;
  }

  Widget _detailKv(String label, String value, {bool highlight = false}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade700,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Text(':  ', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 12,
                fontWeight: highlight ? FontWeight.w700 : FontWeight.w500,
                color: highlight ? darkOrange : Colors.grey.shade900,
              ),
            ),
          ),
        ],
      ),
    );
  }

  final FocusNode _focusNodeTxtQty = FocusNode();
  Widget _buildDListDetailItem(dynamic item, int index) {
    final showButtons = _canShowOpnameSelectButtons(item);
    final parentId = _itemField(item, 'parentitemid');
    final apv = _itemField(item, 'apv_user');
    final isParent1 = parentId == '1';
    final waitingApv = isParent1 && apv == '-';

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accentOrange.withOpacity(0.45)),
        boxShadow: [
          BoxShadow(
            color: Color(0x18FF8C69),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: EdgeInsets.fromLTRB(14, 12, 14, 8),
            decoration: BoxDecoration(
              color: lightOrange,
              borderRadius: BorderRadius.vertical(top: Radius.circular(14)),
            ),
            child: Text(
              "Item ID : ${_itemField(item, 'item_id')}",
              style: TextStyle(
                color: darkOrange,
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(14, 8, 14, 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _detailKv('PARENTITEMID', parentId, highlight: isParent1),
                _detailKv('Partname', _itemField(item, 'part_name')),
                _detailKv('Type', _itemField(item, 'type')),
                _detailKv('Merk', _itemField(item, 'merk')),
                _detailKv('ID ACCESS', _itemField(item, 'accessories')),
                _detailKv('UOM', _itemField(item, 'uom_id')),
                _detailKv('ITEM SIZE', _itemField(item, 'item_size')),
                _detailKv('VHTID', _itemField(item, 'vhtid')),
                if ((globals.inv_trx_type ?? '') == 'IS-M' && isParent1) ...[
                  SizedBox(height: 6),
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(
                      color: waitingApv
                          ? Colors.red.shade50
                          : Colors.green.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: waitingApv
                            ? Colors.red.shade200
                            : Colors.green.shade200,
                      ),
                    ),
                    child: Text(
                      waitingApv
                          ? 'Status : Menunggu Approval Opname'
                          : 'Status : Approved ($apv)',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: waitingApv
                            ? Colors.red.shade700
                            : Colors.green.shade700,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (showButtons)
            Padding(
              padding: EdgeInsets.fromLTRB(12, 2, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: Icon(Icons.check_circle_outline,
                          color: Colors.white, size: 16),
                      label: Text('Pilih',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600)),
                      onPressed: () async {
                        Navigator.of(context).pop(false);
                        final uom = item['uom_id']?.toString() ?? '';
                        setState(() {
                          txtItemID.text = item['item_id']?.toString() ?? '';
                          txtPartName.text =
                              item['part_name']?.toString() ?? '';
                          txtMerk.text = item['merk']?.toString() ?? '';
                          txtType.text = item['type']?.toString() ?? '';
                          txtGenuineNo.text =
                              item['genuine_no']?.toString() ?? '';
                          txtVHTID.text = item['vhtid']?.toString() ?? '';
                          txtTypeAccess.text =
                              item['accessories']?.toString() ?? '';
                          txtUomID.text = uom;
                          selUomID = uom;
                          txtQuantity.text =
                              item['quantity']?.toString() ?? '';
                          txtRealQtyBekas.text = '0';
                        });
                        FocusScope.of(context).requestFocus(myFocusNode);
                      },
                      style: ElevatedButton.styleFrom(
                        elevation: 0,
                        backgroundColor: primaryOrange,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: Icon(Icons.close, color: Colors.white, size: 16),
                      label: Text('Close',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600)),
                      onPressed: () {
                        Navigator.of(context).pop(false);
                      },
                      style: ElevatedButton.styleFrom(
                        elevation: 0,
                        backgroundColor: Colors.grey.shade600,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget listDataSearchItem(BuildContext context) {
    return ListView.builder(
      scrollDirection: Axis.vertical,
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 16),
      itemCount: dataListItemSearch.length,
      itemBuilder: (BuildContext context, int index) {
        return _buildDListDetailItem(dataListItemSearch[index], index);
      },
    );
  }

  Widget _getContent(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(1.0, 1.0, 1.0, 1.0),
      child: ListView(
        children: <Widget>[
          Container(
            child: Card(
              elevation: 0.0,
              shadowColor: Color(0x802196F3),
              // shape: RoundedRectangleBorder(
              //     borderRadius: BorderRadius.circular(15.0)),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: <Widget>[
                  buildTextField(
                    labelText: 'INV. Number',
                    controller: txtInvNumber,
                    readOnly: true,
                    onTap: (String p1) {},
                    onChanged: (String p1) {},
                  ),
                  buildTextField(
                    labelText: 'Item ID',
                    controller: txtItemID,
                    readOnly: true,
                    suffixIcon: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () async {
                        // Unfocus dulu agar InkWell/focus system tidak akses MediaQuery saat dispose
                        FocusManager.instance.primaryFocus?.unfocus();
                        await Future<void>.delayed(const Duration(milliseconds: 16));
                        if (!mounted) {
                          return;
                        }
                        if (globals.inv_trx_type == 'IS-M') {
                          showDialog(
                            context: context,
                            useRootNavigator: true,
                            builder: (BuildContext dialogCtx) => AlertDialog(
                              backgroundColor: const Color(0xFFFFFAF5),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              titlePadding: EdgeInsets.fromLTRB(20, 18, 12, 0),
                              contentPadding:
                                  EdgeInsets.fromLTRB(20, 12, 20, 8),
                              actionsPadding:
                                  EdgeInsets.fromLTRB(16, 0, 16, 16),
                              title: Row(
                                children: [
                                  Container(
                                    padding: EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: lightOrange,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(Icons.inventory_2_outlined,
                                        color: darkOrange, size: 22),
                                  ),
                                  SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      'Pilih Cara Input',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        color: darkOrange,
                                        fontSize: 17,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    icon: Icon(Icons.close,
                                        color: Colors.grey.shade600),
                                    onPressed: () {
                                      if (dialogCtx.mounted) {
                                        Navigator.of(dialogCtx,
                                                rootNavigator: true)
                                            .pop();
                                      }
                                    },
                                  ),
                                ],
                              ),
                              content: Text(
                                'View Opname / Item By Scan Code',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey.shade700,
                                  height: 1.35,
                                ),
                              ),
                              actions: <Widget>[
                                Column(
                                  children: [
                                    SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton.icon(
                                        icon: Icon(
                                          Icons.list_alt,
                                          color: Colors.white,
                                          size: 20,
                                        ),
                                        label: Text(
                                          'View Opname',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        onPressed: () async {
                                          final parentContext = context;
                                          print('globals.inv_wonumber');
                                          print(globals.inv_trx_type);
                                          print(globals.inv_wonumber);
                                          await getListDataItem(
                                              globals.inv_trx_type!,
                                              globals.inv_wonumber!,
                                              globals.inv_trx_number!,
                                              globals.from_ware_house!);
                                          if (!mounted) {
                                            return;
                                          }
                                          if (dataListItemSearch.isNotEmpty) {
                                            if (dialogCtx.mounted) {
                                              Navigator.of(dialogCtx,
                                                      rootNavigator: true)
                                                  .pop();
                                            }
                                            await _waitDialogDisposed();
                                            if (!mounted) {
                                              return;
                                            }
                                            showDialog(
                                              context: parentContext,
                                              useRootNavigator: true,
                                              barrierDismissible: true,
                                              builder: (BuildContext
                                                  listDialogContext) {
                                                final size = MediaQuery.sizeOf(
                                                    listDialogContext);
                                                return Dialog(
                                                  insetPadding: EdgeInsets.zero,
                                                  backgroundColor:
                                                      Color(0xFFFFFAF5),
                                                  child: SizedBox(
                                                    width: size.width,
                                                    height: size.height,
                                                    child: SafeArea(
                                                      child: Column(
                                                        children: [
                                                          Container(
                                                            width:
                                                                double.infinity,
                                                            padding:
                                                                EdgeInsets
                                                                    .fromLTRB(
                                                                        8,
                                                                        4,
                                                                        4,
                                                                        4),
                                                            color:
                                                                primaryOrange,
                                                            child: Row(
                                                              children: [
                                                                Expanded(
                                                                  child: Text(
                                                                    'List Detail Item',
                                                                    style: TextStyle(
                                                                        color: Colors
                                                                            .white,
                                                                        fontWeight:
                                                                            FontWeight.w700,
                                                                        fontSize:
                                                                            16),
                                                                  ),
                                                                ),
                                                                IconButton(
                                                                  icon: Icon(
                                                                      Icons
                                                                          .close,
                                                                      color: Colors
                                                                          .white),
                                                                  onPressed:
                                                                      () {
                                                                    Navigator.of(
                                                                            listDialogContext)
                                                                        .pop();
                                                                  },
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                          Expanded(
                                                            child:
                                                                listDataSearchItem(
                                                                    listDialogContext),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                );
                                              },
                                            );
                                          }
                                        },
                                        style: ElevatedButton.styleFrom(
                                          elevation: 0,
                                          backgroundColor: accentOrange,
                                          foregroundColor: Colors.white,
                                          padding: EdgeInsets.symmetric(
                                              vertical: 14),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                        ),
                                      ),
                                    ),
                                    SizedBox(height: 10),
                                    SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton.icon(
                                        icon: Icon(
                                          Icons.qr_code_scanner,
                                          color: Colors.white,
                                          size: 20,
                                        ),
                                        label: Text(
                                          'Scan Barcode',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        onPressed: () async {
                                          if (dialogCtx.mounted) {
                                            Navigator.of(dialogCtx,
                                                    rootNavigator: true)
                                                .pop();
                                          }
                                          await _waitDialogDisposed();
                                          if (!mounted) {
                                            return;
                                          }
                                          await scanQRCode();
                                        },
                                        style: ElevatedButton.styleFrom(
                                          elevation: 0,
                                          backgroundColor: primaryOrange,
                                          foregroundColor: Colors.white,
                                          padding: EdgeInsets.symmetric(
                                              vertical: 14),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        } else {
                          await _showItemIdChoiceDialog();
                        }

                        //scanQRCodeDev();
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Image.asset(
                          "assets/img/qrcode.png",
                          width: 32.0,
                          height: 32.0,
                        ),
                      ),
                    ),
                    onTap: (String p1) {},
                    onChanged: (String p1) {},
                  ),
                  buildTextField(
                    labelText: 'Part Name',
                    controller: txtPartName,
                    readOnly: globals.inv_method == "edit" ? false : true,
                    onTap: (String p1) {},
                    onChanged: (String p1) {},
                  ),
                  buildTextField(
                    labelText: 'Merk',
                    controller: txtMerk,
                    readOnly: globals.inv_method == "edit" ? false : true,
                    onTap: (String p1) {},
                    onChanged: (String p1) {},
                  ),
                  buildTextField(
                    labelText: 'Type',
                    controller: txtType,
                    readOnly: true,
                    onTap: (String p1) {},
                    onChanged: (String p1) {},
                  ),
                  buildTextField(
                    labelText: 'Genuine No',
                    controller: txtGenuineNo,
                    readOnly: true,
                    onTap: (String p1) {},
                    onChanged: (String p1) {},
                  ),
                  buildTextField(
                    labelText: 'VHTID',
                    controller: txtVHTID,
                    readOnly: true,
                    onTap: (String p1) {},
                    onChanged: (String p1) {},
                  ),
                  buildTextField(
                    labelText: 'Type Access',
                    controller: txtTypeAccess,
                    readOnly: globals.inv_method == "edit" ? false : true,
                    onTap: (String p1) {},
                    onChanged: (String p1) {},
                  ),
                  _buildUOMID(context),
                  buildTextField(
                    labelText: 'SN Tyre (No Stample Ban)',
                    controller: txtSnTyre,
                    // Ban luar (add/edit): editable; selain itu: readonly
                    readOnly: !_isBanLuarItem(),
                    onTap: (String p1) {},
                    onChanged: (String p1) {},
                  ),
                  buildTextField(
                    labelText: 'Quantity',
                    controller: txtQuantity,
                    keyboardType: const TextInputType.numberWithOptions(
                        decimal: true, signed: false),
                    focusNode: myFocusNode,
                    readOnly: false,
                    inputFormatters: [//
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                    ],
                    onTap: (String p1) {},
                    onChanged: (String p1) {},//
                  ),
                  // Field baru 1: Quantity Barang Bekas
                  if (widget.invTrxStatusBarang != null &&
                      widget.invTrxStatusBarang.toString() == 'IS-M') ...[
                    Container(
                      margin: EdgeInsets.all(12.0),
                      child: DropdownButtonFormField<String>(
                        value: txtKondisiBarangBekas,
                        decoration: InputDecoration(
                          fillColor: Colors.white,
                          filled: true,
                          isDense: true,
                          labelText: 'Kondisi Barang Bekas',
                          labelStyle: TextStyle(
                              color: Colors.grey.shade600, fontSize: 13),
                          contentPadding: EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                                color: Colors.grey.shade300, width: 1),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                                color: Colors.grey.shade300, width: 1),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide:
                                BorderSide(color: primaryOrange, width: 2),
                          ),
                        ),
                        dropdownColor: Colors.white,
                        icon: Icon(Icons.arrow_drop_down, color: primaryOrange),
                        items: [
                          DropdownMenuItem<String>(
                            value: '',
                            child: Text('Pilih Status',
                                style: TextStyle(
                                    color: Colors.grey.shade500,
                                    fontStyle: FontStyle.italic)),
                          ),
                          // DropdownMenuItem<String>(
                          //   value: '0',
                          //   child: Text('Rusak',
                          //       style: TextStyle(color: Colors.black87)),
                          // ),
                          // DropdownMenuItem<String>(
                          //   value: '1',
                          //   child: Text('Tidak Rusak',
                          //       style: TextStyle(color: Colors.black87)),
                          // ),
                          DropdownMenuItem<String>(
                            value: '0',
                            child: Text('Scrab (DiBuang)',
                                style: TextStyle(color: Colors.black87)),
                          ),
                          DropdownMenuItem<String>(
                            value: '1',
                            child: Text('ReBuild (Diperbaiki)',
                                style: TextStyle(color: Colors.black87)),
                          ),
                          DropdownMenuItem<String>(
                            value: '2',
                            child: Text('ReUsed (Di Gunakan Kembali)',
                                style: TextStyle(color: Colors.black87)),
                          ),
                        ],
                        onChanged: (String? newValue) {
                          setState(() {
                            txtKondisiBarangBekas = newValue!;
                          });
                        },
                      ),
                    ),
                    buildTextField(
                      labelText: 'Quantity Barang Bekas',
                      controller: txtRealQtyBekas,
                      keyboardType: TextInputType.number,
                      readOnly: false,
                      onTap: (String p1) {},
                      onChanged: (String p1) {},
                    ),
                    SizedBox(height: 50),
                  ],
                  Container(
                      margin: EdgeInsets.all(10.0),
                      child: Row(children: <Widget>[
                        if (globals.inv_method != "edit")
                          Expanded(
                            child: _buildButtonCreateOrUpdate(context),
                          ),
                        SizedBox(
                          width: globals.inv_method == "edit" ? 10 : 0,
                        ),
                        globals.inv_method == "edit"
                            ? Expanded(
                                child: _builButtonUpdate(context),
                              )
                            : Container(),
                      ]))
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget ImgHeader1(BuildContext context) {
    return Container(
      child: new Image.asset(
        "assets/img/truck_header.jpg",
        fit: BoxFit.cover,
        height: 300.0,
      ),
      constraints: new BoxConstraints.expand(height: 295.0),
    );
  }

  Widget ImgHeader2(BuildContext context) {
    return Container(
      margin: new EdgeInsets.only(top: 190.0),
      height: 110.0,
      decoration: new BoxDecoration(
        gradient: new LinearGradient(
          //colors: <Color>[new Color(0x00736AB7), new Color(0xFF736AB7)],
          colors: <Color>[new Color(0x00736AB7), const Color(0xFFFFFAF5)],
          stops: [0.0, 0.9],
          begin: const FractionalOffset(0.0, 0.0),
          end: const FractionalOffset(0.0, 1.0),
        ),
      ),
    );
  }

  Widget BuildHeader(BuildContext context) {
    return ListTile(
        contentPadding: EdgeInsets.only(left: 20, right: 20, top: 20),
        title: Text(
          'Driver Management System',
          style: TextStyle(
              color: AppTheme.nearlyWhite,
              fontWeight: FontWeight.w500,
              fontSize: 16.0),
        ),
        trailing: Icon(Icons.account_circle,
            size: 35,
            color: AppTheme
                .nearlyBlack) //CircleAvatar(backgroundColor: AppTheme.white),
        );
  }
}

class ItemInventoryModel {
  String item_id;
  String quantity;
  String cost;
  String uom_id;
  String merk;
  String type;
  String accessories;
  String part_name;
  String genuine_no;
  String ware_house;
  String itemdesc;
  String item_id2;

  ItemInventoryModel(
      {required this.item_id,
      required this.quantity,
      required this.cost,
      required this.uom_id,
      required this.merk,
      required this.type,
      required this.accessories,
      required this.part_name,
      required this.genuine_no,
      required this.ware_house,
      required this.itemdesc,
      required this.item_id2});
  factory ItemInventoryModel.fromJson(Map<dynamic, dynamic> parsedJson) {
    return ItemInventoryModel(
      item_id: parsedJson['item_id'] as String,
      quantity: parsedJson['quantity'] as String,
      cost: parsedJson['cost'] as String,
      uom_id: parsedJson['uom_id'] as String,
      merk: parsedJson['merk'] as String,
      type: parsedJson['type'] as String,
      accessories: parsedJson['accessories'] as String,
      part_name: parsedJson['part_name'] as String,
      genuine_no: parsedJson['genuine_no'] as String,
      ware_house: parsedJson['ware_house'] as String,
      itemdesc: parsedJson['itemdesc'] as String,
      item_id2: parsedJson['item_id2'] as String,
    );
  }
}
