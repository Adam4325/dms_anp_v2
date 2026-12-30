import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:dms_anp/src/Helper/Provider.dart';
import 'package:dms_anp/src/Helper/scanner_helper.dart';
import 'package:dms_anp/src/flusbar.dart';
import 'package:dms_anp/src/pages/sub_menu_inventory.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MasterInventory extends StatefulWidget {
  @override
  MasterInventoryState createState() => MasterInventoryState();
}

class MasterInventoryState extends State<MasterInventory> {
  GlobalKey globalScaffoldKey = GlobalKey<ScaffoldState>();
  TextEditingController txtSearch = new TextEditingController();
  final picker = ImagePicker();
  String filePathImage = "";
  File? _image;
  List listMasterInv = [];
  bool _searching = false;
  int _searchRequest = 0;
  final String BASE_URL = GlobalData.baseUrl;
  _goBack(BuildContext context) async {
    Navigator.pushReplacement(
        context, MaterialPageRoute(builder: (context) => SubMenuInventory()));
  }

  void resetTeks() {
    setState(() {
      _image = null;
      filePathImage = "";
      cacheItemID = "";
    });
  }

  Future getImageFromCamera(BuildContext contexs, String namaPhoto) async {
    showDialog(
      context: contexs,
      builder: (contexs) => new AlertDialog(
        title: new Text('Information'),
        content: new Text("Get Picture"),
        actions: <Widget>[
          new ElevatedButton.icon(
            icon: Icon(
              Icons.close,
              color: Colors.white,
              size: 20.0,
            ),
            label: Text("No"),
            onPressed: () async {
              Navigator.of(contexs).pop(false);
              resetTeks();
            },
            style: ElevatedButton.styleFrom(
                elevation: 0.0,
                backgroundColor: const Color(0xFFFFB347),
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                textStyle:
                    TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
          ),
          new ElevatedButton.icon(
            icon: Icon(
              Icons.camera_alt_outlined,
              color: Colors.white,
              size: 20.0,
            ),
            label: Text("Camera"),
            onPressed: () async {
              Navigator.of(contexs).pop(false);
              getPicture(namaPhoto, 'CAMERA');
            },
            style: ElevatedButton.styleFrom(
                elevation: 0.0,
                backgroundColor: const Color(0xFFFF8C69),
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                textStyle:
                    TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void getPicture(String namaPhoto, opsi) async {
    print('nama photo ${namaPhoto}');
    final pickedFile =
        await picker.pickImage(source: ImageSource.camera, imageQuality: 50);
    if (pickedFile != null) {
      if (namaPhoto == "DRIVER") {
        setState(() {
          _image = File(pickedFile.path);
          List<int> imageBytes = _image!.readAsBytesSync();
          var kb = _image!.readAsBytesSync().lengthInBytes / 1024;
          var mb = kb / 1024;
          print("MB " + mb.toString());
          print("KB " + kb.toString());
          filePathImage = base64Encode(imageBytes);
        });
      }
    }
  }

  Future<void> _scanInventoryCode() async {
    FocusScope.of(context).unfocus();
    final code = (await openQrScanner(context))?.trim();
    if (!mounted || code == null || code.isEmpty) return;
    txtSearch.text = code;
    await GetListMasterInv(code, scanned: true);
  }

  Future<void> GetListMasterInv(String search, {bool scanned = false}) async {
    final request = ++_searchRequest;
    setState(() => _searching = true);
    try {
      final myUri = Uri.parse(
        '${GlobalData.baseUrl}api/inventory/list_master_inventory.jsp',
      ).replace(queryParameters: {
        'method': 'list-inventory-master-v1',
        'search': search.trim(),
        if (scanned) 'is_barcode': '1',
      });
      final response =
          await http.get(myUri, headers: {"Accept": "application/json"});
      if (!mounted || request != _searchRequest) return;
      if (response.statusCode != 200) {
        throw StateError('Inventory search returned HTTP ${response.statusCode}');
      }
      final items =
          (jsonDecode(response.body) as List).cast<Map<String, dynamic>>();
      setState(() => listMasterInv = items);
    } catch (_) {
      if (mounted && request == _searchRequest) {
        setState(() => listMasterInv = []);
        alert(context, 0, 'Gagal memuat data Master Inventory.', 'error');
      }
    } finally {
      if (mounted && request == _searchRequest) {
        setState(() => _searching = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, dynamic result) {
        if (didPop) return;
        Navigator.pushReplacement(context,
            MaterialPageRoute(builder: (context) => SubMenuInventory()));
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFFFFAF5),
        appBar: AppBar(
          backgroundColor: const Color(0xFFFF8C69),
          foregroundColor: Colors.white,
          elevation: 2,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            iconSize: 20.0,
            onPressed: () {
              _goBack(context);
            },
          ),
          title: const Text('Master Inventory', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 18)),
        ),
        key: globalScaffoldKey,
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: txtSearch,
                          cursorColor: const Color(0xFFFF8C69),
                          style: const TextStyle(fontSize: 14.0, color: Colors.black87),
                          textInputAction: TextInputAction.search,
                          onSubmitted: GetListMasterInv,
                          decoration: InputDecoration(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            hintText: 'Cari inventory...',
                            prefixIcon: const Icon(Icons.search, color: Color(0xFFFF8C69)),
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12.0),
                              borderSide: const BorderSide(color: Color(0x73FFB347)),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 8),
                      IconButton(
                        tooltip: 'Cari inventory',
                        icon: const Icon(Icons.search),
                        onPressed: () => GetListMasterInv(txtSearch.text),
                      ),
                      IconButton(
                        tooltip: 'Scan QR / barcode',
                        icon: const Icon(Icons.qr_code_scanner_rounded,
                            color: Color(0xFFFF8C69)),
                        onPressed: _scanInventoryCode,
                      ),
                    ],
                  )
                ],
              ),
              SizedBox(height: 16),
              Expanded(
                child: _searching
                    ? const Center(
                        child: CircularProgressIndicator(color: Color(0xFFFF8C69)))
                    : listMasterInv.isEmpty
                        ? const Center(child: Text('Item inventory tidak ditemukan.'))
                        : ListView.builder(
                            padding: const EdgeInsets.all(5.0),
                            itemCount: listMasterInv.length,
                            itemBuilder: (context, index) =>
                                buildListInv(context, listMasterInv[index], index),
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String cacheItemID = "";
  var status_code = 100;
  var message = "";
  void SaveOrUpdatePhotoItem() async {
    try {
      EasyLoading.show();
      SharedPreferences prefs = await SharedPreferences.getInstance();
      var userid = prefs.getString("name");
      if (cacheItemID == null || cacheItemID == "") {
        alert(globalScaffoldKey.currentContext!, 0,
            "Item ID tidak boleh kosong", "error");
      } else if (userid == null || userid == "") {
        alert(globalScaffoldKey.currentContext!, 0,
            "User ID tidak boleh kosong", "error");
      } else if (filePathImage == "" || filePathImage == null) {
        alert(globalScaffoldKey.currentContext!, 0,
            "Photo item tidak boleh kosong", "error");
      } else {
        //PHOTOPART
        //var encoded = Uri.encodeFull("${GlobalData.baseUrl}api/vehicle/update_or_view_photo_vehicle.jsp");
        var encoded = Uri.encodeFull(
            "${GlobalData.baseUrl}api/inventory/update_photo_item.jsp");
        print(encoded);
        Uri urlEncode = Uri.parse(encoded);
        var data = {
          'method': 'update-photo-item',
          'ititemid': cacheItemID,
          'userid': userid,
          'str_photo': filePathImage
        };
        print(data);
        final response = await http.post(
          urlEncode,
          body: data,
          headers: {
            "Content-Type": "application/x-www-form-urlencoded",
          },
          encoding: Encoding.getByName('utf-8'),
        );
        print(response.body);
        if (EasyLoading.isShow) {
          EasyLoading.dismiss();
        }
        setState(() {
          if (response.statusCode == 200) {
            var dataRes = json.decode(response.body);
            if (dataRes.length > 0) {
              status_code = dataRes["status_code"];
              message = dataRes["message"];
              print(response);
              if (status_code == 200) {
                alert(globalScaffoldKey.currentContext!, 1, message, "success");
                GetListMasterInv("");
              } else {
                alert(globalScaffoldKey.currentContext!, 0,
                    "Gagal update ${message}", "error");
              }
            } else {
              alert(globalScaffoldKey.currentContext!, 0,
                  "Gagal update photo item", "error");
            }
          } else {
            alert(globalScaffoldKey.currentContext!, 0,
                "Gagal update ${response.statusCode}", "error");
          }
        });
      }
    } catch (e) {
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
      alert(globalScaffoldKey.currentContext!, 0, "Failed, ${e.toString()} ",
          "error");
      print(e.toString());
    }
  }

  Widget buildListInv(BuildContext context, dynamic item, int index) {
    String partname = item["partname"].toString().length > 11
        ? item["partname"].substring(0, 10)
        : item["partname"].substring(0, item["partname"].toString().length);
    print(partname);
    // print('item["partname"].toString().length ${item["partname"].toString().length}');
    // String partname = item["partname"].substring(0, 12)+"...";
    return Container(
      margin: const EdgeInsets.only(left: 0, right: 0, top: 5, bottom: 5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10.0), // Rounded corners
        border: Border.all(
          color: Colors.grey, // Set border color
          width: 1.0, // Set border width
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(0.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding:
                  const EdgeInsets.only(bottom: 1, top: 8, right: 5, left: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ITEM ID ${item["ititemid"]}',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  SizedBox(height: 8)
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(0.0),
              margin: const EdgeInsets.all(0.0),
              decoration: BoxDecoration(
                border: Border(
                  //top: BorderSide(width: 1.0, color: Colors.black),
                  bottom: BorderSide(width: 1.0, color: Colors.grey),
                ),
              ),
              child: Divider(
                height: 0.0,
                color: Colors.transparent,
              ),
            ),
            Container(
                padding:
                    const EdgeInsets.only(bottom: 1, top: 8, right: 5, left: 8),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      flex: 2,
                      child: GestureDetector(
                        onTap: () async {
                          resetTeks();
                          cacheItemID = item["ititemid"].toString();
                          await getImageFromCamera(context, "DRIVER");
                        },
                        child: cacheItemID == item["ititemid"].toString() &&
                                _image != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.file(
                                  _image!,
                                  width: 50,
                                  height: 100.0,
                                  scale: 0.8,
                                  fit: BoxFit.cover,
                                ),
                              )
                            : Container(
                                padding: EdgeInsets.all(8.0),
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: Colors.grey,
                                    width: 2.0,
                                  ),
                                  borderRadius: BorderRadius.circular(
                                      8.0), // Optional: for rounded borders
                                ),
                                child: Image.network(
                                  "http://apps.tuluatas.com:8080/trucking/photo_items/${item["photo_item"]}",
                                  width:
                                      50.0, // Adjust the image width as needed
                                  height:
                                      100.0, // Adjust the image height as needed
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Text(
                                        'Image not found'); // Placeholder text or widget
                                  }, // Image fit
                                ),
                              ),
                      ),
                    ),
                    Expanded(
                      flex: 5,
                      child: Container(
                          padding: EdgeInsets.symmetric(horizontal: 16.0),
                          child: Row(
                            children: [
                              Icon(Icons.inventory),
                              SizedBox(width: 8),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        '\Name: ${partname} \nVH Type: ${item["vhtid"]} \nMerk: ${item["merk"]} \nSize: ${item["itemsize"]}',
                                        textAlign: TextAlign.justify,
                                      )
                                    ],
                                  )
                                ],
                              ),
                            ],
                          )),
                    ),
                  ],
                )),
            SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(0.0),
              margin: const EdgeInsets.all(0.0),
              decoration: BoxDecoration(
                border: Border(
                  //top: BorderSide(width: 1.0, color: Colors.black),
                  bottom: BorderSide(width: 1.0, color: Colors.grey),
                ),
              ),
              child: Divider(
                height: 0.0,
                color: Colors.transparent,
              ),
            ),
            Container(
              padding:
                  const EdgeInsets.only(bottom: 1, top: 8, right: 5, left: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    children: [
                      ElevatedButton(
                        onPressed: () async {
                          SaveOrUpdatePhotoItem();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Theme.of(context).primaryColor,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(
                              horizontal: 16.0, vertical: 12.0),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                        ),
                        child: Text('Update Photo Item'),
                      ),
                    ],
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  @override
  void initState() {
    if (EasyLoading.isShow) {
      EasyLoading.dismiss();
    }
    resetTeks();
    GetListMasterInv("");
    super.initState();
  }

  @override
  void dispose() {
    txtSearch.dispose();
    super.dispose();
  }
}

class TripCard extends StatelessWidget {
  final String tripStatus;
  final bool isCompleted;
  final dynamic item;
  final int index;

  TripCard(
      {required this.tripStatus,
      required this.isCompleted,
      required this.item,
      required this.index});

  @override
  Widget build(BuildContext context) {
    String partname = item["partname"].toString().length > 11
        ? item["partname"].substring(0, 10)
        : item["partname"].substring(0, item["partname"].toString().length);
    print(partname);
    // print('item["partname"].toString().length ${item["partname"].toString().length}');
    // String partname = item["partname"].substring(0, 12)+"...";
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8F0),
        borderRadius: BorderRadius.circular(14.0),
        border: Border.all(
          color: const Color(0x73FFB347),
          width: 1.0,
        ),
        boxShadow: const [BoxShadow(color: Color(0x20FF8C69), blurRadius: 8, offset: Offset(0, 3))],
      ),
      child: Padding(
        padding: const EdgeInsets.all(0.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding:
                  const EdgeInsets.only(bottom: 1, top: 8, right: 5, left: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ITEM ID ${item["ititemid"]}',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  SizedBox(height: 8)
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(0.0),
              margin: const EdgeInsets.all(0.0),
              decoration: BoxDecoration(
                border: Border(
                  //top: BorderSide(width: 1.0, color: Colors.black),
                  bottom: BorderSide(width: 1.0, color: Colors.grey),
                ),
              ),
              child: Divider(
                height: 0.0,
                color: Colors.transparent,
              ),
            ),
            Container(
                padding:
                    const EdgeInsets.only(bottom: 1, top: 8, right: 5, left: 8),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      flex: 2,
                      child: GestureDetector(
                        onTap: () async {
                          MasterInventoryState v = new MasterInventoryState();
                          await v.getImageFromCamera(context, "DRIVER");
                        },
                        child: Container(
                          padding: EdgeInsets.all(8.0),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: Colors.grey,
                              width: 2.0,
                            ),
                            borderRadius: BorderRadius.circular(
                                8.0), // Optional: for rounded borders
                          ),
                          child: Image.network(
                            "http://apps.tuluatas.com:8080/trucking/photo_items/${item["photo_item"]}",
                            width: 50.0, // Adjust the image width as needed
                            height: 100.0, // Adjust the image height as needed
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Text(
                                  'Image not found'); // Placeholder text or widget
                            }, // Image fit
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 5,
                      child: Container(
                          padding: EdgeInsets.symmetric(horizontal: 16.0),
                          child: Row(
                            children: [
                              Icon(Icons.inventory),
                              SizedBox(width: 8),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        '\Name: ${partname} \nVH Type: ${item["vhtid"]} \nMerk: ${item["merk"]} \nSize: ${item["itemsize"]}',
                                        textAlign: TextAlign.justify,
                                      )
                                    ],
                                  )
                                ],
                              ),
                            ],
                          )),
                    ),
                  ],
                )),
            SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(0.0),
              margin: const EdgeInsets.all(0.0),
              decoration: BoxDecoration(
                border: Border(
                  //top: BorderSide(width: 1.0, color: Colors.black),
                  bottom: BorderSide(width: 1.0, color: Colors.grey),
                ),
              ),
              child: Divider(
                height: 0.0,
                color: Colors.transparent,
              ),
            ),
            Container(
              padding:
                  const EdgeInsets.only(bottom: 1, top: 8, right: 5, left: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    children: [
                      ElevatedButton(
                        onPressed: () {},
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Theme.of(context).primaryColor,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(
                              horizontal: 16.0, vertical: 12.0),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                        ),
                        child: Text('Update Photo Item'),
                      ),
                    ],
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
