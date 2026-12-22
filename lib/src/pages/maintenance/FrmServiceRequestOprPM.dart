import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:dms_anp/src/Color/hex_color.dart';
import 'package:dms_anp/src/Helper/Provider.dart';
import 'package:dms_anp/src/pages/ViewDashboard.dart';
import 'package:dms_anp/src/pages/ViewListMcnDetail.dart';
import 'package:dms_anp/src/pages/maintenance/FrmServiceRequestTms.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cupertino_datetime_picker/flutter_cupertino_datetime_picker.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:grouped_list/grouped_list.dart';
import 'package:iamport_webview_flutter/iamport_webview_flutter.dart';
import 'package:intl/intl.dart';
import 'package:progress_dialog_null_safe/progress_dialog_null_safe.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:awesome_select/awesome_select.dart';
import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';
import '../../Helper/scanner_helper.dart';
import '../../flusbar.dart';
// import 'package:qrscan/qrscan.dart' as scanner; // removed - migrate to mobile_scanner
import '../../../choices.dart' as choices;
import 'package:permission_handler/permission_handler.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:dms_anp/src/Helper/globals.dart' as globals;

String scanResult = '';
var is_edit_req = false;
var srnumber = "";

List<dynamic> dataCHK = [];
List listChecklistValueCHK = [];
List listVehicleIdCHK = [];
List listWONumberCHK = [];
List dummySearchListCHK = [];
List listLocidCHK = [];
List dummySearchListCabangCHK = [];
TextEditingController txtSearchVehicleCHK = new TextEditingController();
TextEditingController txtSearchWOCHK = new TextEditingController();
TextEditingController txtVehicleNameCHK = new TextEditingController();
TextEditingController txtVHCIDCHK = new TextEditingController();
TextEditingController txtVehicleIdListCHK = new TextEditingController();
TextEditingController txtSearchCabangNameCHK = new TextEditingController();
TextEditingController txtCabangNameCHK = new TextEditingController();
TextEditingController txtCabangIdCHK = new TextEditingController();
TextEditingController txtWOCHK = new TextEditingController();
TextEditingController txtJenisTypeCHK = new TextEditingController();
TextEditingController txtKMCHK = new TextEditingController();
TextEditingController txtInputCHK = new TextEditingController();

String btnSubmitText = "Save Request";
String btnSubmitTextBanLuar = "Next";
List collectionDriver = [];
List collectionVehicle = [];
List listDriverId = [];
List listBanSR = [];
List dummylistBanSR = [];
List listMechanicId = [];
List dummySearchListMcn = [];
List dummySearchList = [];
List dummySearchList2 = [];
List dummySearchListCabang2 = [];
List dummySearchListCabang = [];
List dummySearchListBengkel = [];
List listVehicleId = [];
List dataSRType = [];
List listLocid = [];
List listBengkel = [];
TextEditingController txtDriverName = new TextEditingController();
TextEditingController txtVehicleName = new TextEditingController();
TextEditingController txtDriverIdList = new TextEditingController();
TextEditingController txtVehicleIdList = new TextEditingController();
TextEditingController txtCabangName = new TextEditingController();
TextEditingController txtBengkelName = new TextEditingController();
TextEditingController txtCabangId = new TextEditingController();
TextEditingController txtBengkelId = new TextEditingController();
TextEditingController txtSrType = new TextEditingController();
TextEditingController txtSrTypeId = new TextEditingController();

TextEditingController txtSearchDriver = new TextEditingController();
TextEditingController txtSearchVehicleSr = new TextEditingController();
TextEditingController txtSearchPartname = new TextEditingController();
TextEditingController txtSearchItem = new TextEditingController();
TextEditingController txtSearchVehicle = new TextEditingController();
TextEditingController txtSearchCabangName = new TextEditingController();
TextEditingController txtSearchBengkelName = new TextEditingController();
TextEditingController txtSearchMechanic = new TextEditingController();
TextEditingController txtNotesAlert = new TextEditingController();
TextEditingController txtWorkedBy = new TextEditingController();
TextEditingController txtWorkedById = new TextEditingController();

TextEditingController txtWorkedBy2 = new TextEditingController();
TextEditingController txtWorkedById2 = new TextEditingController();

TextEditingController txtWorkedByIdStart = new TextEditingController();
TextEditingController txtWorkedByStart = new TextEditingController();

TextEditingController txtWorkedByIdStop = new TextEditingController();
TextEditingController txtWorkedByStop = new TextEditingController();

TextEditingController txtOpnameVHCID = new TextEditingController();
TextEditingController txtOpnameWONUMBER = new TextEditingController();

class Debouncer {
  final Duration delay;
  Timer? _timer;

  Debouncer({required this.delay});

  void run(VoidCallback action) {
    _timer?.cancel();
    _timer = Timer(delay, action);
  }
}

class _BottomSheetContentVehicleCHK extends StatelessWidget {
  Future getListWONumberCHK(BuildContext context, String vhcid) async {
    Uri myUri = Uri.parse(
        "${GlobalData.baseUrl}api/maintenance/sr/refferencce_mcn.jsp?method=list-wonumber-by-vhcid&vhcid=${vhcid}");
    print(myUri.toString());
    var response =
        await http.get(myUri, headers: {"Accept": "application/json"});

    if (response.statusCode == 200) {
      listWONumberCHK = json.decode(response.body);
      //print(listLocidCHK);
      if (listWONumberCHK.length == 0 && listWONumberCHK == []) {
        alert(context, 0, "Gagal Load data list wonumber", "error");
      } else {
        listWONumberCHK = (jsonDecode(response.body) as List)
            .map((dynamic e) => e as Map<String, dynamic>)
            .toList();
      }
    } else {
      alert(context, 0, "Gagal Load data Type List wonumber", "error");
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MediaQuery.of(context).size.height,
      child: Column(
        children: [
          SizedBox(
            height: 50,
            child: Center(
              child: Text(
                "List Vehicle",
                textAlign: TextAlign.center,
              ),
            ),
          ),
          const Divider(thickness: 1),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              // onChanged: (value) {
              //   //filterSearchResultsDriver(value);
              // },
              controller: txtSearchVehicleCHK,
              decoration: pmSearchDecoration(
                label: "Search",
                hint: "Search",
                prefixIcon: Icon(Icons.search, color: Color(0xFFFF8C69)),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: listVehicleIdCHK == null ? 0 : listVehicleIdCHK.length,
              itemBuilder: (context, index) {
                return GestureDetector(
                    onTap: () async {
                      Navigator.of(context).pop();
                      txtVehicleNameCHK.text =
                          listVehicleIdCHK[index]['vhcid'].toString();
                      txtVehicleIdListCHK.text =
                          listVehicleIdCHK[index]['vhcid'].toString();
                      txtVHCIDCHK.text =
                          listVehicleIdCHK[index]['vhcid'].toString();
                      if (txtVHCIDCHK.text != null && txtVHCIDCHK.text != '') {
                        var dt = listVehicleIdCHK
                            .where((o) => o['vhcid'] == txtVHCIDCHK.text);
                        var locid = '';
                        var vhttype = '';
                        if (dt != null) {
                          dt.forEach((v) {
                            locid = v['locid'];
                            vhttype = v['vhttype'];
                          });
                        }
                        txtCabangIdCHK.text = locid;
                        txtJenisTypeCHK.text = vhttype;
                        await getListWONumberCHK(context, txtVHCIDCHK.text);
                      }
                    },
                    child: Container(
                      margin: EdgeInsets.symmetric(vertical: 4),
                      child: ListTile(
                        //leading: icon,
                        title: Text("${listVehicleIdCHK[index]['vhcid']}"),
                      ),
                    ));
                // return ListTile(
                //   title: Text("Demo ${index}"),
                // );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomSheetContentWONumberCHK extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MediaQuery.of(context).size.height,
      child: Column(
        children: [
          SizedBox(
            height: 50,
            child: Center(
              child: Text(
                "List WO Number",
                textAlign: TextAlign.center,
              ),
            ),
          ),
          const Divider(thickness: 1),
          Expanded(
            child: ListView.builder(
              itemCount: listWONumberCHK == null ? 0 : listWONumberCHK.length,
              itemBuilder: (context, index) {
                return GestureDetector(
                    onTap: () async {
                      Navigator.of(context).pop();
                      txtWOCHK.text =
                          listWONumberCHK[index]['wodwonumber'].toString();
                    },
                    child: Container(
                      margin: EdgeInsets.symmetric(vertical: 4),
                      child: ListTile(
                        //leading: icon,
                        title: Text("${listWONumberCHK[index]['wodwonumber']}"),
                      ),
                    ));
                // return ListTile(
                //   title: Text("Demo ${index}"),
                // );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomSheetContentCabangCHK extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MediaQuery.of(context).size.height,
      child: Column(
        children: [
          SizedBox(
            height: 50,
            child: Center(
              child: Text(
                "List Cabang",
                textAlign: TextAlign.center,
              ),
            ),
          ),
          const Divider(thickness: 1),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              // onChanged: (value) {
              //   //filterSearchResultsDriver(value);
              // },
              controller: txtSearchCabangNameCHK,
              decoration: pmSearchDecoration(
                label: "Search",
                hint: "Search",
                prefixIcon: Icon(Icons.search, color: Color(0xFFFF8C69)),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: listLocidCHK == null ? 0 : listLocidCHK.length,
              itemBuilder: (context, index) {
                return GestureDetector(
                    onTap: () {
                      Navigator.of(context).pop();
                      txtCabangNameCHK.text =
                          listLocidCHK[index]['text'].toString();
                      txtCabangIdCHK.text =
                          listLocidCHK[index]['id'].toString();
                    },
                    child: Container(
                      margin: EdgeInsets.symmetric(vertical: 4),
                      child: ListTile(
                        //leading: icon,
                        title: Text("${listLocidCHK[index]['text']}"),
                      ),
                    ));
                // return ListTile(
                //   title: Text("Demo ${index}"),
                // );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class listBanFitTyre {
  String genuino;
  String fitpost;

  listBanFitTyre({required this.genuino, required this.fitpost});

  Map<String, dynamic> toMap() {
    return {'genuino': genuino, 'fitpost': fitpost};
  }

  listBanFitTyre.fromMap(Map<String, dynamic> tyreFitMaps)
      : genuino = tyreFitMaps["genuino"],
        fitpost = tyreFitMaps["fitpost"];
}

class _BottomSheetContentDriver extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MediaQuery.of(context).size.height,
      child: Column(
        children: [
          SizedBox(
            height: 50,
            child: Center(
              child: Text(
                "List Driver",
                textAlign: TextAlign.center,
              ),
            ),
          ),
          const Divider(thickness: 1),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              // onChanged: (value) {
              //   //filterSearchResultsDriver(value);
              // },
              controller: txtSearchDriver,
              decoration: pmSearchDecoration(
                label: "Search",
                hint: "Search",
                prefixIcon: Icon(Icons.search, color: Color(0xFFFF8C69)),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: listDriverId == null ? 0 : listDriverId.length,
              itemBuilder: (context, index) {
                return GestureDetector(
                    onTap: () {
                      Navigator.of(context).pop();
                      txtDriverName.text =
                          listDriverId[index]['title'].toString();
                      txtDriverIdList.text =
                          listDriverId[index]['value'].toString();
                    },
                    child: Container(
                      margin: EdgeInsets.symmetric(vertical: 2),
                      child: ListTile(
                        //leading: icon,
                        title: Text("${listDriverId[index]['title']}"),
                      ),
                    ));
                // return ListTile(
                //   title: Text("Demo ${index}"),
                // );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomSheetContentVehicle extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MediaQuery.of(context).size.height,
      child: Column(
        children: [
          SizedBox(
            height: 50,
            child: Center(
              child: Text(
                "List Vehicle",
                textAlign: TextAlign.center,
              ),
            ),
          ),
          const Divider(thickness: 1),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              // onChanged: (value) {
              //   var locidVEH = txtSearchVehicle.text;//
              //   if(locidVEH!=null && locidVEH!=""){
              //     var lcd = locidVEH.split("<=>");
              //     print("LOCID ${lcd[1]}");
              //   }
              // },
              controller: txtSearchVehicle,
              decoration: pmSearchDecoration(
                label: "Search",
                hint: "Search",
                prefixIcon: Icon(Icons.search, color: Color(0xFFFF8C69)),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: listVehicleId == null ? 0 : listVehicleId.length,
              itemBuilder: (context, index) {
                return GestureDetector(
                    onTap: () async {
                      Navigator.of(context).pop();
                      txtVehicleName.text =
                          listVehicleId[index]['title'].toString();
                      txtVehicleIdList.text =
                          listVehicleId[index]['value'].toString();
                      txtOpnameVHCID.text =
                          listVehicleId[index]['value'].toString();
                      var locidVEH = listVehicleId[index]['title'].toString();
                      if (locidVEH != null && locidVEH != "") {
                        print('locidVEH ${locidVEH}');
                        var splitVEH = locidVEH.split("<=>");
                        if (splitVEH != null && splitVEH.length > 0) {
                          print("splitVEH ${splitVEH}");
                          var a = splitVEH[1].toString();
                          txtCabangId.text = a.trim();
                        }
                      }
                    },
                    child: Container(
                      margin: EdgeInsets.symmetric(vertical: 4),
                      child: ListTile(
                        //leading: icon,
                        title: Text("${listVehicleId[index]['title']}"),
                      ),
                    ));
                // return ListTile(
                //   title: Text("Demo ${index}"),
                // );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomSheetContentCabang extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MediaQuery.of(context).size.height,
      child: Column(
        children: [
          SizedBox(
            height: 50,
            child: Center(
              child: Text(
                "List Cabang",
                textAlign: TextAlign.center,
              ),
            ),
          ),
          const Divider(thickness: 1),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              // onChanged: (value) {
              //   //filterSearchResultsDriver(value);
              // },
              controller: txtSearchCabangName,
              decoration: pmSearchDecoration(
                label: "Search cabang",
                hint: "Search",
                prefixIcon: Icon(Icons.search, color: Color(0xFFFF8C69)),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: listLocid == null ? 0 : listLocid.length,
              itemBuilder: (context, index) {
                return GestureDetector(
                    onTap: () {
                      Navigator.of(context).pop();
                      txtCabangName.text = listLocid[index]['text'].toString();
                      txtCabangId.text = listLocid[index]['id'].toString();
                    },
                    child: Container(
                      margin: EdgeInsets.symmetric(vertical: 4),
                      child: ListTile(
                        //leading: icon,
                        title: Text("${listLocid[index]['text']}"),
                      ),
                    ));
                // return ListTile(
                //   title: Text("Demo ${index}"),
                // );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomSheetContentBengkel extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MediaQuery.of(context).size.height,
      child: Column(
        children: [
          SizedBox(
            height: 50,
            child: Center(
              child: Text(
                "List Bengkel",
                textAlign: TextAlign.center,
              ),
            ),
          ),
          const Divider(thickness: 1),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              onChanged: (value) {
                //filterSearchResultsDriver(value);
              },
              controller: txtSearchBengkelName,
              decoration: pmSearchDecoration(
                label: "Search",
                hint: "Search",
                prefixIcon: Icon(Icons.search, color: Color(0xFFFF8C69)),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: listBengkel == null ? 0 : listBengkel.length,
              itemBuilder: (context, index) {
                return GestureDetector(
                    onTap: () {
                      Navigator.of(context).pop();
                      txtBengkelName.text =
                          listBengkel[index]['text'].toString();
                      txtBengkelId.text = listBengkel[index]['id'].toString();
                    },
                    child: Container(
                      margin: EdgeInsets.symmetric(vertical: 4),
                      child: ListTile(
                        //leading: icon,
                        title: Text("${listBengkel[index]['text']}"),
                      ),
                    ));
                // return ListTile(
                //   title: Text("Demo ${index}"),
                // );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomSheetContentMechanic extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MediaQuery.of(context).size.height,
      child: Column(
        children: [
          SizedBox(
            height: 50,
            child: Center(
              child: Text(
                "List Mechanic",
                textAlign: TextAlign.center,
              ),
            ),
          ),
          const Divider(thickness: 1),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              // onChanged: (value) {
              //   List dummyListData2 = [];
              //   if (value != "" && value != null) {
              //     print(value);
              //     if (value.length >= 3) {
              //       for (var i = 0; i < dummySearchListMcn.length; i++) {
              //         var dtC = dummySearchListMcn[i]['title'].toLowerCase().toString();
              //         print("${dtC} => ${value.toLowerCase().toString()}");
              //         if (dtC.contains(value.toLowerCase().toString())) {
              //           print(dtC);
              //           dummyListData2.add({
              //             "value": dummySearchListMcn[i]['value'].toString(),
              //             "title": dummySearchListMcn[i]['title']
              //           });
              //         }
              //       }
              //     }
              //     if (dummyListData2.length > 0) {
              //       listMechanicId = [];
              //       listMechanicId = dummyListData2;
              //     }
              //     //return;
              //   }
              // },
              controller: txtSearchMechanic,
              decoration: pmSearchDecoration(
                label: "Search",
                hint: "Search",
                prefixIcon: Icon(Icons.search, color: Color(0xFFFF8C69)),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: listMechanicId == null ? 0 : listMechanicId.length,
              itemBuilder: (context, index) {
                return GestureDetector(
                    onTap: () {
                      Navigator.of(context).pop();
                      txtWorkedById.text =
                          listMechanicId[index]['value'].toString();
                      txtWorkedBy.text =
                          listMechanicId[index]['title'].toString();
                    },
                    child: Container(
                      margin: EdgeInsets.symmetric(vertical: 2),
                      child: ListTile(
                        //leading: icon,
                        title: Text("${listMechanicId[index]['title']}"),
                      ),
                    ));
                // return ListTile(
                //   title: Text("Demo ${index}"),
                // );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomSheetContentMechanicStart extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MediaQuery.of(context).size.height,
      child: Column(
        children: [
          SizedBox(
            height: 50,
            child: Center(
              child: Text(
                "List Mechanic",
                textAlign: TextAlign.center,
              ),
            ),
          ),
          const Divider(thickness: 1),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: txtSearchMechanic,
              decoration: pmSearchDecoration(
                label: "Search",
                hint: "Search",
                prefixIcon: Icon(Icons.search, color: Color(0xFFFF8C69)),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: listMechanicId == null ? 0 : listMechanicId.length,
              itemBuilder: (context, index) {
                return GestureDetector(
                    onTap: () {
                      Navigator.of(context).pop();
                      txtWorkedByIdStart.text =
                          listMechanicId[index]['value'].toString();
                      txtWorkedByStart.text =
                          listMechanicId[index]['title'].toString();
                    },
                    child: Container(
                      margin: EdgeInsets.symmetric(vertical: 2),
                      child: ListTile(
                        //leading: icon,
                        title: Text("${listMechanicId[index]['title']}"),
                      ),
                    ));
                // return ListTile(
                //   title: Text("Demo ${index}"),
                // );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomSheetContentMechanicStop extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MediaQuery.of(context).size.height,
      child: Column(
        children: [
          SizedBox(
            height: 50,
            child: Center(
              child: Text(
                "List Mechanic",
                textAlign: TextAlign.center,
              ),
            ),
          ),
          const Divider(thickness: 1),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: txtSearchMechanic,
              decoration: pmSearchDecoration(
                label: "Search",
                hint: "Search",
                prefixIcon: Icon(Icons.search, color: Color(0xFFFF8C69)),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: listMechanicId == null ? 0 : listMechanicId.length,
              itemBuilder: (context, index) {
                return GestureDetector(
                    onTap: () {
                      Navigator.of(context).pop();
                      txtWorkedByIdStop.text =
                          listMechanicId[index]['value'].toString();
                      txtWorkedByStop.text =
                          listMechanicId[index]['title'].toString();
                    },
                    child: Container(
                      margin: EdgeInsets.symmetric(vertical: 2),
                      child: ListTile(
                        //leading: icon,
                        title: Text("${listMechanicId[index]['title']}"),
                      ),
                    ));
                // return ListTile(
                //   title: Text("Demo ${index}"),
                // );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomSheetContentMechanic2 extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MediaQuery.of(context).size.height,
      child: Column(
        children: [
          SizedBox(
            height: 50,
            child: Center(
              child: Text(
                "List Mechanic",
                textAlign: TextAlign.center,
              ),
            ),
          ),
          const Divider(thickness: 1),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: txtSearchMechanic,
              decoration: pmSearchDecoration(
                label: "Search",
                hint: "Search",
                prefixIcon: Icon(Icons.search, color: Color(0xFFFF8C69)),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: listMechanicId == null ? 0 : listMechanicId.length,
              itemBuilder: (context, index) {
                return GestureDetector(
                    onTap: () {
                      Navigator.of(context).pop();
                      txtWorkedById2.text =
                          listMechanicId[index]['value'].toString();
                      txtWorkedBy2.text =
                          listMechanicId[index]['title'].toString();
                    },
                    child: Container(
                      margin: EdgeInsets.symmetric(vertical: 2),
                      child: ListTile(
                        //leading: icon,
                        title: Text("${listMechanicId[index]['title']}"),
                      ),
                    ));
                // return ListTile(
                //   title: Text("Demo ${index}"),
                // );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomSheetContentTypeSR extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 300,
      child: Column(
        children: [
          SizedBox(
            height: 70,
            child: Center(
              child: Text(
                "List Type Service",
                textAlign: TextAlign.center,
              ),
            ),
          ),
          const Divider(thickness: 1),
          Expanded(
            child: ListView.builder(
              itemCount: dataSRType == null ? 0 : dataSRType.length,
              itemBuilder: (context, index) {
                var icon = new Image.asset("assets/img/no-image.jpg",
                    height: 30.00, width: 30.00);
                var srType =
                    dataSRType[index]['id'].toString().replaceAll("\\s", "");
                if (srType == "BODY-REPAIRE" || srType == "BODY - REPAIRE") {
                  icon = new Image.asset('assets/img/body-repair.png',
                      height: 30.00, width: 30.00);
                } else if (srType == "BOOKING") {
                  icon = new Image.asset('assets/img/booking.png',
                      height: 30.00, width: 30.00);
                } else if (srType == "BAN-VELG" || srType == "BAN - VELG") {
                  icon = new Image.asset('assets/img/ban.png',
                      height: 30.00, width: 30.00);
                } else if (srType == "REPAIR") {
                  icon = new Image.asset('assets/img/repair.png',
                      height: 30.00, width: 30.00);
                } else if (srType == "KELENGKAPAN") {
                  icon = new Image.asset('assets/img/kelengkapan.png',
                      height: 30.00, width: 30.00);
                } else if (srType == "SERVICE") {
                  icon = new Image.asset('assets/img/service.png',
                      height: 30.00, width: 30.00);
                } else if (srType == "STORING") {
                  icon = new Image.asset('assets/img/storing.png',
                      height: 30.00, width: 30.00);
                } else {
                  icon = new Image.asset("assets/img/no-image.jpg",
                      height: 30.00, width: 30.00);
                }

                return GestureDetector(
                    onTap: () {
                      Navigator.of(context).pop();
                      txtSrTypeId.text = dataSRType[index]['id'].toString();
                      txtSrType.text = dataSRType[index]['text'].toString();
                      //print(txtSrTypeId.text);
                    },
                    child: Container(
                      margin: EdgeInsets.symmetric(vertical: 4),
                      child: ListTile(
                        leading: icon,
                        title: Text("${dataSRType[index]['text']}"),
                      ),
                    ));
                // return ListTile(
                //   title: Text("Demo ${index}"),
                // );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class FrmServiceRequestOprPM extends StatefulWidget {
  @override
  _FrmServiceRequestOprPMState createState() => _FrmServiceRequestOprPMState();
}

InputDecoration pmSearchDecoration({
  String? label,
  String? hint,
  Widget? prefixIcon,
  Widget? suffixIcon,
  Color focusColor = const Color(0xFFFF8C69),
}) {
  return InputDecoration(
    labelText: label,
    hintText: hint,
    isDense: true,
    filled: true,
    fillColor: Colors.white,
    labelStyle: TextStyle(color: Colors.grey.shade600, fontSize: 13),
    hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 13),
    contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    prefixIcon: prefixIcon,
    suffixIcon: suffixIcon,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: Colors.grey.shade300, width: 1),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: Colors.grey.shade300, width: 1),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: focusColor, width: 2),
    ),
  );
}

class _FrmServiceRequestOprPMState extends State<FrmServiceRequestOprPM>
    with SingleTickerProviderStateMixin {
  // Soft Orange Pastel Theme (design_tab.md)
  final Color primaryOrange = Color(0xFFFF8C69);
  final Color lightOrange = Color(0xFFFFF4E6);
  final Color accentOrange = Color(0xFFFFB347);
  final Color accentOrange2 = Color.fromARGB(255, 221, 155, 62);
  final Color darkOrange = Color.fromARGB(255, 218, 140, 88);
  final Color backgroundColor = Color(0xFFFFFAF5);
  final Color cardColor = Color(0xFFFFF8F0);
  final Color shadowColor = Color(0x20FF8C69);

  InputDecoration softDecoration({
    String? label,
    String? hint,
    bool readOnly = false,
    Widget? suffixIcon,
    Widget? prefixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      isDense: true,
      filled: true,
      fillColor: Colors.white,
      labelStyle: TextStyle(color: Colors.grey.shade600, fontSize: 13),
      hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 13),
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300, width: 1),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: primaryOrange, width: 2),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300, width: 1),
      ),
    );
  }

  ButtonStyle pmBtnStyle(Color bg) {
    return ElevatedButton.styleFrom(
      elevation: 0,
      backgroundColor: bg,
      foregroundColor: Colors.white,
      disabledForegroundColor: Colors.white70,
      shadowColor: Colors.transparent,
      side: BorderSide.none,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    );
  }

  Widget pmBtnLabel(String text) {
    return Text(
      text,
      style: TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w600,
        fontSize: 13,
      ),
    );
  }

  AlertDialog pmAlertDialog({
    required String title,
    required Widget content,
    List<Widget> actions = const <Widget>[],
  }) {
    return AlertDialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      backgroundColor: cardColor,
      titlePadding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      contentPadding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
      actionsPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      title: Text(
        title,
        style: TextStyle(
            color: darkOrange, fontWeight: FontWeight.w700, fontSize: 16),
      ),
      content: content,
      actions: actions,
    );
  }

  String _s(dynamic v) {
    if (v == null) return '';
    final t = v.toString().trim();
    if (t.isEmpty || t == 'null') return '';
    return t;
  }

  String _fmtDt(dynamic v) {
    final s = _s(v);
    if (s.isEmpty) return '';
    DateTime? dt = DateTime.tryParse(s);
    if (dt == null) {
      final patterns = <String>[
        'yyyy-MM-dd HH:mm:ss',
        'yyyy-MM-dd HH:mm',
        "yyyy-MM-dd'T'HH:mm:ss",
        'dd/MM/yyyy HH:mm:ss',
        'dd-MM-yyyy HH:mm:ss',
        'MM/dd/yyyy HH:mm:ss',
      ];
      for (final p in patterns) {
        try {
          dt = DateFormat(p).parse(s);
          break;
        } catch (_) {}
      }
    }
    if (dt == null) return s;
    return DateFormat('yyyy-MM-dd HH:mm:ss').format(dt);
  }

  Widget _kv(String label, String value, {bool dense = false}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: dense ? 0 : 2),
      child: Table(
        columnWidths: const {
          0: IntrinsicColumnWidth(),
          1: FixedColumnWidth(10),
          2: FlexColumnWidth(),
        },
        children: [
          TableRow(children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text(label,
                  style: TextStyle(
                      color: Colors.grey.shade800, fontSize: dense ? 11 : 12)),
            ),
            Align(
              alignment: Alignment.center,
              child: Text(":",
                  style: TextStyle(
                      color: Colors.grey.shade800, fontSize: dense ? 11 : 12)),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                value.isEmpty ? '-' : value,
                style: TextStyle(
                  color: Colors.grey.shade900,
                  fontSize: dense ? 11 : 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ])
        ],
      ),
    );
  }

  Widget _pmBtn({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onPressed,
    bool expanded = true,
  }) {
    final btn = ElevatedButton.icon(
      icon: Icon(icon, color: Colors.white, size: 15),
      label: pmBtnLabel(label),
      onPressed: onPressed,
      style: pmBtnStyle(color),
    );
    return expanded ? Expanded(child: btn) : btn;
  }

  Widget _pmListCard({
    required String title,
    required List<Widget> rows,
    Widget? actions,
    bool compact = false,
  }) {
    final m = compact ? 6.0 : 12.0;
    final v = compact ? 3.0 : 6.0;
    final r = compact ? 10.0 : 14.0;
    return Container(
      margin: EdgeInsets.symmetric(horizontal: m, vertical: v),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(r),
        border: Border.all(color: accentOrange.withOpacity(0.45)),
        boxShadow: [
          BoxShadow(
              color: shadowColor,
              blurRadius: compact ? 4 : 8,
              offset: Offset(0, compact ? 1 : 3)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: double.infinity,
            padding: compact
                ? EdgeInsets.fromLTRB(10, 6, 10, 6)
                : EdgeInsets.fromLTRB(14, 12, 14, 10),
            decoration: BoxDecoration(
              color: lightOrange,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(r),
                topRight: Radius.circular(r),
              ),
            ),
            child: Text(
              title,
              style: TextStyle(
                color: darkOrange,
                fontWeight: FontWeight.w700,
                fontSize: compact ? 12 : 14,
              ),
            ),
          ),
          Padding(
            padding: compact
                ? EdgeInsets.fromLTRB(10, 4, 10, 4)
                : EdgeInsets.fromLTRB(14, 8, 14, 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: rows,
            ),
          ),
          if (actions != null)
            Padding(
              padding: compact
                  ? EdgeInsets.fromLTRB(8, 2, 8, 8)
                  : EdgeInsets.fromLTRB(12, 4, 12, 12),
              child: actions,
            ),
        ],
      ),
    );
  }

  GlobalKey globalScaffoldKey = GlobalKey<ScaffoldState>();
  bool _buttonActive = false;
  ProgressDialog? pr;
  var id_header = 0;
  String scanResult = '';
  var wonumberopname = "";
  var srnumberopname = "";
  GlobalKey<FormState> _oFormKey = GlobalKey<FormState>();
  final String BASE_URL =
      GlobalData.baseUrl; // "http://apps.tuluatas.com:8080/trucking";
  int status_code = 0;
  static const List<String> _knownSrTabs = <String>[
    'SR_TAB_CREATE',
    'SR_TAB_HANDOVER',
    'SR_TAB_OPNAME',
    'SR_TAB_FOREMAN',
    'SR_TAB_PROSES',
    'SR_TAB_QC',
  ];
  List<String> _srTabCodes = <String>[];
  Map<String, String> _srTabTitles = <String, String>{};
  bool _srTabsLoading = true;
  String? _srTabsError;
  late WebViewController _controllerWeb;
  var mechanicID;
  var listItemApprove = [];
  String selMechanicProses = '';
  List<Map<String, dynamic>> lstMechanicID = [];
  String message = "";
  FocusNode myFocusNode = FocusNode();
  late TabController _tabController;
  int _lastTabIndex = 0;

  Future<void> _loadSrTabs() async {
    if (mounted && (!_srTabsLoading || _srTabsError != null)) {
      setState(() { _srTabsLoading = true; _srTabsError = null; });
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      final uri = Uri.parse('${BASE_URL}api/menu/api_menu_sr_tabs.jsp').replace(
        queryParameters: <String, String>{
          'username': prefs.getString('username') ?? '',
          'loginname': prefs.getString('loginname') ?? '',
          'roles': (globals.akses_pages ?? []).join(','),
        },
      );
      final response = await http.get(uri).timeout(const Duration(seconds: 12));
      if (response.statusCode != 200) throw Exception('HTTP ${response.statusCode}');
      final result = jsonDecode(response.body);
      if (result['status_code'] != '200' || result['data'] is! List) {
        throw Exception('Respons tab SR tidak valid');
      }
      final codes = <String>[];
      final titles = <String, String>{};
      for (final item in result['data'] as List) {
        final code = item['code']?.toString() ?? '';
        if (_knownSrTabs.contains(code) && !codes.contains(code)) {
          codes.add(code);
          titles[code] = item['title']?.toString().trim() ?? '';
        }
      }
      if (!mounted) return;
      final oldController = _tabController;
      oldController.removeListener(_handleTabSelection);
      _tabController = TabController(vsync: this, length: codes.length);
      _tabController.addListener(_handleTabSelection);
      setState(() {
        _srTabCodes = codes;
        _srTabTitles = titles;
        _srTabsLoading = false;
        _srTabsError = null;
        _lastTabIndex = 0;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) => oldController.dispose());
      if (codes.isNotEmpty) _loadSrTabData(codes.first);
    } catch (e) {
      if (mounted) setState(() { _srTabsLoading = false; _srTabsError = e.toString(); });
    }
  }

  bool _hasSrTab(String code) => _srTabCodes.contains(code);

  void _openSrTab(String code) {
    final index = _srTabCodes.indexOf(code);
    if (index >= 0) _tabController.animateTo(index);
  }
  TextEditingController txtVehicleId = new TextEditingController();
  TextEditingController txtDriverId = new TextEditingController();

  TextEditingController txtDate = new TextEditingController();
  TextEditingController txtSRNumber = new TextEditingController();
  TextEditingController txtStatus = new TextEditingController();
  TextEditingController txtFromLocid = new TextEditingController();
  TextEditingController txtToLocid = new TextEditingController();
  TextEditingController txtNotes = new TextEditingController();
  TextEditingController txtWodNotes = new TextEditingController();
  TextEditingController txtNotesStart = new TextEditingController();
  TextEditingController txtMCIDStart = new TextEditingController();
  TextEditingController txtNotesStop = new TextEditingController();
  TextEditingController txtMCIDStop = new TextEditingController();
  TextEditingController txtWodCloseNotes = new TextEditingController();
  TextEditingController txtWodCloseNotesQC = new TextEditingController();
  TextEditingController txtApprNotes = new TextEditingController();
  TextEditingController txtKM = new TextEditingController();

  //extEditingController txtSearchVehicle = new TextEditingController();
  TextEditingController txtSearchVehicleFinish = new TextEditingController();
  TextEditingController txtSearchVehicleQC = new TextEditingController();
  TextEditingController txtSearchVehicleStart = new TextEditingController();
  TextEditingController txtSearchListBan = new TextEditingController();
  TextEditingController txtSearchListBanFinish = new TextEditingController();
  TextEditingController txtSearchListBanQC = new TextEditingController();
  TextEditingController txtGenuinoFinish = new TextEditingController();
  TextEditingController txtGenuino = new TextEditingController();
  TextEditingController txtGenuinoQC = new TextEditingController();
  TextEditingController txtfitPost = new TextEditingController();
  TextEditingController txtEstimasi = new TextEditingController();
  List<S2Choice<String>> listStatusRequest = [];

  List<Map<String, dynamic>> collOpnameDetails = [];
  List<Map<String, dynamic>> collTyreFit = [];
  List<Map<String, dynamic>> collTyreNumber = [];
  List<Map<String, dynamic>> dataListTyreFit = [];
  List<Map<String, dynamic>> dataListTyreFitQC = [];
  List<Map<String, dynamic>> dataListOpnameDetail = [];
  List<Map<String, dynamic>> dataListSrOpname = [];
  List<Map<String, dynamic>> dataListItemSearch = [];
  List<Map<String, dynamic>> dataListMechanicProses = [];

  String btnNameCreatePR = "Create PR";
  var isCreatePrNumber = false;
  TextEditingController txtCatalog = new TextEditingController();
  TextEditingController txtItemID = new TextEditingController();
  TextEditingController txtPartName = new TextEditingController();
  TextEditingController txtPrNumber = new TextEditingController();
  TextEditingController txtItemSize = new TextEditingController();
  TextEditingController txtTypeID = new TextEditingController();
  TextEditingController txtTypeAccess = new TextEditingController();
  TextEditingController txtGenuineNoOpname = new TextEditingController();
  TextEditingController txtOpnameMerk = new TextEditingController();
  TextEditingController txtOpnameQty = new TextEditingController();
  TextEditingController txtOpnameQtyEditProses = new TextEditingController();
  TextEditingController txtOpnameQtyEditQC = new TextEditingController();
  //TextEditingController txtOpnameEstimasi = new TextEditingController();
  String selKatalog = "";
  String selEstimasi = "";
  List<Map<String, dynamic>> lstVKatalog = [];
  List<Map<String, dynamic>> lstVKatalogTemp = [];
  int selectedItemQuantity = -1;

  void _showModalListVehicleCHK(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) {
        return _BottomSheetContentVehicleCHK();
      },
    );
  }

  void _showModalListWOCHK(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) {
        return _BottomSheetContentWONumberCHK();
      },
    );
  }

  void _showModalListCabangCHK(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) {
        return _BottomSheetContentCabangCHK();
      },
    );
  }

  void _searchVehicleNameCHK() {
    List dummyListData2 = [];
    if (txtSearchVehicleCHK.text != "" && txtSearchVehicleCHK.text != null) {
      if (txtSearchVehicleCHK.text.length >= 3) {
        for (var i = 0; i < dummySearchListCHK.length; i++) {
          var dtC = dummySearchListCHK[i]['vhcid'].toLowerCase().toString();
          //print("${dtC} => ${txtSearchVehicleCHK.text.toLowerCase().toString()}");
          if (dtC.contains(txtSearchVehicleCHK.text.toLowerCase().toString())) {
            //print(dtC);
            dummyListData2.add({
              "vhcid": dummySearchListCHK[i]['vhcid'].toString(),
              "vhcid": dummySearchListCHK[i]['vhcid']
            });
          }
        }
      }
      if (dummyListData2.length > 0) {
        if (mounted) {
          setState(() {
            listVehicleIdCHK = [];
            listVehicleIdCHK = dummyListData2;
          });
        }
      }
      return;
    }
  }

  void _searchCabangNameCHK() {
    List dummyListData2 = [];
    if (txtSearchCabangNameCHK.text != "" &&
        txtSearchCabangNameCHK.text != null) {
      if (txtSearchCabangNameCHK.text.length >= 3) {
        for (var i = 0; i < dummySearchListCHK.length; i++) {
          var dtC =
              dummySearchListCabangCHK[i]['value'].toLowerCase().toString();
          //print("${dtC} => ${txtSearchCabangNameCHK.text.toLowerCase().toString()}");
          if (dtC
              .contains(txtSearchCabangNameCHK.text.toLowerCase().toString())) {
            //print(dtC);
            dummyListData2.add({
              "value": dummySearchListCabangCHK[i]['value'].toString(),
              "title": dummySearchListCabangCHK[i]['title']
            });
          }
        }
      }
      if (dummyListData2.length > 0) {
        if (mounted) {
          setState(() {
            listLocidCHK = [];
            listLocidCHK = dummyListData2;
          });
        }
      }
      return;
    }
  }

  Future getListCabangCHK() async {
    Uri myUri = Uri.parse(
        "${GlobalData.baseUrl}api/maintenance/sr/refferencce_mcn.jsp?method=list_cabang");
    print(myUri.toString());
    var response =
        await http.get(myUri, headers: {"Accept": "application/json"});

    if (response.statusCode == 200) {
      listLocidCHK = json.decode(response.body);
      //print(listLocidCHK);
      if (listLocidCHK.length == 0 && listLocidCHK == []) {
        alert(globalScaffoldKey.currentContext!, 0,
            "Gagal Load data list cabang", "error");
      } else {
        listLocidCHK = (jsonDecode(response.body) as List)
            .map((dynamic e) => e as Map<String, dynamic>)
            .toList();
        dummySearchListCabangCHK = listLocidCHK;
      }
    } else {
      alert(globalScaffoldKey.currentContext!, 0,
          "Gagal Load data Type List Cabang", "error");
    }
  }

  void getVehicleListCHK() async {
    try {
      var urlData =
          "${GlobalData.baseUrl}api/question_form_checklis.jsp?method=list-vehicle-form";
      var encoded = Uri.encodeFull(urlData);
      print(urlData);
      Uri myUri = Uri.parse(encoded);
      var response =
          await http.get(myUri, headers: {"Accept": "application/json"});
      if (response.statusCode == 200) {
        listVehicleIdCHK = [];
        listVehicleIdCHK = (jsonDecode(response.body) as List)
            .map((dynamic e) => e as Map<String, dynamic>)
            .toList();
        dummySearchListCHK = [];
        dummySearchListCHK = listVehicleIdCHK;
      } else {
        alert(globalScaffoldKey.currentContext!, 0,
            "Gagal load data detail vehcile", "error");
      }
    } catch (e) {
      alert(globalScaffoldKey.currentContext!, 0, "Client, Load data question",
          "error");
      print(e.toString());
    }
  }

  var dataOject = [];
  void getJSONDataCHK() async {
    try {
      EasyLoading.show();
      Uri myUri = Uri.parse(
          "${GlobalData.baseUrl}api/question_form_checklis.jsp?method=list-question-form");
      print(myUri.toString());
      var response =
          await http.get(myUri, headers: {"Accept": "application/json"});

      setState(() {
        // Get the JSON data
        listChecklistValueCHK = [];
        dataCHK = json.decode(response.body);
        if (dataCHK != null && dataCHK.length > 0) {
          for (var i = 0; i < dataCHK.length; i++) {
            listChecklistValueCHK.add(i.toString());
          }
        }
      });
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
    } catch ($e) {
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
    }
  }

  void saveOrUpdateTest(String id, String group_name, String nama_form_check,
      int pilihan, String input, int is_multiple) async {
    print('test');
  }

  void saveOrUpdate(String id, String group_name, String nama_form_check,
      int pilihan, String input, int is_multiple) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String vhcid = txtVHCIDCHK.text;
    var uuid = Uuid();
    var userid = prefs.getString("username") ?? "";
    if (prefs.getString("trxnumber_form_check") == null) {
      prefs.setString("trxnumber_form_check", uuid.v1());
    }
    var trxnumber = prefs.getString("trxnumber_form_check") ?? "";
    Uri myUri = Uri.parse(
        "${GlobalData.baseUrl}api/question_form_checklis.jsp?method=save-or-update&trxnumber=${trxnumber}&id=${id}"
        "&vhcid=${vhcid}&nama_group=${group_name}&nama_form_check=${nama_form_check}&pilihan=${pilihan}&input=${input}&is_multiple=${is_multiple}&userid=${userid}");
    print(myUri.toString());
    var response =
        await http.get(myUri, headers: {"Accept": "application/json"});

    setState(() {
      // Get the JSON data
      var message = json.decode(response.body);
      print(message);
    });
  }

  String pr_number = "";
  Future CreatePurchaseRequest(
      String qty_stock,
      String qty_op_request,
      String itemid,
      String partname,
      String item_size,
      String idtype,
      String idaccess,
      String genuino,
      String merk,
      String notes,
      String nomor_sr) async {
    try {
      if (!EasyLoading.isShow) {
        EasyLoading.show();
      }

      SharedPreferences prefs = await SharedPreferences.getInstance();
      var userid = prefs.getString("name") ?? "";
      var vhcid = txtOpnameVHCID.text.toString().contains("/")
          ? txtOpnameVHCID.text.toString().split("/")[0]
          : txtOpnameVHCID.text.toString();
      var locid = prefs.getString("locid") ?? "";
      var qty_request = qty_op_request;
      Uri myUri = Uri.parse(
          "${GlobalData.baseUrl}api/inventory/permintaan_opr_new.jsp?method=create-pr-v1&userid=${userid}&locid=${locid}&notes=${notes}&nomor_sr=${nomor_sr}&qty_stock=${qty_stock}&qty_request=${qty_request}&vhcid=${vhcid}&itemid=${itemid}&partname=${partname}&item_size=${item_size}&idtype=${idtype}&idaccess=${idaccess}&genuino=${genuino}&merk=${merk}");
      print("permintaan_opr"); //
      print(myUri.toString());
      var response =
          await http.get(myUri, headers: {"Accept": "application/json"});
      var status_code = json.decode(response.body)["status_code"];
      var message = json.decode(response.body)["message"];
      print(message);
      var prNumber = json.decode(response.body)["returnnum"];
      if (response.statusCode == 200) {
        if (status_code == 200) {
          alert(globalScaffoldKey.currentContext!, 1, message, "success");
          pr_number = prNumber;
          txtPrNumber.text = prNumber;
          setState(() {
            btnNameCreatePR = "Save PR";
            METHOD_DETAIL = "PURCHASE-ORDER";
          });
        } else {
          alert(globalScaffoldKey.currentContext!, 3, message, "error");
        }
      }

      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
    } catch ($e) {
      print($e);
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
    }
  }

  Future DeleteDraft() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    print(
        'prefs.getString("trxnumber_form_check") ${prefs.getString("trxnumber_form_check")}');
    if (prefs.getString("trxnumber_form_check") != null) {
      var trxnumber = prefs.getString("trxnumber_form_check") ?? "";
      Uri myUri = Uri.parse(
          "${GlobalData.baseUrl}api/question_form_checklis.jsp?method=delete-draft-form-cheklist&trxnumber=${trxnumber}");
      print(myUri.toString());
      var response =
          await http.get(myUri, headers: {"Accept": "application/json"});

      setState(() {
        var message = json.decode(response.body);
        print(message);
      });
      prefs.remove("trxnumber_form_check");
    }
  }

  Future UpdateAll() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var vhcid = txtVHCIDCHK.text;
    var locid = txtCabangIdCHK.text;
    var vhtalias = txtJenisTypeCHK.text;
    var odometer = txtKMCHK.text;
    var wodwonumber = txtWOCHK.text;
    var trxnumber = prefs.getString("trxnumber_form_check") ?? "";
    Uri myUri = Uri.parse(
        "${GlobalData.baseUrl}api/question_form_checklis.jsp?method=update-form-cheklist&trxnumber=${trxnumber}"
        "&vhcid=${vhcid}&locid=${locid}&vhtalias=${vhtalias}&odometer=${odometer}&wodwonumber=${wodwonumber}");
    print(myUri.toString());
    var response =
        await http.get(myUri, headers: {"Accept": "application/json"});

    setState(() {
      // Get the JSON data
      var status_code = json.decode(response.body)["status_code"];
      var message = json.decode(response.body)["message"];
      if (int.parse(status_code) == 200) {
        resetTeks();
        if (prefs.getString("trxnumber_form_check") != null) {
          prefs.remove("trxnumber_form_check");
        }
        alert(globalScaffoldKey.currentContext!, 1, message, "Success");
        Timer(Duration(seconds: 1), () {
          // 5s over, navigate to a new page
          getJSONDataCHK();
        });
      } else {
        alert(globalScaffoldKey.currentContext!, 2, message, "Warning");
      }
      print(message);
    });
  }

  Future<String> getListMechanicID(String wonumber) async {
    String status = "";
    var urlData =
        "${BASE_URL}api/maintenance/sr/list_mechanicid.jsp?method=list-mechanicid&wonumber=${wonumber}";
    print(urlData);
    var encoded = Uri.encodeFull(urlData);
    Uri myUri = Uri.parse(encoded);
    print(encoded);
    var response =
        await http.get(myUri, headers: {"Accept": "application/json"});

    setState(() {
      var data = json.decode(response.body);
      if (data != null && data.length > 0) {
        lstMechanicID = (jsonDecode(response.body) as List)
            .map((dynamic e) => e as Map<String, dynamic>)
            .toList();
      }
    });
    return status;
  }

  void loopData() {
    for (var i = 0; i < 10; i++) {
      collTyreFit.add({"genuino": i.toString(), "fitpost": i.toString()});
    }

    collTyreFit.removeWhere((element) => element["genuino"] == "1");
    for (var i = 0; i < collTyreFit.length; i++) {
      //print(collTyreFit[i]);
    }
  }

  List dataListOprsStart = []; //FOREMAN
  List dataListOprsFinish = [];
  List dataListOprsQC = [];
  List dataListOprsFinishDummy = [];
  List dataListOprsQCDummy = [];
  List dataListOprsStartDummy = [];
  List<String> selFitPost = [];
  String selFitPostName = '';
  var selFitPostId = "";
  var selFitPostIdFinish = "";
  var selFitPostIdQC = "";
  var selStatusItem = "";
  var selStatusItemEditProses = "";
  var selStatusItemEditQC = "";
  List<String> collectionTyreFit = [];
  int _currentIndex = 0;
  String bSave = "Save Request";
  String bUpdate = "Update Request";
  String bUpdateFOREMAN = "Update Foreman";

  //VARIABLE FRIT
  // TBLTYREFIT = SNTYRE_STATUS
  // FITTYREID = ITDITEMID
  // FITSERIALNO = TYRENUMBER
  // STARTDATE = CURDATE
  // STARTKM = KM MOBIL TERAKHIR (TBLVEHICLE/VHCKM)
  // TYREBRAND = MERK
  // TYREPATTERN =  ITMALIAS
  // TYREPRICE = ITDUNITCOST
  // GENUINENO = ORIGINAL_SN
  String METHOD_DETAIL = '';
  String fnVHCID = '';
  String fnVHCIDQC = '';
  String fnFITTYREID = '';
  String fnFITSERIALNO = '';
  String fnSTARTDATE = '';
  String fnSTARTKM = '0';
  String fnSTARTKMQC = '0';
  String fnTYREBRAND = '';
  String fnTYREPATTERN = '';
  String fnTYREPRICE = '';
  String fnGENUINENO = '';
  String fnFitPost = '';
  String fnWONUMBER = '';
  String fnSRNUMBER = '';
  String fnWONUMBERQC = '';

  //
  _goBack(BuildContext context) {
    if (this.mounted) {
      DeleteDraft();
    }
    resetTeks();
    btnSubmitText = bSave;
    Navigator.pushReplacement(
        context, MaterialPageRoute(builder: (context) => ViewDashboard()));
  }

  void resetTeksFinishOpname() {
    txtCatalog.text = "";
    txtItemID.text = "";
    txtPartName.text = "";
    txtOpnameMerk.text = "";
    txtTypeID.text = "";
    txtTypeAccess.text = "";
    txtGenuineNoOpname.text = "";
    txtOpnameQty.text = "";
    METHOD_DETAIL = '';
    fnVHCIDQC = '';
    fnSTARTKMQC = '';
    fnWONUMBERQC = '';
    fnWONUMBER = '';
    fnSRNUMBER = '';
    //selEstimasi="";
    //selKatalog="";
    //selStatusItem="";
  }

  void resetTeksFinishOpnameDetail() {
    txtCatalog.text = "";
    txtItemID.text = "";
    txtPartName.text = "";
    txtOpnameMerk.text = "";
    txtTypeID.text = "";
    txtTypeAccess.text = "";
    txtGenuineNoOpname.text = "";
    txtOpnameQty.text = "";
    txtItemSize.text = "";
    tab_name = "";
    status_apr = "NEW";
  }

  String _katalogTitleOf(String kode) {
    final k = kode.trim();
    if (k.isEmpty) return '';
    for (final e in lstVKatalog) {
      final v = (e['value']?.toString() ?? '').trim();
      if (v == k) {
        final t = (e['title']?.toString() ?? '').trim();
        return t.isEmpty ? k : t;
      }
    }
    return k;
  }

  String _katalogChoiceTitle(Map item) {
    final t = (item['title']?.toString() ?? '').trim();
    final v = (item['value']?.toString() ?? '').trim();
    if (t.isNotEmpty) return t;
    return v;
  }

  String _resolveKatalogValue(String itpid) {
    final kode = itpid.trim();
    if (kode.isEmpty) return selKatalog;
    for (final e in lstVKatalog) {
      final v = (e['value']?.toString() ?? '').trim();
      if (v == kode) return v;
    }
    String? best;
    for (final e in lstVKatalog) {
      final v = (e['value']?.toString() ?? '').trim();
      if (v.isNotEmpty && (kode == v || kode.startsWith(v))) {
        if (best == null || v.length > best.length) best = v;
      }
    }
    return best ?? kode;
  }

  void _ensureKatalogChoice(String kode) {
    if (kode.isEmpty) return;
    final exists =
        lstVKatalog.any((e) => (e['value']?.toString() ?? '').trim() == kode);
    if (!exists) {
      lstVKatalog = [
        ...lstVKatalog,
        {'value': kode, 'title': kode},
      ];
      lstVKatalogTemp = lstVKatalog;
    }
  }

  void _applySparepartSelection(dynamic item, {String? itemIdOverride}) {
    final itpid = (item['itpid'] ?? '').toString().trim();
    setState(() {
      if (service_typeid == "PM1" ||
          service_typeid == "PM2" ||
          service_typeid == "PM3") {
        final qty = item['quantity'];
        if (qty != null && qty.toString().isNotEmpty) {
          txtOpnameQty.text = qty.toString();
        }
      }
      final itemId =
          (itemIdOverride ?? item['item_id']?.toString() ?? '').trim();
      final partName = (item['part_name']?.toString() ?? '').trim();
      txtItemID.text = itemId;
      txtPartName.text = partName;
      txtItemSize.text = item['item_size']?.toString() ?? '';
      txtTypeID.text = item['type']?.toString() ?? '';
      txtTypeAccess.text = item['accessories']?.toString() ?? '';
      txtGenuineNoOpname.text = item['genuine_no']?.toString() ?? '';
      txtOpnameMerk.text = item['merk']?.toString() ?? '';
      if (itpid.isNotEmpty) {
        selKatalog = _resolveKatalogValue(itpid);
        _ensureKatalogChoice(selKatalog);
      }
      nama_katalog =
          selKatalog.isEmpty ? '' : '(${_katalogTitleOf(selKatalog)})';
    });
  }

  void resetTeksFinish() {
    fnVHCID = '';
    fnFITTYREID = '';
    fnFITSERIALNO = '';
    fnSTARTDATE = '';
    fnSTARTKM = '0';
    fnTYREBRAND = '';
    fnTYREPATTERN = '';
    fnTYREPRICE = '';
    fnGENUINENO = '';
    fnFitPost = '';
    fnWONUMBER = '';
    fnWONUMBERQC = '';
    selFitPostIdFinish = '';
    selFitPostIdQC = '';
    tab_name = "";
    status_apr = "NEW";
    //List<String> collectionTyreFitFinish = [];
  }

  void resetTeks() {
    setState(() {
      selFitPostName = '';
      status_code = 0;
      message = "";
      txtDate.text = "";
      txtSRNumber.text = "";
      txtKM.text = "0";
      txtWodNotes.text = "";
      txtWodCloseNotes.text = "";
      txtWodCloseNotesQC.text = "";
      txtApprNotes.text = "";
      srnumber = "";
      txtNotesAlert.text = "";
      txtSrType.text = "";
      txtSrTypeId.text = "";
      txtDriverName.text = "";
      txtVehicleName.text = "";
      txtDriverIdList.text = "";
      txtVehicleIdList.text = "";
      txtCabangName.text = "";
      txtCabangId.text = "";
      txtSearchVehicle.text = "";
      txtSearchDriver.text = "";
      txtWorkedById.text = "";
      txtWorkedBy.text = "";
      txtNotes.text = "";
      txtWodNotes.text = "";
      txtSearchDriver.text = '';
      txtSearchVehicle.text = '';
      txtDriverName.text = '';
      is_edit_req = false;
      selFitPost = [];
      selFitPostId = '';
      txtfitPost.text = "";
      txtGenuino.text = "";
      txtGenuinoQC.text = "";
      selFitPostId = "";
      collTyreFit = [];
      collTyreNumber = [];
      selFitPostName = '';
      txtNotesStart.text = '';
      txtWorkedByStart.text = '';
      txtWorkedByIdStart.text = '';
      tab_name = "";
      status_apr = "NEW";

      txtNotesStop.text = '';
      txtWorkedByStop.text = '';
      txtWorkedByIdStop.text = '';

      btnSubmitText = bSave;
    });
  }

  void _showModalListSR(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) {
        return _BottomSheetContentTypeSR();
      },
    );
  }

  Future<void> _showModalListMechanic(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return _BottomSheetContentMechanic();
      },
    );
  }

  void _showModalListMechanicStart(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) {
        return _BottomSheetContentMechanicStart();
      },
    );
  }

  void _showModalListMechanicStop(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) {
        return _BottomSheetContentMechanicStop();
      },
    );
  }

  Future<void> _showModalListMechanic2(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return _BottomSheetContentMechanic2();
      },
    );
  }

  void _showModalListDriver(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) {
        return _BottomSheetContentDriver();
      },
    );
  }

  void _showModalListVehicle(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) {
        return _BottomSheetContentVehicle();
      },
    );
  }

  void _showModalListBengkel(BuildContext context) {
    if (is_edit_req == false) {
      showModalBottomSheet<void>(
        context: context,
        builder: (context) {
          return _BottomSheetContentBengkel();
        },
      );
    }
  }

  void _showModalListCabang(BuildContext context) {
    if (is_edit_req == false) {
      showModalBottomSheet<void>(
        context: context,
        builder: (context) {
          return _BottomSheetContentCabang();
        },
      );
    }
  }

  //Future<String> getVehicleType() async {
  Future<String> getMenuKatalog() async {
    String status = "";
    var urlData =
        "${BASE_URL}api/maintenance/sr/menu_opname.jsp?method=menu-sr&service_typeid=$service_typeid&merk=$pm_merk&vhttype=$pm_vhttype";

    var encoded = Uri.encodeFull(urlData);
    Uri myUri = Uri.parse(encoded);
    print(encoded);
    var response =
        await http.get(myUri, headers: {"Accept": "application/json"});

    setState(() {
      var data = json.decode(response.body);
      if (data != null && data.length > 0) {
        lstVKatalog = (jsonDecode(response.body) as List)
            .map((dynamic e) => e as Map<String, dynamic>)
            .toList();
        lstVKatalogTemp = lstVKatalog;
      }
    });
    return status;
  }

  Future getListBanTMS(bool isload, String search) async {
    try {
      if (isload) {
        if (!EasyLoading.isShow) {
          EasyLoading.show();
        }
      }

      var urlData = search == null || search == ''
          ? "${BASE_URL}api/maintenance/sr/refferencce_mcn.jsp?method=list-ban-sr"
          : "${BASE_URL}api/maintenance/sr/refferencce_mcn.jsp?method=list-ban-sr&search=${search}";
      var encoded = Uri.encodeFull(urlData);
      print(urlData);
      Uri myUri = Uri.parse(encoded);
      var response =
          await http.get(myUri, headers: {"Accept": "application/json"});
      if (response.statusCode == 200) {
        setState(() {
          listBanTms = (jsonDecode(response.body) as List)
              .map((dynamic e) => e as Map<String, dynamic>)
              .toList();
          //print('loaded ban tms ${listBanTms.length}');
          dummylistBanTms = listBanTms;
        });
      } else {
        alert(globalScaffoldKey.currentContext!, 0,
            "Gagal load data detail ban", "error");
      }
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
    } catch (e) {
      alert(globalScaffoldKey.currentContext!, 0, "Client, Load data ban",
          "error");
      print(e.toString());
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
    }
  }

  Future getListBanTMSQC(bool isload, String search) async {
    try {
      if (isload) {
        if (!EasyLoading.isShow) {
          EasyLoading.show();
        }
      }

      var urlData = search == null || search == ''
          ? "${BASE_URL}api/maintenance/sr/refferencce_mcn.jsp?method=list-qc-sr"
          : "${BASE_URL}api/maintenance/sr/refferencce_mcn.jsp?method=list-qc-sr&search=${search}";
      var encoded = Uri.encodeFull(urlData);
      print(urlData);
      Uri myUri = Uri.parse(encoded);
      var response =
          await http.get(myUri, headers: {"Accept": "application/json"});
      if (response.statusCode == 200) {
        setState(() {
          listBanTmsQC = (jsonDecode(response.body) as List)
              .map((dynamic e) => e as Map<String, dynamic>)
              .toList();
          //print('loaded qc tms ${listBanTmsQC.length}');
          dummylistBanTmsQC = listBanTmsQC;
        });
      } else {
        alert(globalScaffoldKey.currentContext!, 0,
            "Gagal load data detail ban", "error");
      }
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
    } catch (e) {
      alert(globalScaffoldKey.currentContext!, 0, "Client, Load data ban",
          "error");
      print(e.toString());
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
    }
  }

  Future getListMechanicStaff() async {
    Uri myUri = Uri.parse(
        "${BASE_URL}api/maintenance/sr/refferencce_mcn.jsp?method=mechanic-list&jabatan=STAFF");
    print(myUri.toString());
    var response =
        await http.get(myUri, headers: {"Accept": "application/json"});

    if (response.statusCode == 200) {
      print('loaded mechanic');
      setState(() {
        listMechanicId = (jsonDecode(response.body) as List)
            .map((dynamic e) => e as Map<String, dynamic>)
            .toList();
        dummySearchListMcn = listMechanicId;
      });
    } else {
      alert(globalScaffoldKey.currentContext!, 0,
          "Gagal load data detail mechanic", "error");
    }
  }

  void getDriverById() async {
    try {
      var urlData =
          "${BASE_URL}api/maintenance/sr/list_driver.jsp?method=lookup-driver-v1";
      var encoded = Uri.encodeFull(urlData);
      print(urlData);
      Uri myUri = Uri.parse(encoded);
      var response =
          await http.get(myUri, headers: {"Accept": "application/json"});
      setState(() {
        if (response.statusCode == 200) {
          print('loaded driver');
          listDriverId = (jsonDecode(response.body) as List)
              .map((dynamic e) => e as Map<String, dynamic>)
              .toList();
          dummySearchList = listDriverId;
        } else {
          alert(globalScaffoldKey.currentContext!, 0,
              "Gagal load data detail driver", "error");
        }
      });
    } catch (e) {
      alert(globalScaffoldKey.currentContext!, 0, "Client, Load data driver $e",
          "error");
      print(e.toString());
    }
  }

  Future getListSR() async {
    Uri myUri = Uri.parse(
        "${BASE_URL}api/maintenance/sr/refferencce_mcn.jsp?method=list_typeservice-pm");
    print(myUri.toString());
    var response =
        await http.get(myUri, headers: {"Accept": "application/json"});

    if (response.statusCode == 200) {
      dataSRType = json.decode(response.body);
      //print(dataSRType);
      if (dataSRType.length == 0 && dataSRType == []) {
        alert(globalScaffoldKey.currentContext!, 0,
            "Gagal Load data Type Service", "error");
      } else {
        dataSRType = (jsonDecode(response.body) as List)
            .map((dynamic e) => e as Map<String, dynamic>)
            .toList();
      }
    } else {
      alert(globalScaffoldKey.currentContext!, 0,
          "Gagal Load data Type Service", "error");
    }
  }

  Future getListCabang() async {
    Uri myUri = Uri.parse(
        "${BASE_URL}api/maintenance/sr/refferencce_mcn.jsp?method=list_cabang");
    print(myUri.toString());
    var response =
        await http.get(myUri, headers: {"Accept": "application/json"});

    if (response.statusCode == 200) {
      listLocid = json.decode(response.body);
      listBengkel = listLocid;
      //print(listLocid);
      if (listLocid.length == 0 && listLocid == []) {
        alert(globalScaffoldKey.currentContext!, 0,
            "Gagal Load data list cabang", "error");
      } else {
        listLocid = (jsonDecode(response.body) as List)
            .map((dynamic e) => e as Map<String, dynamic>)
            .toList();
        listBengkel = listLocid;
        dummySearchListCabang = listBengkel;
        dummySearchListBengkel = listLocid;
      }
    } else {
      alert(globalScaffoldKey.currentContext!, 0,
          "Gagal Load data Type List Cabang", "error");
    }
  }

  void getVehicleListOld(String cabangId) async {
    if (is_edit_req == true) return;
    try {
      var urlData =
          "${BASE_URL}api/maintenance/sr/list_vehicle.jsp?method=lookup-vehicle-v1&locid=" +
              cabangId;
      var encoded = Uri.encodeFull(urlData);
      print(urlData);
      Uri myUri = Uri.parse(encoded);
      var response =
          await http.get(myUri, headers: {"Accept": "application/json"});
      if (response.statusCode == 200) {
        listVehicleId = [];
        listVehicleId = (jsonDecode(response.body) as List)
            .map((dynamic e) => e as Map<String, dynamic>)
            .toList();
        dummySearchList2 = [];
        dummySearchList2 = listVehicleId;
      } else {
        alert(globalScaffoldKey.currentContext!, 0,
            "Gagal load data detail vehcile", "error");
      }
    } catch (e) {
      alert(globalScaffoldKey.currentContext!, 0, "Client, Load data driver",
          "error");
      print(e.toString());
    }
  }

  void getVehicleListNonLocid(String cabangId) async {
    if (is_edit_req == true) return;
    try {
      var urlData =
          "${BASE_URL}api/maintenance/sr/list_vehicle.jsp?method=lookup-vehicle-v2&locid=";
      var encoded = Uri.encodeFull(urlData);
      print(urlData);
      Uri myUri = Uri.parse(encoded);
      var response =
          await http.get(myUri, headers: {"Accept": "application/json"});
      if (response.statusCode == 200) {
        listVehicleId = [];
        listVehicleId = (jsonDecode(response.body) as List)
            .map((dynamic e) => e as Map<String, dynamic>)
            .toList();
        dummySearchList2 = [];
        dummySearchList2 = listVehicleId;
      } else {
        alert(globalScaffoldKey.currentContext!, 0,
            "Gagal load data detail vehcile", "error");
      }
    } catch (e) {
      alert(globalScaffoldKey.currentContext!, 0, "Client, Load data driver",
          "error");
      print(e.toString());
    }
  }

  // void getLocidList() async {
  //   try {
  //     var urlData =
  //         "${BASE_URL}api/maintenance/sr/list_locid.jsp?method=lookup-locid-v1";
  //     var encoded = Uri.encodeFull(urlData);
  //     print(urlData);
  //     Uri myUri = Uri.parse(encoded);
  //     var response =
  //         await http.get(myUri, headers: {"Accept": "application/json"});
  //     setState(() {
  //       if (response.statusCode == 200) {
  //         listFrom = (jsonDecode(response.body) as List)
  //             .map((dynamic e) => e as Map<String, dynamic>)
  //             .toList();
  //         listTo = listFrom;
  //       } else {
  //         alert(globalScaffoldKey.currentContext!, 0,
  //             "Gagal load data detail vehcile", "error");
  //       }
  //     });
  //   } catch (e) {
  //     alert(globalScaffoldKey.currentContext!, 0, "Client, Load data driver",
  //         "error");
  //     print(e.toString());
  //   }
  // }

  void getItemBarcode(String url, String itemid) async {
    //print("getItemBarcode ${getItemBarcode}");
    var urlData = url;
    var encoded = Uri.encodeFull(urlData);
    Uri myUri = Uri.parse(encoded);
    print(encoded);
    http.Response response = await http.get(myUri);
    print("Data katalog");
    //print(response.body.toString());
    setState(() {
      if (response.statusCode == 200) {
        List result = json.decode(response.body);
        //print(result.length);
        if (result != null && result.length > 0) {
          _applySparepartSelection(result[0], itemIdOverride: itemid);
          myFocusNode.requestFocus();
        } else {
          alert(globalScaffoldKey.currentContext!, 2,
              "Data inventory tidak ditemukan", "warning");
        }
      } else {
        alert(globalScaffoldKey.currentContext!, 0,
            "Error,Response server ${response.statusCode}", "error");
      }
    });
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
    setState(() {
      this.scanResult = scanResult;
      txtItemID.text = scanResult;
    });

    ///print("scanResult : $scanResult");
    if (scanResult.isNotEmpty) {
      var itemID = scanResult;
      var urlBase = "";
      if (METHOD_DETAIL == "PURCHASE-ORDER") {
        urlBase =
            "${BASE_URL}api/inventory/list_item_sr_katalog_new.jsp?method=list-purchase-order-v1&warehouseid=${globals.from_ware_house}&search=$itemID&is_barcode=1&katalog=${selKatalog}&service_typeid=${service_typeid}&merk=${pm_merk}&vhttype=${pm_vhttype}&wonumber=${wonumberopname}&srnumber=${srnumberopname}";
      } else {
        urlBase =
            "${BASE_URL}api/inventory/list_item_sr_katalog_new.jsp?method=list-items-v1&warehouseid=${globals.from_ware_house}&search=$itemID&is_barcode=1&katalog=${selKatalog}&service_typeid=${service_typeid}&merk=${pm_merk}&vhttype=${pm_vhttype}&wonumber=${wonumberopname}&srnumber=${srnumberopname}";
      }

      var url = urlBase;
      print(url);
      getItemBarcode(url, itemID);
    }
  }

  void updateButtonState(String text) {
    // if text field has a value and button is inactive
    if (text != null && text.length > 0 && !_buttonActive) {
      setState(() {
        _buttonActive = true;
        getItemByText(text);
      });
    } else if ((text == null || text.length == 0) && _buttonActive) {
      setState(() {
        _buttonActive = false;
      });
    }
  }

  Future getItemByText(String itemIDs) async {
    setState(() {
      var itemID = itemIDs;
      var urlBase = "";
      if (METHOD_DETAIL == "PURCHASE-ORDER") {
        urlBase =
            "${BASE_URL}api/inventory/list_item_barcode_mobile.jsp?method=list-purchase-order-v1&warehouseid=${globals.from_ware_house}&search=$itemID&is_barcode=1";
      } else {
        urlBase =
            "${BASE_URL}api/inventory/list_item_barcode_mobile.jsp?method=list-items-v1&warehouseid=${globals.from_ware_house}&search=$itemID&is_barcode=1";
      }
      var url = urlBase;

      getItemBarcode(url, itemIDs);
    });
  }

  void saveFitPost() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      if (fnVHCID == null || fnVHCID == "") {
        alert(globalScaffoldKey.currentContext!, 0,
            "VEHICLE ID tidak boleh kosong", "error");
      } else if (id_header == 0) {
        alert(
            globalScaffoldKey.currentContext!,
            0,
            "Opname number tidak boleh kosong, silahkan di buat terlebih dahulu, create Opname",
            "error");
      } else if (fnWONUMBER == null || fnWONUMBER == "") {
        alert(globalScaffoldKey.currentContext!, 0,
            "WONUMBER tidak boleh kosong", "error");
      } else if (fnGENUINENO == null || fnGENUINENO == "") {
        alert(globalScaffoldKey.currentContext!, 0,
            "Genuine Number/Sn tidak boleh kosong", "error");
      } else if (fnFitPost == null || fnFitPost == "") {
        alert(globalScaffoldKey.currentContext!, 0,
            "Fit POST tidak boleh kosong", "error");
      } else if (fnFITTYREID == null || fnFITTYREID == "") {
        alert(globalScaffoldKey.currentContext!, 0,
            "ITEM ID tidak boleh kosong", "error");
      } else if (fnFITSERIALNO == null || fnFITSERIALNO == "") {
        alert(globalScaffoldKey.currentContext!, 0,
            "FIT Serial Number tidak boleh kosong", "error");
      } else if (fnSTARTKM == null || fnSTARTKM == "") {
        alert(globalScaffoldKey.currentContext!, 0, "KM tidak boleh kosong",
            "error");
      } else if (double.parse(fnSTARTKM) <= 0) {
        alert(globalScaffoldKey.currentContext!, 0, "KM tidak boleh 1000",
            "error");
      } else if (fnTYREPRICE == null || fnTYREPRICE == "") {
        alert(globalScaffoldKey.currentContext!, 0, "Price tidak boleh kosong",
            "error");
      } else if (double.parse(fnTYREPRICE) <= 0) {
        alert(globalScaffoldKey.currentContext!, 0, "Price tidak boleh 1000",
            "error");
      } else {
        EasyLoading.show();
        print('SAVE GENUINE DETAIL');
        var encoded = Uri.encodeFull(
            "${BASE_URL}api/maintenance/sr/create_delete_tyre_fit.jsp");
        print(encoded);
        Uri urlEncode = Uri.parse(encoded);
        print('txtfitPost.text ${txtfitPost.text}');
        var data = {
          'method': "create-item-fitpost-v2",
          'wonumber': fnWONUMBER,
          'id_header': id_header,
          'vhcid': fnVHCID,
          'fittyreid': fnFITTYREID,
          'fitserialno': fnFITSERIALNO,
          'startdate': fnSTARTDATE,
          'startkm': fnSTARTKM,
          'tyrebrand': fnTYREBRAND,
          'tyrepattern': fnTYREPATTERN,
          'tyreprice': fnTYREPRICE,
          'genuineno': fnGENUINENO,
          'fitpost': fnFitPost,
          'userid': userid.toUpperCase(),
          'company': 'AN'
        };
        //print(data); //DEMO
        final response = await http.post(
          urlEncode,
          body: data,
          headers: {
            "Content-Type": "application/x-www-form-urlencoded",
          },
          encoding: Encoding.getByName('utf-8'),
        );
        print(response.body);
        setState(() {
          if (response.statusCode == 200) {
            status_code = json.decode(response.body)["status_code"];
            message = json.decode(response.body)["message"];
            //print(response);
            if (status_code == 200) {
              showDialog(
                context: globalScaffoldKey.currentContext!,
                builder: (context) => pmAlertDialog(
                  title: 'Information',
                  content: Text("$message"),
                  actions: <Widget>[
                    new ElevatedButton.icon(
                      icon: Icon(
                        Icons.info,
                        color: Colors.white,
                        size: 24.0,
                      ),
                      label: pmBtnLabel("Ok"),
                      onPressed: () {
                        Navigator.of(context, rootNavigator: true).pop();
                        resetTeksFinish();
                      },
                      style: ElevatedButton.styleFrom(
                          elevation: 0.0,
                          backgroundColor: primaryOrange,
                          padding:
                              EdgeInsets.symmetric(horizontal: 5, vertical: 0),
                          textStyle: TextStyle(
                              fontSize: 12, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              );
            } else {
              alert(
                  globalScaffoldKey.currentContext!, 0, "${message}", "error");
            }
          } else {
            alert(globalScaffoldKey.currentContext!, 0,
                "${response.statusCode}", "error");
          }
        });
      }
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
    } catch (e) {
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
      alert(globalScaffoldKey.currentContext!, 0, "Client, ${e}", "error");
      print(e.toString());
    }
  }

  void saveFitPostQC() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      if (fnVHCID == null || fnVHCID == "") {
        alert(globalScaffoldKey.currentContext!, 0,
            "VEHICLE ID tidak boleh kosong", "error");
      } else if (id_header == 0) {
        alert(
            globalScaffoldKey.currentContext!,
            0,
            "Opname number tidak boleh kosong, silahkan di buat terlebih dahulu, create Opname",
            "error");
      } else if (fnWONUMBER == null || fnWONUMBER == "") {
        alert(globalScaffoldKey.currentContext!, 0,
            "WONUMBER tidak boleh kosong", "error");
      } else if (fnGENUINENO == null || fnGENUINENO == "") {
        alert(globalScaffoldKey.currentContext!, 0,
            "Genuine Number/Sn tidak boleh kosong", "error");
      } else if (fnFitPost == null || fnFitPost == "") {
        alert(globalScaffoldKey.currentContext!, 0,
            "Fit POST tidak boleh kosong", "error");
      } else if (fnFITTYREID == null || fnFITTYREID == "") {
        alert(globalScaffoldKey.currentContext!, 0,
            "ITEM ID tidak boleh kosong", "error");
      } else if (fnFITSERIALNO == null || fnFITSERIALNO == "") {
        alert(globalScaffoldKey.currentContext!, 0,
            "FIT Serial Number tidak boleh kosong", "error");
      } else if (fnSTARTKM == null || fnSTARTKM == "") {
        alert(globalScaffoldKey.currentContext!, 0, "KM tidak boleh kosong",
            "error");
      } else if (double.parse(fnSTARTKM) <= 0) {
        alert(globalScaffoldKey.currentContext!, 0, "KM tidak boleh 1000",
            "error");
      } else if (fnTYREPRICE == null || fnTYREPRICE == "") {
        alert(globalScaffoldKey.currentContext!, 0, "Price tidak boleh kosong",
            "error");
      } else if (double.parse(fnTYREPRICE) <= 0) {
        alert(globalScaffoldKey.currentContext!, 0, "Price tidak boleh 1000",
            "error");
      } else {
        EasyLoading.show();
        print('SAVE GENUINE DETAIL');
        var encoded = Uri.encodeFull(
            "${BASE_URL}api/maintenance/sr/create_delete_tyre_fit.jsp");
        print(encoded);
        Uri urlEncode = Uri.parse(encoded);
        print('txtfitPost.text ${txtfitPost.text}');
        var data = {
          'method': "create-item-fitpost-v2",
          'wonumber': fnWONUMBER,
          'id_header': id_header,
          'vhcid': fnVHCIDQC,
          'fittyreid': fnFITTYREID,
          'fitserialno': fnFITSERIALNO,
          'startdate': fnSTARTDATE,
          'startkm': fnSTARTKM,
          'tyrebrand': fnTYREBRAND,
          'tyrepattern': fnTYREPATTERN,
          'tyreprice': fnTYREPRICE,
          'genuineno': fnGENUINENO,
          'fitpost': fnFitPost,
          'userid': userid.toUpperCase(),
          'company': 'AN'
        };
        //print(data); //DEMO
        final response = await http.post(
          urlEncode,
          body: data,
          headers: {
            "Content-Type": "application/x-www-form-urlencoded",
          },
          encoding: Encoding.getByName('utf-8'),
        );
        //print(response.body);
        setState(() {
          if (response.statusCode == 200) {
            status_code = json.decode(response.body)["status_code"];
            message = json.decode(response.body)["message"];
            //print(response);
            if (status_code == 200) {
              showDialog(
                context: globalScaffoldKey.currentContext!,
                builder: (context) => pmAlertDialog(
                  title: 'Information',
                  content: Text("$message"),
                  actions: <Widget>[
                    new ElevatedButton.icon(
                      icon: Icon(
                        Icons.info,
                        color: Colors.white,
                        size: 24.0,
                      ),
                      label: pmBtnLabel("Ok"),
                      onPressed: () {
                        Navigator.of(context, rootNavigator: true).pop();
                        resetTeksFinish();
                      },
                      style: ElevatedButton.styleFrom(
                          elevation: 0.0,
                          backgroundColor: primaryOrange,
                          padding:
                              EdgeInsets.symmetric(horizontal: 5, vertical: 0),
                          textStyle: TextStyle(
                              fontSize: 12, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              );
            } else {
              alert(
                  globalScaffoldKey.currentContext!, 0, "${message}", "error");
            }
          } else {
            alert(globalScaffoldKey.currentContext!, 0,
                "${response.statusCode}", "error");
          }
        });
      }
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
    } catch (e) {
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
      alert(globalScaffoldKey.currentContext!, 0, "Client, ${e}", "error");
      print(e.toString());
    }
  }

  void createOpnameDev() async {
    id_header = 2355;
    METHOD_DETAIL = 'OPNAME';
    alert(globalScaffoldKey.currentContext!, 3, "Dev Success", "info");
  }

  void createOpname() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      if (txtOpnameVHCID.text == null || txtOpnameVHCID.text == "") {
        alert(globalScaffoldKey.currentContext!, 0,
            "VEHICLE ID tidak boleh kosong", "error");
      } else if (wonumberopname == null || wonumberopname == "") {
        alert(globalScaffoldKey.currentContext!, 0,
            "Wo Number tidak boleh kosong", "error");
      } else {
        EasyLoading.show();
        print('Create New OPNAME');
        var encoded = Uri.encodeFull(
            "${BASE_URL}api/maintenance/sr/create_opname_sr.jsp");
        print(encoded);
        Uri urlEncode = Uri.parse(encoded);
        print('txtfitPost.text ${txtfitPost.text}');
        var data = {
          'method': "create-header",
          'vhcid': txtOpnameVHCID.text,
          'wonumber': wonumberopname,
          'userid': userid.toUpperCase(),
          'company': 'AN'
        };
        //print(data); //DEMO
        final response = await http.post(
          urlEncode,
          body: data,
          headers: {
            "Content-Type": "application/x-www-form-urlencoded",
          },
          encoding: Encoding.getByName('utf-8'),
        );
        //print(response.body);

        setState(() {
          if (response.statusCode == 200) {
            status_code = json.decode(response.body)["status_code"];
            message = json.decode(response.body)["message"];
            //print(response);
            if (status_code == 200) {
              if (EasyLoading.isShow) {
                EasyLoading.dismiss();
                var a = json.decode(response.body)["id_header"];
                id_header = int.parse(a);
                METHOD_DETAIL = 'OPNAME';
                alert(
                    globalScaffoldKey.currentContext!, 3, "${message}", "info");
              }
            } else {
              if (EasyLoading.isShow) {
                EasyLoading.dismiss();
              }
              alert(globalScaffoldKey.currentContext!, 3, "${message}", "info");
            }
          } else {
            if (EasyLoading.isShow) {
              EasyLoading.dismiss();
            }
            alert(globalScaffoldKey.currentContext!, 0,
                "${response.statusCode}", "error");
          }
        });
      }
    } catch (e) {
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
      alert(globalScaffoldKey.currentContext!, 0, "Client, ${e}", "error");
      print(e.toString());
    }
  }

  // void SavePurchaseOrder() async {
  //   try {
  //     SharedPreferences prefs = await SharedPreferences.getInstance();
  //     var locid = prefs.getString("locid") ?? "";
  //     if (id_header <= 0) {
  //       alert(globalScaffoldKey.currentContext!, 0,
  //           "Silahkan create opname terlebih dahulu", "error");
  //     } else if (txtPrNumber.text == null || txtPrNumber.text == "") {
  //       alert(globalScaffoldKey.currentContext!, 0,
  //           "VEHICLE ID tidak boleh kosong", "error");
  //     } else if (txtOpnameVHCID.text == null || txtOpnameVHCID.text == "") {
  //       alert(globalScaffoldKey.currentContext!, 0,
  //           "VEHICLE ID tidak boleh kosong", "error");
  //     }
  //     // else if (selEstimasi == null || selEstimasi == "") {
  //     //   alert(globalScaffoldKey.currentContext!, 0,
  //     //       "Estimasi tidak boleh kosong", "error");
  //     // }
  //     else if (txtOpnameQty.text == null || txtOpnameQty.text == "") {
  //       alert(globalScaffoldKey.currentContext!, 0, "QTY tidak boleh kosong",
  //           "error");
  //     } else if (double.parse(txtOpnameQty.text) <= 0 &&
  //         selStatusItem != 'Perbaikan') {
  //       alert(globalScaffoldKey.currentContext!, 0, "QTY tidak boleh 0",
  //           "error");
  //     } else {
  //       EasyLoading.show();
  //       print('Create New OPNAME');
  //       var encoded = Uri.encodeFull(
  //           "${BASE_URL}api/maintenance/sr/create_opname_sr_detail_new_v3.jsp");
  //       print(encoded);
  //       Uri urlEncode = Uri.parse(encoded);
  //       print('txtfitPost.text ${txtfitPost.text}');
  //       var data = {
  //         'method': "create-detail-pr",
  //         'pbnbr': txtPrNumber.text,
  //         'id_header': id_header.toString(),
  //         'kode_katalog': selKatalog,
  //         'vhcid': txtOpnameVHCID.text,
  //         'status_apr': status_apr,
  //         'itemid': txtItemID.text,
  //         'genuineno': txtGenuineNoOpname.text,
  //         'merk': txtOpnameMerk.text,
  //         'qty': txtOpnameQty.text == null || txtOpnameQty.text == ""
  //             ? "0"
  //             : txtOpnameQty.text,
  //         'estimasi': selEstimasi.toString() + ":00",
  //         'idtype': txtTypeID.text,
  //         'partname': txtPartName.text,
  //         'item_size': txtItemSize.text,
  //         'idaccess': txtTypeAccess.text,
  //         'status_item': selStatusItem,
  //         'service_typeid': service_typeid,
  //         'pm_merk': pm_merk,
  //         'pm_vhttype': pm_vhttype,
  //         'pm_locid': pm_locid,
  //         'userid': userid.toUpperCase(),
  //         //'locid': userid.toUpperCase(),
  //         'company': 'AN'
  //       };
  //       print(data); //DEMO
  //       final response = await http.post(
  //         urlEncode,
  //         body: data,
  //         headers: {
  //           "Content-Type": "application/x-www-form-urlencoded",
  //         },
  //         encoding: Encoding.getByName('utf-8'),
  //       );
  //       //print(response.body);
  //
  //       setState(() {
  //         if (response.statusCode == 200) {
  //           status_code = json.decode(response.body)["status_code"];
  //           message = json.decode(response.body)["message"];
  //           print(message);
  //           if (status_code == 200) {
  //             if (EasyLoading.isShow) {
  //               EasyLoading.dismiss();
  //             }
  //             showDialog(
  //               context: globalScaffoldKey.currentContext!,
  //               builder: (context) => new AlertDialog(
  //                 title: new Text('Information'),
  //                 content: new Text("$message"),
  //                 actions: <Widget>[
  //                   new ElevatedButton.icon(
  //                     icon: Icon(
  //                       Icons.info,
  //                       color: Colors.white,
  //                       size: 24.0,
  //                     ),
  //                     label: pmBtnLabel("Ok"),
  //                     onPressed: () {
  //                       Navigator.of(context, rootNavigator: true).pop();
  //                       resetTeksFinishOpnameDetail();
  //                     },
  //                     style: ElevatedButton.styleFrom(
  //                         elevation: 0.0,
  //                         backgroundColor: primaryOrange,
  //                         padding:
  //                             EdgeInsets.symmetric(horizontal: 5, vertical: 0),
  //                         textStyle: TextStyle(
  //                             fontSize: 12, fontWeight: FontWeight.bold)),
  //                   ),
  //                 ],
  //               ),
  //             );
  //           } else {
  //             if (EasyLoading.isShow) {
  //               EasyLoading.dismiss();
  //             }
  //             alert(
  //                 globalScaffoldKey.currentContext!, 0, "${message}", "error");
  //           }
  //         } else {
  //           if (EasyLoading.isShow) {
  //             EasyLoading.dismiss();
  //           }
  //           alert(globalScaffoldKey.currentContext!, 0,
  //               "${response.statusCode}", "error");
  //         }
  //       });
  //     }
  //   } catch (e) {
  //     if (EasyLoading.isShow) {
  //       EasyLoading.dismiss();
  //     }
  //     alert(globalScaffoldKey.currentContext!, 0, "Client, ${e}", "error");
  //     print(e.toString());
  //   }
  // }

  void DeleteOpnameSrDetail(int id_header, int id_detail, String vhcid) async {
    try {
      if (id_header <= 0) {
        alert(globalScaffoldKey.currentContext!, 0, "ID tidak boleh kosong",
            "error");
      } else if (id_detail <= 0) {
        alert(globalScaffoldKey.currentContext!, 0,
            "ID Detail tidak boleh kosong", "error");
      } else {
        EasyLoading.show();
        print('Create New OPNAME');
        var encoded = Uri.encodeFull(
            "${BASE_URL}api/maintenance/sr/delete_opname_sr_detail.jsp");
        print(encoded);
        Uri urlEncode = Uri.parse(encoded);
        var data = {
          'method': "delete-opname-detail-foreman",
          'id_header': id_header.toString(),
          'id': id_detail.toString(),
          'vhcid': vhcid,
          'userid': userid.toUpperCase(),
          'company': 'AN'
        };
        print(data); //DEMO
        final response = await http.post(
          urlEncode,
          body: data,
          headers: {
            "Content-Type": "application/x-www-form-urlencoded",
          },
          encoding: Encoding.getByName('utf-8'),
        );
        print(response.body);

        setState(() {
          if (response.statusCode == 200) {
            status_code = json.decode(response.body)["status_code"];
            message = json.decode(response.body)["message"];
            //print(response);
            if (status_code == 200) {
              if (EasyLoading.isShow) {
                EasyLoading.dismiss();
                //var a = json.decode(response.body)["id_header"];
                id_header = int.parse(id_header.toString());
                METHOD_DETAIL = 'OPNAME';
                alert(
                    globalScaffoldKey.currentContext!, 3, "${message}", "info");
              }
            } else {
              if (EasyLoading.isShow) {
                EasyLoading.dismiss();
              }
              alert(globalScaffoldKey.currentContext!, 3, "${message}", "info");
            }
          } else {
            if (EasyLoading.isShow) {
              EasyLoading.dismiss();
            }
            alert(globalScaffoldKey.currentContext!, 0,
                "${response.statusCode}", "error");
          }
        });
      }
    } catch (e) {
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
      alert(globalScaffoldKey.currentContext!, 0, "Client, ${e}", "error");
      print(e.toString());
    }
  }

  void createOpnameDetail() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      userid = prefs.getString("username") ?? "";
      if (txtOpnameVHCID.text == null || txtOpnameVHCID.text == "") {
        alert(globalScaffoldKey.currentContext!, 0,
            "VEHICLE ID tidak boleh kosong", "error");
      } else if (txtOpnameQty.text == null || txtOpnameQty.text == "") {
        alert(globalScaffoldKey.currentContext!, 0, "QTY tidak boleh kosong",
            "error");
      } else {
        EasyLoading.show();
        var itemid = txtItemID.text;
        var partname = txtPartName.text;
        var item_size = txtItemSize.text;
        var idtype = txtTypeID.text;
        var idaccess = txtTypeAccess.text;
        var genuino = txtGenuineNoOpname.text;
        var merk = txtOpnameMerk.text;
        var notes = ""; //txtSRNumber.text;
        var nomor_sr = txtOpnameWONUMBER.text;
        var qty_op_request = txtOpnameQty.text;
        print('Create New OPNAME');
        final bool isQtyZero = (selectedItemQuantity == 0) ||
            ((double.tryParse(txtOpnameQty.text) ?? 0) == 0);
        var encoded = Uri.encodeFull(
            "${BASE_URL}api/maintenance/sr/create_opname_sr_detail_new_v3.jsp");
        print(encoded);
        Uri urlEncode = Uri.parse(encoded);
        print('txtfitPost.text ${txtfitPost.text}');
        var data = {
          'method': "create-detail",
          'id_header': id_header.toString(),
          'kode_katalog': selKatalog,
          'vhcid': txtOpnameVHCID.text,
          'status_apr': status_apr,
          'itemid': txtItemID.text,
          'genuineno': txtGenuineNoOpname.text,
          'merk': txtOpnameMerk.text,
          'qty': txtOpnameQty.text == null || txtOpnameQty.text == ""
              ? "0"
              : txtOpnameQty.text,
          'estimasi': selEstimasi.toString() + ":00",
          'idtype': txtTypeID.text,
          'partname': txtPartName.text,
          'item_size': txtItemSize.text,
          'idaccess': txtTypeAccess.text,
          'status_item': selStatusItem,
          'service_typeid': service_typeid,
          'pm_merk': pm_merk,
          'pm_vhttype': pm_vhttype,
          'pm_locid': pm_locid,
          'userid': userid.toUpperCase(),
          'company': 'AN'
        };
        print(data); //DEMO
        //return;
        final response = await http.post(
          urlEncode,
          body: data,
          headers: {
            "Content-Type": "application/x-www-form-urlencoded",
          },
          encoding: Encoding.getByName('utf-8'),
        );
        print("isQtyZero");
        print(isQtyZero);
        print(response.statusCode);

        setState(() {
          if (response.statusCode == 200) {
            status_code = json.decode(response.body)["status_code"];
            message = json.decode(response.body)["message"]; //
            print("message craete");
            print(message);
            if (status_code == 200) {
              if (EasyLoading.isShow) {
                EasyLoading.dismiss();
              }
              showDialog(
                context: globalScaffoldKey.currentContext!,
                builder: (context) => pmAlertDialog(
                  title: 'Information',
                  content: Text("$message"),
                  actions: <Widget>[
                    new ElevatedButton.icon(
                      icon: Icon(
                        Icons.info,
                        color: Colors.white,
                        size: 24.0,
                      ),
                      label: pmBtnLabel("Ok"),
                      onPressed: () {
                        Navigator.of(context, rootNavigator: true).pop();
                        if (isQtyZero && selectedItemQuantity == 0) {
                          print('Create PR');
                          CreatePurchaseRequest(
                              selectedItemQuantity.toString(),
                              qty_op_request,
                              itemid,
                              partname,
                              item_size,
                              idtype,
                              idaccess,
                              genuino,
                              merk,
                              notes,
                              nomor_sr);
                        } else {
                          print('NOT Create PR');
                        }
                        resetTeksFinishOpnameDetail();
                        selectedItemQuantity = -1;
                      },
                      style: ElevatedButton.styleFrom(
                          elevation: 0.0,
                          backgroundColor: primaryOrange,
                          padding:
                              EdgeInsets.symmetric(horizontal: 5, vertical: 0),
                          textStyle: TextStyle(
                              fontSize: 12, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              );
            } else {
              if (EasyLoading.isShow) {
                EasyLoading.dismiss();
              }
              alert(
                  globalScaffoldKey.currentContext!, 0, "${message}", "error");
            }
          } else {
            if (EasyLoading.isShow) {
              EasyLoading.dismiss();
            }
            alert(globalScaffoldKey.currentContext!, 0,
                "${response.statusCode}", "error");
          }
        });
      }
    } catch (e) {
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
      alert(globalScaffoldKey.currentContext!, 0, "Client, ${e}", "error");
      print(e.toString());
    }
  }

  void createOpnameDetailProses() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      userid = prefs.getString("username") ?? "";
      if (fnWONUMBER == "") {
        alert(globalScaffoldKey.currentContext!, 0,
            "WO NUMBER tidak boleh kosong", "error");
      } else if (txtOpnameVHCID.text == null || txtOpnameVHCID.text == "") {
        alert(globalScaffoldKey.currentContext!, 0,
            "VEHICLE ID tidak boleh kosong", "error");
      } else if (selEstimasi == null || selEstimasi == "") {
        alert(globalScaffoldKey.currentContext!, 0,
            "Estimasi tidak boleh kosong", "error");
      } else if (txtOpnameQty.text == null || txtOpnameQty.text == "") {
        alert(globalScaffoldKey.currentContext!, 0, "QTY tidak boleh kosong",
            "error");
      } else if (double.parse(txtOpnameQty.text) <= 0) {
        alert(
            globalScaffoldKey.currentContext!, 0, "QTY tidak boleh 0", "error");
      } else {
        EasyLoading.show();
        print('Create New OPNAME');
        var encoded = Uri.encodeFull(
            "${BASE_URL}api/maintenance/sr/approve_opname_sr_stock_pr.jsp");
        print(encoded);
        Uri urlEncode = Uri.parse(encoded);
        var data = {
          'method': "create-detail-proses_qc",
          'wonumber_detail': fnWONUMBER.toString(),
          'kode_katalog': selKatalog,
          'vhcid': txtOpnameVHCID.text,
          'itemid': txtItemID.text,
          'genuineno': txtGenuineNoOpname.text,
          'merk': txtOpnameMerk.text,
          'qty': txtOpnameQty.text == null || txtOpnameQty.text == ""
              ? "0"
              : txtOpnameQty.text,
          'estimasi': selEstimasi.toString() + ":00",
          'idtype': txtTypeID.text,
          'partname': txtPartName.text,
          'item_size': txtItemSize.text,
          'idaccess': txtTypeAccess.text,
          'status_item': selStatusItem,
          'userid': userid.toUpperCase(),
          'company': 'AN'
        };
        //print(data); //DEMO
        final response = await http.post(
          urlEncode,
          body: data,
          headers: {
            "Content-Type": "application/x-www-form-urlencoded",
          },
          encoding: Encoding.getByName('utf-8'),
        );
        //print(response.body);

        setState(() {
          if (response.statusCode == 200) {
            status_code = json.decode(response.body)["status_code"];
            message = json.decode(response.body)["message"];
            //print(response);
            if (status_code == 200) {
              if (EasyLoading.isShow) {
                EasyLoading.dismiss();
              }
              showDialog(
                context: globalScaffoldKey.currentContext!,
                builder: (context) => pmAlertDialog(
                  title: 'Information',
                  content: Text("$message"),
                  actions: <Widget>[
                    new ElevatedButton.icon(
                      icon: Icon(
                        Icons.info,
                        color: Colors.white,
                        size: 24.0,
                      ),
                      label: pmBtnLabel("Ok"),
                      onPressed: () {
                        Navigator.of(context, rootNavigator: true).pop();
                        resetTeksFinishOpname();
                      },
                      style: ElevatedButton.styleFrom(
                          elevation: 0.0,
                          backgroundColor: primaryOrange,
                          padding:
                              EdgeInsets.symmetric(horizontal: 5, vertical: 0),
                          textStyle: TextStyle(
                              fontSize: 12, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              );
            } else {
              if (EasyLoading.isShow) {
                EasyLoading.dismiss();
              }
              alert(
                  globalScaffoldKey.currentContext!, 0, "${message}", "error");
            }
          } else {
            if (EasyLoading.isShow) {
              EasyLoading.dismiss();
            }
            String errorMessage = "Gagal menyimpan detail dan PR";
            try {
              final body = json.decode(response.body);
              if (body is Map && body['message'] != null) {
                errorMessage = body['message'].toString();
              }
            } catch (_) {}
            alert(globalScaffoldKey.currentContext!, 0,
                errorMessage, "error");
          }
        });
      }
    } catch (e) {
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
      alert(globalScaffoldKey.currentContext!, 0, "Client, ${e}", "error");
      print(e.toString());
    }
  }

  void createOpnameDetailQC() async {
    print('create detail opname 1');
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      if (fnWONUMBER == "") {
        alert(globalScaffoldKey.currentContext!, 0,
            "WO NUMBER tidak boleh kosong", "error");
      } else if (txtOpnameVHCID.text == null || txtOpnameVHCID.text == "") {
        alert(globalScaffoldKey.currentContext!, 0,
            "VEHICLE ID tidak boleh kosong", "error");
      } else if (selEstimasi == null || selEstimasi == "") {
        alert(globalScaffoldKey.currentContext!, 0,
            "Estimasi tidak boleh kosong", "error");
      } else if (txtOpnameQty.text == null || txtOpnameQty.text == "") {
        alert(globalScaffoldKey.currentContext!, 0, "QTY tidak boleh kosong",
            "error");
      } else if (double.parse(txtOpnameQty.text) <= 0) {
        alert(
            globalScaffoldKey.currentContext!, 0, "QTY tidak boleh 0", "error");
      } else {
        EasyLoading.show();
        print('Create New OPNAME');
        var encoded = Uri.encodeFull(
            "${BASE_URL}api/maintenance/sr/create_opname_sr_detail_dialog.jsp");
        print(encoded);
        Uri urlEncode = Uri.parse(encoded);
        var data = {
          'method': "create-detail-proses_qc",
          'wonumber_detail': fnWONUMBER.toString(),
          'kode_katalog': selKatalog,
          'vhcid': txtOpnameVHCID.text,
          'itemid': txtItemID.text,
          'genuineno': txtGenuineNoOpname.text,
          'merk': txtOpnameMerk.text,
          'qty': txtOpnameQty.text == null || txtOpnameQty.text == ""
              ? "0"
              : txtOpnameQty.text,
          'estimasi': selEstimasi.toString() + ":00",
          'idtype': txtTypeID.text,
          'partname': txtPartName.text,
          'item_size': txtItemSize.text,
          'idaccess': txtTypeAccess.text,
          'status_item': selStatusItem,
          'userid': userid.toUpperCase(),
          'company': 'AN'
        };
        //print(data); //DEMO
        final response = await http.post(
          urlEncode,
          body: data,
          headers: {
            "Content-Type": "application/x-www-form-urlencoded",
          },
          encoding: Encoding.getByName('utf-8'),
        );
        print(response.body);

        setState(() {
          if (response.statusCode == 200) {
            status_code = json.decode(response.body)["status_code"];
            message = json.decode(response.body)["message"];
            //print(response);
            if (status_code == 200) {
              if (EasyLoading.isShow) {
                EasyLoading.dismiss();
              }
              showDialog(
                context: globalScaffoldKey.currentContext!,
                builder: (context) => pmAlertDialog(
                  title: 'Information',
                  content: Text("$message"),
                  actions: <Widget>[
                    new ElevatedButton.icon(
                      icon: Icon(
                        Icons.info,
                        color: Colors.white,
                        size: 24.0,
                      ),
                      label: pmBtnLabel("Ok"),
                      onPressed: () {
                        Navigator.of(context, rootNavigator: true).pop();
                        resetTeksFinishOpname();
                      },
                      style: ElevatedButton.styleFrom(
                          elevation: 0.0,
                          backgroundColor: primaryOrange,
                          padding:
                              EdgeInsets.symmetric(horizontal: 5, vertical: 0),
                          textStyle: TextStyle(
                              fontSize: 12, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              );
            } else {
              if (EasyLoading.isShow) {
                EasyLoading.dismiss();
              }
              alert(
                  globalScaffoldKey.currentContext!, 0, "${message}", "error");
            }
          } else {
            if (EasyLoading.isShow) {
              EasyLoading.dismiss();
            }
            alert(globalScaffoldKey.currentContext!, 0,
                "${response.statusCode}", "error");
          }
        });
      }
    } catch (e) {
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
      alert(globalScaffoldKey.currentContext!, 0, "Client, ${e}", "error");
      print(e.toString());
    }
  }

  Future DeleteTyreFit(bool isload, String wonumber, String id) async {
    try {
      EasyLoading.show();

      var urlData =
          "${BASE_URL}api/maintenance/sr/create_delete_tyre_fit.jsp?method=delete-item-fitpost-v1&wonumber=${wonumber}&id=${id}";
      var encoded = Uri.encodeFull(urlData);
      print(urlData);
      Uri myUri = Uri.parse(encoded);
      var response =
          await http.get(myUri, headers: {"Accept": "application/json"});
      if (response.statusCode == 200) {
        if (json.decode(response.body)["status_code"] == 200) {
          if (EasyLoading.isShow) {
            EasyLoading.dismiss();
          }
          await showDialog(
            context: globalScaffoldKey.currentContext!,
            builder: (context) => new AlertDialog(
              title: new Text('Success'),
              content: new Text(json.decode(response.body)["message"]),
              actions: <Widget>[
                new TextButton(
                  onPressed: () async {
                    Navigator.of(context).pop(true);
                  },
                  child: new Text('Ok'),
                ),
              ],
            ),
          );
          await Future.delayed(Duration(milliseconds: 1));
          await getListTyreFit(true, wonumber);
        } else {
          print(json.decode(response.body)["status_code"]);
          await Future.delayed(Duration(milliseconds: 1));
          await showDialog(
            context: globalScaffoldKey.currentContext!,
            builder: (context) => new AlertDialog(
              title: new Text('Alert'),
              content: new Text(json.decode(response.body)["message"]),
              actions: <Widget>[
                new TextButton(
                  onPressed: () async {
                    Navigator.of(context).pop(true);
                  },
                  child: new Text('Ok'),
                ),
              ],
            ),
          );
        }
      } else {
        alert(globalScaffoldKey.currentContext!, 0,
            "Gagal load data list tyre fit", "error");
      }
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
    } catch (e) {
      alert(globalScaffoldKey.currentContext!, 0, "Client, Load data ban",
          "error");
      print(e.toString());
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
    }
  }

  Future DeleteViewProses(bool isload, String wonumber, String id) async {
    try {
      EasyLoading.show();
      SharedPreferences prefs = await SharedPreferences.getInstance();
      var urlData =
          "${BASE_URL}api/maintenance/sr/create_delete_tyre_fit.jsp?method=delete-item-view-proses-v1&wonumber=${wonumber}&id=${id}&userid=${userid.toUpperCase()}";
      var encoded = Uri.encodeFull(urlData);
      print(urlData);
      Uri myUri = Uri.parse(encoded);
      var response =
          await http.get(myUri, headers: {"Accept": "application/json"});
      if (response.statusCode == 200) {
        if (json.decode(response.body)["status_code"] == 200) {
          if (EasyLoading.isShow) {
            EasyLoading.dismiss();
          }
          await showDialog(
            context: globalScaffoldKey.currentContext!,
            builder: (context) => new AlertDialog(
              title: new Text('Success'),
              content: new Text(json.decode(response.body)["message"]),
              actions: <Widget>[
                new TextButton(
                  onPressed: () async {
                    Navigator.of(context).pop(true);
                  },
                  child: new Text('Ok'),
                ),
              ],
            ),
          );
          await Future.delayed(Duration(milliseconds: 1));
          await getListViewProses(true, wonumber);
        } else {
          print(json.decode(response.body)["status_code"]);
          await Future.delayed(Duration(milliseconds: 1));
          await showDialog(
            context: globalScaffoldKey.currentContext!,
            builder: (context) => new AlertDialog(
              title: new Text('Alert'),
              content: new Text(json.decode(response.body)["message"]),
              actions: <Widget>[
                new TextButton(
                  onPressed: () async {
                    Navigator.of(context).pop(true);
                  },
                  child: new Text('Ok'),
                ),
              ],
            ),
          );
        }
      } else {
        alert(globalScaffoldKey.currentContext!, 0, "Gagal load data list",
            "error");
      }
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
    } catch (e) {
      alert(globalScaffoldKey.currentContext!, 0, "Client, Load data ban",
          "error");
      print(e.toString());
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
    }
  }

  Future DeleteViewQC(bool isload, String wonumber, String id) async {
    try {
      EasyLoading.show();
      SharedPreferences prefs = await SharedPreferences.getInstance();
      var urlData =
          "${BASE_URL}api/maintenance/sr/create_delete_tyre_fit.jsp?method=delete-item-view-proses-v1&wonumber=${wonumber}&id=${id}&userid=${userid.toUpperCase()}";
      var encoded = Uri.encodeFull(urlData);
      print(urlData);
      Uri myUri = Uri.parse(encoded);
      var response =
          await http.get(myUri, headers: {"Accept": "application/json"});
      if (response.statusCode == 200) {
        if (json.decode(response.body)["status_code"] == 200) {
          if (EasyLoading.isShow) {
            EasyLoading.dismiss();
          }
          await showDialog(
            context: globalScaffoldKey.currentContext!,
            builder: (context) => new AlertDialog(
              title: new Text('Success'),
              content: new Text(json.decode(response.body)["message"]),
              actions: <Widget>[
                new TextButton(
                  onPressed: () async {
                    Navigator.of(context).pop(true);
                  },
                  child: new Text('Ok'),
                ),
              ],
            ),
          );
          await Future.delayed(Duration(milliseconds: 1));
          await getListViewQC(true, wonumber);
        } else {
          print(json.decode(response.body)["status_code"]);
          await Future.delayed(Duration(milliseconds: 1));
          await showDialog(
            context: globalScaffoldKey.currentContext!,
            builder: (context) => new AlertDialog(
              title: new Text('Alert'),
              content: new Text(json.decode(response.body)["message"]),
              actions: <Widget>[
                new TextButton(
                  onPressed: () async {
                    Navigator.of(context).pop(true);
                  },
                  child: new Text('Ok'),
                ),
              ],
            ),
          );
        }
      } else {
        alert(globalScaffoldKey.currentContext!, 0, "Gagal load data list",
            "error");
      }
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
    } catch (e) {
      alert(globalScaffoldKey.currentContext!, 0, "Client, Load data ban",
          "error");
      print(e.toString());
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
    }
  }

  Future DeleteTyreFitQC(bool isload, String wonumber, String id) async {
    try {
      EasyLoading.show();

      var urlData =
          "${BASE_URL}api/maintenance/sr/create_delete_tyre_fit.jsp?method=delete-item-fitpost-v1&wonumber=${wonumber}&id=${id}";
      var encoded = Uri.encodeFull(urlData);
      print(urlData);
      Uri myUri = Uri.parse(encoded);
      var response =
          await http.get(myUri, headers: {"Accept": "application/json"});
      if (response.statusCode == 200) {
        if (json.decode(response.body)["status_code"] == 200) {
          if (EasyLoading.isShow) {
            EasyLoading.dismiss();
          }
          await showDialog(
            context: globalScaffoldKey.currentContext!,
            builder: (context) => new AlertDialog(
              title: new Text('Success'),
              content: new Text(json.decode(response.body)["message"]),
              actions: <Widget>[
                new TextButton(
                  onPressed: () async {
                    Navigator.of(context).pop(true);
                  },
                  child: new Text('Ok'),
                ),
              ],
            ),
          );
          await Future.delayed(Duration(milliseconds: 1));
          await getListTyreFit(true, wonumber);
        } else {
          print(json.decode(response.body)["status_code"]);
          await Future.delayed(Duration(milliseconds: 1));
          await showDialog(
            context: globalScaffoldKey.currentContext!,
            builder: (context) => new AlertDialog(
              title: new Text('Alert'),
              content: new Text(json.decode(response.body)["message"]),
              actions: <Widget>[
                new TextButton(
                  onPressed: () async {
                    Navigator.of(context).pop(true);
                  },
                  child: new Text('Ok'),
                ),
              ],
            ),
          );
        }
      } else {
        alert(globalScaffoldKey.currentContext!, 0,
            "Gagal load data list tyre fit", "error");
      }
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
    } catch (e) {
      alert(globalScaffoldKey.currentContext!, 0, "Client, Load data ban",
          "error");
      print(e.toString());
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
    }
  }

  Future ApproveOpnameDetail(bool isload, String vehicle_id, String id) async {
    try {
      EasyLoading.show();
      var estimasi = selEstimasi.toString() + ":00";
      final prefs = await SharedPreferences.getInstance();
      final myUri = Uri.parse(
          "${BASE_URL}api/maintenance/sr/approve_opname_sr_stock_pr.jsp");
      final response = await http.post(myUri, headers: {
        "Accept": "application/json",
      }, body: {
        "method": "approve-detail",
        "vhcid": vehicle_id,
        "id_header": id,
        "estimasi": estimasi,
        "userid": prefs.getString("username") ?? "",
      });
      if (response.statusCode == 200) {
        if (json.decode(response.body)["status_code"] == 200) {
          pr_number = json.decode(response.body)["pbnbr"]?.toString() ?? "";
          txtPrNumber.text = pr_number;
          if (EasyLoading.isShow) {
            EasyLoading.dismiss();
          }
          await showDialog(
            context: globalScaffoldKey.currentContext!,
            builder: (context) => new AlertDialog(
              title: new Text('Success'),
              content: new Text(json.decode(response.body)["message"]),
              actions: <Widget>[
                new TextButton(
                  onPressed: () async {
                    Navigator.of(context).pop(true);
                  },
                  child: new Text('Ok'),
                ),
              ],
            ),
          );
          await Future.delayed(Duration(milliseconds: 1));
          await getListDataOpnameDetail(true, id_header.toString(), vehicle_id);
        } else {
          print(json.decode(response.body)["status_code"]);
          await Future.delayed(Duration(milliseconds: 1));
          await showDialog(
            context: globalScaffoldKey.currentContext!,
            builder: (context) => new AlertDialog(
              title: new Text('Alert'),
              content: new Text(json.decode(response.body)["message"]),
              actions: <Widget>[
                new TextButton(
                  onPressed: () async {
                    Navigator.of(context).pop(true);
                  },
                  child: new Text('Ok'),
                ),
              ],
            ),
          );
        }
      } else {
        String message = "Gagal approve opname dan membuat PR";
        try {
          final body = json.decode(response.body);
          if (body is Map && body["message"] != null) {
            message = body["message"].toString();
          }
        } catch (_) {}
        alert(globalScaffoldKey.currentContext!, 0,
            message, "error");
      }
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
    } catch (e) {
      alert(globalScaffoldKey.currentContext!, 0,
          "Gagal approve opname dan membuat PR", "error");
      print(e.toString());
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
    }
  }

  Future CreateStartStop(bool isload, String mechanic_id, String notes,
      String event_name, String wonumber, String srnumber) async {
    try {
      EasyLoading.show();
      //var mcid = '';
      // if (mechanicID == 'MechanicID 1') {
      //   mcid = '1';
      // }
      // if (mechanicID == 'MechanicID 2') {
      //   mcid = '2';
      // }
      var urlData =
          "${BASE_URL}api/maintenance/sr/create_or_update.jsp?method=create-start-stop-v2&wonumber=${wonumber}&srnumber=${srnumber}&event_name=${event_name}&mechanic_id=${mechanic_id}&notes=${notes}&mcid=${mechanicID}&userid=${userid.toUpperCase()}";
      var encoded = Uri.encodeFull(urlData);
      print(urlData);
      Uri myUri = Uri.parse(encoded);
      var response =
          await http.get(myUri, headers: {"Accept": "application/json"});
      if (response.statusCode == 200) {
        if (json.decode(response.body)["status_code"] == 200) {
          if (EasyLoading.isShow) {
            EasyLoading.dismiss();
          }
          if (event_name == 'start') {
            setState(() {
              txtWorkedByIdStart.text = '';
              txtWorkedByStart.text = '';
              txtNotesStart.text = '';
            });
          }

          if (event_name == 'stop') {
            setState(() {
              txtWorkedByIdStop.text = '';
              txtWorkedByStop.text = '';
              txtNotesStop.text = '';
            });
          }
          await showDialog(
            context: globalScaffoldKey.currentContext!,
            builder: (context) => new AlertDialog(
              title: new Text('Success'),
              content: new Text(json.decode(response.body)["message"]),
              actions: <Widget>[
                new TextButton(
                  onPressed: () async {
                    Navigator.of(context).pop(true);
                  },
                  child: new Text('Ok'),
                ),
              ],
            ),
          );
        } else {
          print(json.decode(response.body)["status_code"]);
          await Future.delayed(Duration(milliseconds: 1));
          await showDialog(
            context: globalScaffoldKey.currentContext!,
            builder: (context) => new AlertDialog(
              title: new Text('Alert'),
              content: new Text(json.decode(response.body)["message"]),
              actions: <Widget>[
                new TextButton(
                  onPressed: () async {
                    Navigator.of(context).pop(true);
                  },
                  child: new Text('Ok'),
                ),
              ],
            ),
          );
        }
      } else {
        alert(globalScaffoldKey.currentContext!, 0, "Gagal create start/ stop",
            "error");
      }
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
    } catch (e) {
      alert(globalScaffoldKey.currentContext!, 0, "Client, create start/ stop",
          "error");
      print(e.toString());
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
    }
  }

  Future DeleteOpnameDetail(
      bool isload, String vehicle_id, String id, String itemid) async {
    try {
      EasyLoading.show();
      var nomor_sr = txtOpnameWONUMBER.text;
      //"${BASE_URL}api/maintenance/sr/delete_opname_sr_detail.jsp?method=delete-detail&vhcid=${vehicle_id}&id=${id}&userid=${userid.toUpperCase()}";
      var urlData =
          "${BASE_URL}api/maintenance/sr/delete_opname_sr_detail.jsp?method=delete-detail&vhcid=${vehicle_id}&id_header=${id_header}&id=${id}&userid=${userid.toUpperCase()}&itemid=${itemid}&nomor_sr=${nomor_sr}";
      var encoded = Uri.encodeFull(urlData);
      print(urlData);
      Uri myUri = Uri.parse(encoded);
      var response =
          await http.get(myUri, headers: {"Accept": "application/json"});
      //var isTest =true;
      if (response.statusCode == 200) {
        if (json.decode(response.body)["status_code"] == 200) {
          if (EasyLoading.isShow) {
            EasyLoading.dismiss();
          }
          await showDialog(
            context: globalScaffoldKey.currentContext!,
            builder: (context) => new AlertDialog(
              title: new Text('Success'),
              content: new Text(json.decode(response.body)["message"]),
              actions: <Widget>[
                new TextButton(
                  onPressed: () async {
                    Navigator.of(context).pop(true);
                    if (EasyLoading.isShow) {
                      EasyLoading.dismiss();
                    }
                  },
                  child: new Text('Ok'),
                ),
              ],
            ),
          );
          await Future.delayed(Duration(milliseconds: 1));
          await getListDataOpnameDetail(true, id_header.toString(), vehicle_id);
        } else {
          print(json.decode(response.body)["status_code"]);
          if (EasyLoading.isShow) {
            EasyLoading.dismiss();
          }
          await Future.delayed(Duration(milliseconds: 1));
          await showDialog(
            context: globalScaffoldKey.currentContext!,
            builder: (context) => new AlertDialog(
              title: new Text('Alert'),
              content: new Text(json.decode(response.body)["message"]),
              actions: <Widget>[
                new TextButton(
                  onPressed: () async {
                    Navigator.of(context).pop(true);
                  },
                  child: new Text('Ok'),
                ),
              ],
            ),
          );
        }
      } else {
        alert(globalScaffoldKey.currentContext!, 0,
            "Gagal load data list detail opname", "error");
      }
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
    } catch (e) {
      alert(globalScaffoldKey.currentContext!, 0,
          "Client, Load data detail opname", "error");
      print(e.toString());
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
    }
  }

  Future getListTyreFit(bool isload, String wonumber) async {
    try {
      EasyLoading.show();

      var urlData =
          "${BASE_URL}api/maintenance/sr/refferencce_mcn.jsp?method=list-tyre-fit-by-wo&wonumber=${wonumber}";
      var encoded = Uri.encodeFull(urlData);
      print(urlData);
      Uri myUri = Uri.parse(encoded);
      var response =
          await http.get(myUri, headers: {"Accept": "application/json"});
      if (response.statusCode == 200) {
        //print(jsonDecode(response.body));
        setState(() {
          dataListTyreFit = (jsonDecode(response.body) as List)
              .map((dynamic e) => e as Map<String, dynamic>)
              .toList();
        });
      } else {
        alert(globalScaffoldKey.currentContext!, 0,
            "Gagal load data list tyre fit", "error");
      }
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
    } catch (e) {
      alert(globalScaffoldKey.currentContext!, 0, "Client, Load data ban",
          "error");
      print(e.toString());
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
    }
  }

  Future getListViewProses(bool isload, String wonumber) async {
    try {
      EasyLoading.show();

      var urlData =
          "${BASE_URL}api/maintenance/sr/refferencce_mcn.jsp?method=list-view-proses-by-wo&wonumber=${wonumber}";
      var encoded = Uri.encodeFull(urlData);
      print(urlData);
      Uri myUri = Uri.parse(encoded);
      var response =
          await http.get(myUri, headers: {"Accept": "application/json"});
      if (response.statusCode == 200) {
        //print(jsonDecode(response.body));
        setState(() {
          dataListTyreFit = (jsonDecode(response.body) as List)
              .map((dynamic e) => e as Map<String, dynamic>)
              .toList();
        });
      } else {
        alert(globalScaffoldKey.currentContext!, 0,
            "Gagal load data list tyre fit", "error");
      }
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
    } catch (e) {
      alert(globalScaffoldKey.currentContext!, 0, "Client, Load data ban",
          "error");
      print(e.toString());
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
    }
  }

  Future getListViewQC(bool isload, String wonumber) async {
    try {
      EasyLoading.show();

      var urlData =
          "${BASE_URL}api/maintenance/sr/refferencce_mcn.jsp?method=list-view-qc-by-wo&wonumber=${wonumber}";
      var encoded = Uri.encodeFull(urlData);
      print(urlData);
      Uri myUri = Uri.parse(encoded);
      var response =
          await http.get(myUri, headers: {"Accept": "application/json"});
      if (response.statusCode == 200) {
        //print(jsonDecode(response.body));
        setState(() {
          dataListTyreFitQC = (jsonDecode(response.body) as List)
              .map((dynamic e) => e as Map<String, dynamic>)
              .toList();
        });
      } else {
        alert(globalScaffoldKey.currentContext!, 0,
            "Gagal load data list tyre fit", "error");
      }
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
    } catch (e) {
      alert(globalScaffoldKey.currentContext!, 0, "Client, Load data ban",
          "error");
      print(e.toString());
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
    }
  }

  Future getListTyreFitQC(bool isload, String wonumber) async {
    try {
      EasyLoading.show();

      var urlData =
          "${BASE_URL}api/maintenance/sr/refferencce_mcn.jsp?method=list-tyre-fit-by-wo-qc&wonumber=${wonumber}";
      var encoded = Uri.encodeFull(urlData);
      print(urlData);
      Uri myUri = Uri.parse(encoded);
      var response =
          await http.get(myUri, headers: {"Accept": "application/json"});
      if (response.statusCode == 200) {
        //print(jsonDecode(response.body));
        setState(() {
          dataListTyreFitQC = (jsonDecode(response.body) as List)
              .map((dynamic e) => e as Map<String, dynamic>)
              .toList();
        });
      } else {
        alert(globalScaffoldKey.currentContext!, 0,
            "Gagal load data list tyre fit", "error");
      }
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
    } catch (e) {
      alert(globalScaffoldKey.currentContext!, 0, "Client, Load data ban",
          "error");
      print(e.toString());
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
    }
  }

  Future getListDataOpnameDetail(
      bool isload, String id_header, String vehicle_id) async {
    try {
      EasyLoading.show();
      var urlBase = "";
      // if (METHOD_DETAIL == "PURCHASE-ORDER") {
      //   urlBase =
      //       "${BASE_URL}api/maintenance/sr/list_opname_sr_detail.jsp?method=list-purchase-order&id_header=${id_header}&vhcid=${vehicle_id}";
      // } else {
      //   urlBase =
      //       "${BASE_URL}api/maintenance/sr/list_opname_sr_detail.jsp?method=list-opname-sr-detail&id_header=${id_header}&vhcid=${vehicle_id}";
      // }
      if (txtOpnameWONUMBER.text.isNotEmpty) {
        print('list detail pr'); //
        METHOD_DETAIL = "PURCHASE-ORDER";
        urlBase =
            "${BASE_URL}api/maintenance/sr/list_opname_sr_detail.jsp?method=list-opname-sr-detail&id_header=${id_header}&vhcid=${vehicle_id}&pbnbr=${pr_number}&method_detail=${METHOD_DETAIL}&nomor_sr=${txtOpnameWONUMBER.text}";
        METHOD_DETAIL = "";
      } else {
        urlBase =
            "${BASE_URL}api/maintenance/sr/list_opname_sr_detail.jsp?method=list-opname-sr-detail&id_header=${id_header}&vhcid=${vehicle_id}&pbnbr=${pr_number}&method_detail=${METHOD_DETAIL}";
      }

      var urlData = urlBase;
      var encoded = Uri.encodeFull(urlData);
      print(urlData);
      Uri myUri = Uri.parse(encoded);
      var response =
          await http.get(myUri, headers: {"Accept": "application/json"});
      if (response.statusCode == 200) {
        //print(jsonDecode(response.body));
        setState(() {
          dataListOpnameDetail = (jsonDecode(response.body) as List)
              .map((dynamic e) => e as Map<String, dynamic>)
              .toList();
        });
      } else {
        alert(globalScaffoldKey.currentContext!, 0,
            "Gagal load data list detail opname", "error");
      }
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
    } catch (e) {
      alert(globalScaffoldKey.currentContext!, 0, "Client, Load data ban",
          "error");
      print(e.toString());
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
    }
  }

  Future getListDataSr(bool isload, String search) async {
    try {
      EasyLoading.show();
      var urlBase = "";
      // if(METHOD_DETAIL=="PURCHASE-ORDER"){
      //   urlBase = "${GlobalData.baseUrl}api/maintenance/sr/list_data_rs_opr.jsp?method=lookup-purchase-request-oprs-v1&search=" + search;
      // }else{
      //   urlBase = "${GlobalData.baseUrl}api/maintenance/sr/list_data_rs_opr.jsp?method=lookup-list-request-oprs-v1&search=" + search;
      // }

      urlBase =
          "${GlobalData.baseUrl}api/maintenance/sr/list_data_rs_opr.jsp?method=lookup-list-request-oprs-v1&search=" +
              search;
      var urlData = Uri.parse(urlBase);
      //var encoded = Uri.encodeFull(urlData);
      print(urlData);
      Uri myUri = urlData;
      var response =
          await http.get(myUri, headers: {"Accept": "application/json"});
      if (response.statusCode == 200) {
        //print(jsonDecode(response.body));
        setState(() {
          dataListSrOpname = (jsonDecode(response.body) as List)
              .map((dynamic e) => e as Map<String, dynamic>)
              .toList();
        });
      } else {
        alert(globalScaffoldKey.currentContext!, 0, "Gagal load data list sr",
            "error");
      }
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
    } catch (e) {
      alert(globalScaffoldKey.currentContext!, 0, "Client, Load data sr",
          "error");
      print(e.toString());
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
    }
  }

  Future getListDataSrForeman(bool isload, String search) async {
    try {
      EasyLoading.show();

      var urlData = Uri.parse(
          "${GlobalData.baseUrl}api/maintenance/sr/list_data_rs_opr.jsp?method=lookup-list-request-oprs-v1&search=" +
              search);
      //var encoded = Uri.encodeFull(urlData);
      print(urlData);
      Uri myUri = urlData;
      var response =
          await http.get(myUri, headers: {"Accept": "application/json"});
      if (response.statusCode == 200) {
        //print(jsonDecode(response.body));
        setState(() {
          dataListSrOpname = (jsonDecode(response.body) as List)
              .map((dynamic e) => e as Map<String, dynamic>)
              .toList();
        });
      } else {
        alert(globalScaffoldKey.currentContext!, 0, "Gagal load data list sr",
            "error");
      }
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
    } catch (e) {
      alert(globalScaffoldKey.currentContext!, 0, "Client, Load data sr",
          "error");
      print(e.toString());
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
    }
  }

  Future<List<Map<String, dynamic>>> _fetchItemList(String search,
      {int isBarcode = 0}) async {
    final method = METHOD_DETAIL == "PURCHASE-ORDER"
        ? "list-purchase-order-v1"
        : "list-items-v1";
    final url = Uri.parse(
        "${BASE_URL}api/inventory/list_item_sr_katalog_new.jsp?method=$method"
        "&warehouseid=${Uri.encodeQueryComponent('${globals.from_ware_house}')}"
        "&search=${Uri.encodeQueryComponent(search)}"
        "&katalog=${Uri.encodeQueryComponent('$selKatalog')}"
        "&is_barcode=$isBarcode"
        "&status_apr=${Uri.encodeQueryComponent('$status_apr')}"
        "&service_typeid=${Uri.encodeQueryComponent('$service_typeid')}"
        "&merk=${Uri.encodeQueryComponent('$pm_merk')}"
        "&vhttype=${Uri.encodeQueryComponent('$pm_vhttype')}"
        "&wonumber=${Uri.encodeQueryComponent('$wonumberopname')}"
        "&srnumber=${Uri.encodeQueryComponent('$srnumberopname')}");
    print("list_item_sr_katalog_new");
    print(url);
    final response =
        await http.get(url, headers: {"Accept": "application/json"});
    if (response.statusCode != 200) {
      throw Exception("Gagal load data item");
    }
    final decoded = jsonDecode(response.body);
    if (decoded is! List) {
      dataListItemSearch = [];
      return dataListItemSearch;
    }
    dataListItemSearch = decoded
        .map((dynamic e) => Map<String, dynamic>.from(e as Map))
        .toList();
    return dataListItemSearch;
  }

  Future getListDataItem(bool isload, String search, int is_barcode) async {
    try {
      EasyLoading.show();
      final list = await _fetchItemList(search, isBarcode: is_barcode);
      if (mounted) {
        setState(() {
          dataListItemSearch = list;
        });
      }
    } catch (e) {
      alert(globalScaffoldKey.currentContext!, 0, "Client, Load data item",
          "error");
      print(e.toString());
    } finally {
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
    }
  }

  Future<void> _openItemSearchDialog({String search = ''}) async {
    // Info dialog / EasyLoading overlay must finish popping first.
    await Future<void>.delayed(const Duration(milliseconds: 50));
    if (!mounted) return;
    txtSearchPartname.text = search;
    await showDialog(
      context: context,
      builder: (BuildContext context) {
        return _ItemSearchDialog(
          initialSearch: search,
          searchController: txtSearchPartname,
          onSearch: (q) => _fetchItemList(q),
          itemBuilder: (item, index) => _buildDListDetailItem(item, index),
        );
      },
    );
  }

  Future getListDataListMechanic(String wodwonumber) async {
    try {
      EasyLoading.show();
      dataListMechanicProses = [];
      var url =
          "${BASE_URL}api/maintenance/sr/list_mechanicid_detail_jobs.jsp?method=list-mechanicid-detail-proses&wodwonbr=${wodwonumber}";

      var urlData = Uri.parse(url);
      print(urlData);
      Uri myUri = urlData;
      var response =
          await http.get(myUri, headers: {"Accept": "application/json"});
      if (response.statusCode == 200) {
        //print(jsonDecode(response.body));
        setState(() {
          dataListMechanicProses = (jsonDecode(response.body) as List)
              .map((dynamic e) => e as Map<String, dynamic>)
              .toList();
        });
        if (dataListMechanicProses.length <= 0) {
          alert(globalScaffoldKey.currentContext!, 2,
              "List Detail Mechanic belum ada", "Warning");
        }
      } else {
        alert(globalScaffoldKey.currentContext!, 0,
            "Gagal load data list mechanic", "error");
      }
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
    } catch (e) {
      alert(globalScaffoldKey.currentContext!, 0, "Client, Load data mechanic",
          "error");
      print(e.toString());
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
    }
  }

  void saveRequestService(
      String methods,
      String isBanLuar,
      String fittyreid,
      String fitserialno,
      String startdate,
      String startkm,
      String tyrebrand,
      String tyrepattern,
      String tyreprice,
      String genuino) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      var driverId = txtDriverIdList.text;
      var vehicleId = txtVehicleIdList.text;
      var status = "OPEN";
      var date = txtDate.text;
      var notes = txtNotes.text;
      var km = txtKM.text;
      var _txtSrType = txtSrType.text;
      var _typeSrId = txtSrTypeId.text;
      var locid = txtCabangId.text;
      var bengkelid = txtBengkelId.text;

      var resultFitPost = selFitPostName;
      //var resultFitPost = selFitPost.join(';');
      //print(resultFitPost);
      if (is_edit_req == true && (srnumber == null || srnumber == "")) {
        //_tabController.animateTo(0);
        alert(globalScaffoldKey.currentContext!, 0,
            "SR Number tidak boleh kosong", "error");
      } else if (driverId == null || driverId == "") {
        alert(globalScaffoldKey.currentContext!, 0,
            "Driver ID tidak boleh kosong", "error");
      } else if (vehicleId == null || vehicleId == "") {
        alert(globalScaffoldKey.currentContext!, 0,
            "Vehicle ID tidak boleh kosong", "error");
      } else if (status == null || status == "") {
        alert(globalScaffoldKey.currentContext!, 0, "Status tidak boleh kosong",
            "error");
      } else if (is_edit_req == false && (locid == null || locid == "")) {
        alert(globalScaffoldKey.currentContext!, 0, "Locid tidak boleh kosong",
            "error");
      } else if (_typeSrId == null || _typeSrId == "") {
        alert(globalScaffoldKey.currentContext!, 0,
            "Service type tidak boleh kosong", "error");
      } else if (km == null || km == "") {
        alert(globalScaffoldKey.currentContext!, 0, "KM tidak boleh kosong",
            "error");
      } else if (double.parse(km) <= 0) {
        alert(globalScaffoldKey.currentContext!, 0, "KM tidak boleh 1000",
            "error");
      }
      // else if (isBanLuar == 'yes' && (fittyreid == null || fittyreid == "")) {
      //   alert(globalScaffoldKey.currentContext!, 0,
      //       "ID ITEMID tidak boleh kosong", "error");
      // } else if (isBanLuar == 'yes' &&
      //     (fitserialno == null || fitserialno == "")) {
      //   alert(globalScaffoldKey.currentContext!, 0,
      //       "Tyre Number tidak boleh kosong", "error");
      // } else if (isBanLuar == 'yes' && (startdate == null || startdate == "")) {
      //   alert(globalScaffoldKey.currentContext!, 0,
      //       "Start Date tidak boleh kosong", "error");
      // } else if (isBanLuar == 'yes' && (tyrebrand == null || tyrebrand == "")) {
      //   alert(globalScaffoldKey.currentContext!, 0, "Merk tidak boleh kosong",
      //       "error");
      // } else if (isBanLuar == 'yes' &&
      //     (tyrepattern == null || tyrepattern == "")) {
      //   alert(globalScaffoldKey.currentContext!, 0,
      //       "Item Alias tidak boleh kosong", "error");
      // }
      else if (isBanLuar == 'yes' &&
          (resultFitPost == null || resultFitPost == "")) {
        alert(globalScaffoldKey.currentContext!, 0,
            "Fit Post tidak boleh kosong", "error");
      } else {
        EasyLoading.show();
        var encoded = Uri.encodeFull(
            "${BASE_URL}api/maintenance/sr/create_or_update.jsp");
        print(encoded);
        Uri urlEncode = Uri.parse(encoded);
        //print('txtfitPost.text ${txtfitPost.text} ${is_edit_req} ${methods}');
        var method = is_edit_req == false && methods == "save"
            ? 'create-request-sr-v2'
            : 'update-request-sr-v2';
        var data = {
          'method': method,
          'srnumber': srnumber,
          'vhcid': vehicleId,
          'drvid': driverId,
          'date': date,
          'status': status,
          'locid': locid,
          'bengkelid': bengkelid,
          'userid': userid.toUpperCase(),
          'srTypeId': txtSrTypeId.text,
          'totalKM': txtKM.text,
          'notes': notes,
          'is_banluar': isBanLuar,
          'fittyreid': fittyreid,
          'fitserialno': fitserialno,
          'startdate': startdate,
          'startkm': txtKM.text, //startkm,
          'tyrebrand': tyrebrand,
          'tyrepattern': tyrepattern,
          'tyreprice': tyreprice,
          'genuino': genuino,
          'fitpost': resultFitPost,
          'company': 'AN'
        };
        print(data); //DEMO
        final response = await http.post(
          urlEncode,
          body: data,
          headers: {
            "Content-Type": "application/x-www-form-urlencoded",
          },
          encoding: Encoding.getByName('utf-8'),
        );
        //print(response.body);
        setState(() {
          if (response.statusCode == 200) {
            status_code = json.decode(response.body)["status_code"];
            message = json.decode(response.body)["message"];
            print(message);
            //print(response);
            if (status_code == 200) {
              if (EasyLoading.isShow) {
                EasyLoading.dismiss();
              }
              showDialog(
                context: globalScaffoldKey.currentContext!,
                builder: (context) => pmAlertDialog(
                  title: 'Information',
                  content: Text("$message"),
                  actions: <Widget>[
                    new ElevatedButton.icon(
                      icon: Icon(
                        Icons.info,
                        color: Colors.white,
                        size: 24.0,
                      ),
                      label: pmBtnLabel("Ok"),
                      onPressed: () {
                        Navigator.of(context, rootNavigator: true).pop();
                        resetTeks();
                      },
                      style: ElevatedButton.styleFrom(
                          elevation: 0.0,
                          backgroundColor: primaryOrange,
                          padding:
                              EdgeInsets.symmetric(horizontal: 5, vertical: 0),
                          textStyle: TextStyle(
                              fontSize: 12, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              );
            } else {
              if (EasyLoading.isShow) {
                EasyLoading.dismiss();
              }
              alert(
                  globalScaffoldKey.currentContext!, 0, "${message}", "error");
            }
          } else {
            if (EasyLoading.isShow) {
              EasyLoading.dismiss();
            }
            alert(globalScaffoldKey.currentContext!, 0,
                "${response.statusCode}", "error");
          }
        });
      }
    } catch (e) {
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
      alert(globalScaffoldKey.currentContext!, 0, "Client, ${e}", "error");
      print(e.toString());
    }
  }

  void startRequestService(
      String stSRNumber,
      String wodWONBR,
      String workedby,
      String workedby2,
      String stVHCID,
      String stDRVID,
      String totalKM,
      String wodnotes,
      String _srTypeId) async {
    try {
      if (stSRNumber == null || stSRNumber == "") {
        alert(globalScaffoldKey.currentContext!, 0,
            "SR Number tidak boleh kosong", "error");
      } else if (stVHCID == null || stVHCID == "") {
        alert(globalScaffoldKey.currentContext!, 0,
            "Vehicle ID tidak boleh kosong", "error");
      } else if (stDRVID == null || stDRVID == "") {
        alert(globalScaffoldKey.currentContext!, 0,
            "Driver ID tidak boleh kosong", "error");
      } else if (workedby == null || workedby == "") {
        alert(globalScaffoldKey.currentContext!, 0,
            "Mechanic ID tidak boleh kosong", "error");
      } else if (_srTypeId == null || _srTypeId == "") {
        alert(globalScaffoldKey.currentContext!, 0,
            "Service ID tidak boleh kosong", "error");
      } else {
        EasyLoading.show();
        var encoded = Uri.encodeFull(
            "${BASE_URL}api/maintenance/sr/create_or_update.jsp");
        print(encoded);
        Uri urlEncode = Uri.parse(encoded);
        var method = 'start-request-sr-v1';
        var data = {
          'method': method,
          'srnumber': stSRNumber,
          'wodwonumber': wodWONBR,
          'woworkedby': workedby,
          'woworkedby2': workedby2,
          'vhcid': stVHCID,
          'drvid': stDRVID,
          'totalKM': totalKM,
          'userid': userid.toUpperCase(),
          'wodnotes': wodnotes,
          'company': 'AN',
          "next": "approve",
          "srTypeId": _srTypeId,
        };
        //(data);
        final response = await http.post(
          urlEncode,
          body: data,
          headers: {
            "Content-Type": "application/x-www-form-urlencoded",
          },
          encoding: Encoding.getByName('utf-8'),
        );
        //print(response.body);
        setState(() {
          if (response.statusCode == 200) {
            status_code = json.decode(response.body)["status_code"];
            message = json.decode(response.body)["message"];
            //print(response);
            if (status_code == 200) {
              if (EasyLoading.isShow) {
                EasyLoading.dismiss();
              }
              showDialog(
                context: globalScaffoldKey.currentContext!,
                builder: (context) => pmAlertDialog(
                  title: 'Information',
                  content: Text("$message"),
                  actions: <Widget>[
                    new ElevatedButton.icon(
                      icon: Icon(
                        Icons.info,
                        color: Colors.white,
                        size: 24.0,
                      ),
                      label: pmBtnLabel("Ok"),
                      onPressed: () async {
                        Navigator.of(context, rootNavigator: true).pop();
                        resetTeks();
                        await getJSONData(true, '');
                      },
                      style: ElevatedButton.styleFrom(
                          elevation: 0.0,
                          backgroundColor: primaryOrange,
                          padding:
                              EdgeInsets.symmetric(horizontal: 5, vertical: 0),
                          textStyle: TextStyle(
                              fontSize: 12, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              );
            } else {
              if (EasyLoading.isShow) {
                EasyLoading.dismiss();
              }
              alert(
                  globalScaffoldKey.currentContext!, 0, "${message}", "error");
            }
          } else {
            if (EasyLoading.isShow) {
              EasyLoading.dismiss();
            }
            alert(globalScaffoldKey.currentContext!, 0,
                "${response.statusCode}", "error");
          }
        });
      }
    } catch (e) {
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
      alert(globalScaffoldKey.currentContext!, 0, "Client, ${e}", "error");
      print(e.toString());
    }
  }

  void startRequestServiceForeman(
      String stSRNumber,
      String wodWONBR,
      String workedby,
      String workedby2,
      String stVHCID,
      String stDRVID,
      String totalKM,
      String wodnotes,
      String _srTypeId) async {
    try {
      if (stSRNumber == null || stSRNumber == "") {
        alert(globalScaffoldKey.currentContext!, 0,
            "SR Number tidak boleh kosong", "error");
      } else if (stVHCID == null || stVHCID == "") {
        alert(globalScaffoldKey.currentContext!, 0,
            "Vehicle ID tidak boleh kosong", "error");
      } else if (stDRVID == null || stDRVID == "") {
        alert(globalScaffoldKey.currentContext!, 0,
            "Driver ID tidak boleh kosong", "error");
      } else if (workedby == null || workedby == "") {
        alert(globalScaffoldKey.currentContext!, 0,
            "Mechanic ID tidak boleh kosong", "error");
      }
      // else if (_srTypeId == null || _srTypeId == "") {
      //   alert(globalScaffoldKey.currentContext!, 0,
      //       "Service ID tidak boleh kosong", "error");
      // }
      else {
        EasyLoading.show();
        var encoded = Uri.encodeFull(
            "${BASE_URL}api/maintenance/sr/create_or_update.jsp");
        print(encoded);
        Uri urlEncode = Uri.parse(encoded);
        var method = 'start-request-sr-foreman-v1';
        var data = {
          'method': method,
          'srnumber': stSRNumber,
          'wodwonumber': wodWONBR,
          'woworkedby': workedby,
          'woworkedby2': workedby2,
          'vhcid': stVHCID,
          'drvid': stDRVID,
          'totalKM': totalKM,
          'userid': userid.toUpperCase(),
          'wodnotes': wodnotes,
          'company': 'AN',
          "next": "approve",
          "srTypeId": _srTypeId,
        };
        //print(data);
        final response = await http.post(
          urlEncode,
          body: data,
          headers: {
            "Content-Type": "application/x-www-form-urlencoded",
          },
          encoding: Encoding.getByName('utf-8'),
        );
        //print(response.body);
        setState(() {
          if (response.statusCode == 200) {
            status_code = json.decode(response.body)["status_code"];
            message = json.decode(response.body)["message"];
            //print(response);
            if (status_code == 200) {
              if (EasyLoading.isShow) {
                EasyLoading.dismiss();
              }
              showDialog(
                context: globalScaffoldKey.currentContext!,
                builder: (context) => pmAlertDialog(
                  title: 'Information',
                  content: Text("$message"),
                  actions: <Widget>[
                    new ElevatedButton.icon(
                      icon: Icon(
                        Icons.info,
                        color: Colors.white,
                        size: 24.0,
                      ),
                      label: pmBtnLabel("Ok"),
                      onPressed: () async {
                        Navigator.of(context, rootNavigator: true).pop();
                        resetTeks();
                        await getJSONData(true, '');
                      },
                      style: ElevatedButton.styleFrom(
                          elevation: 0.0,
                          backgroundColor: primaryOrange,
                          padding:
                              EdgeInsets.symmetric(horizontal: 5, vertical: 0),
                          textStyle: TextStyle(
                              fontSize: 12, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              );
            } else {
              if (EasyLoading.isShow) {
                EasyLoading.dismiss();
              }
              alert(
                  globalScaffoldKey.currentContext!, 0, "${message}", "error");
            }
          } else {
            if (EasyLoading.isShow) {
              EasyLoading.dismiss();
            }
            alert(globalScaffoldKey.currentContext!, 0,
                "${response.statusCode}", "error");
          }
        });
      }
    } catch (e) {
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
      alert(globalScaffoldKey.currentContext!, 0, "Client, ${e}", "error");
      print(e.toString());
    }
  }

  void _showDialogStartWo(BuildContext context, dynamic item) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final String srNumber = _s(item['srnumber']);
            final String vhcId = _s(item['vhcid']);

            return Dialog(
              insetPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              elevation: 6,
              backgroundColor: cardColor,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      // Header
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(
                          color: lightOrange,
                          border: Border(
                            bottom: BorderSide(
                              color: accentOrange.withValues(alpha: 0.35),
                            ),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                border: Border.all(
                                    color: primaryOrange, width: 1.2),
                              ),
                              child: Icon(Icons.handyman_rounded,
                                  color: primaryOrange, size: 20),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Start Work Order",
                                    style: TextStyle(
                                      color: darkOrange,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    "SR: $srNumber${vhcId.isNotEmpty ? ' • Unit: $vhcId' : ''}",
                                    style: TextStyle(
                                      color: Colors.grey.shade700,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: Icon(Icons.close_rounded,
                                  color: Colors.grey.shade600),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              onPressed: () {
                                Navigator.of(dialogContext).pop(false);
                                resetTeks();
                              },
                            ),
                          ],
                        ),
                      ),

                      // Form Body
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Mechanic 1 Dropdown
                            InkWell(
                              onTap: () async {
                                await _showModalListMechanic(dialogContext);
                                setDialogState(() {});
                              },
                              borderRadius: BorderRadius.circular(12),
                              child: InputDecorator(
                                decoration: InputDecoration(
                                  labelText: "Mechanic ID 1 *",
                                  hintText: "Pilih Mechanic ID 1",
                                  isDense: true,
                                  filled: true,
                                  fillColor: Colors.white,
                                  labelStyle: TextStyle(
                                    color: txtWorkedBy.text.isNotEmpty
                                        ? primaryOrange
                                        : Colors.grey.shade700,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  prefixIcon: Icon(Icons.person_rounded,
                                      color: primaryOrange, size: 20),
                                  suffixIcon: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      if (txtWorkedBy.text.isNotEmpty)
                                        IconButton(
                                          icon: Icon(Icons.close_rounded,
                                              color: Colors.grey.shade400,
                                              size: 18),
                                          padding: EdgeInsets.zero,
                                          constraints: const BoxConstraints(),
                                          onPressed: () {
                                            setDialogState(() {
                                              txtWorkedBy.clear();
                                              txtWorkedById.clear();
                                            });
                                          },
                                        ),
                                      const SizedBox(width: 4),
                                      Icon(Icons.arrow_drop_down_rounded,
                                          color: primaryOrange, size: 28),
                                      const SizedBox(width: 8),
                                    ],
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 12),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide:
                                        BorderSide(color: Colors.grey.shade300),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(
                                      color: txtWorkedBy.text.isNotEmpty
                                          ? primaryOrange.withValues(alpha: 0.8)
                                          : Colors.grey.shade300,
                                      width:
                                          txtWorkedBy.text.isNotEmpty ? 1.5 : 1,
                                    ),
                                  ),
                                ),
                                child: Text(
                                  txtWorkedBy.text.isEmpty
                                      ? "Pilih Mechanic ID 1..."
                                      : txtWorkedBy.text,
                                  style: TextStyle(
                                    color: txtWorkedBy.text.isEmpty
                                        ? Colors.grey.shade400
                                        : Colors.grey.shade900,
                                    fontSize: 13,
                                    fontWeight: txtWorkedBy.text.isEmpty
                                        ? FontWeight.normal
                                        : FontWeight.w600,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),

                            // Mechanic 2 Dropdown
                            InkWell(
                              onTap: () async {
                                await _showModalListMechanic2(dialogContext);
                                setDialogState(() {});
                              },
                              borderRadius: BorderRadius.circular(12),
                              child: InputDecorator(
                                decoration: InputDecoration(
                                  labelText: "Mechanic ID 2 (Opsional)",
                                  hintText: "Pilih Mechanic ID 2",
                                  isDense: true,
                                  filled: true,
                                  fillColor: Colors.white,
                                  labelStyle: TextStyle(
                                    color: Colors.grey.shade700,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  prefixIcon: Icon(Icons.group_rounded,
                                      color: primaryOrange, size: 20),
                                  suffixIcon: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      if (txtWorkedBy2.text.isNotEmpty)
                                        IconButton(
                                          icon: Icon(Icons.close_rounded,
                                              color: Colors.grey.shade400,
                                              size: 18),
                                          padding: EdgeInsets.zero,
                                          constraints: const BoxConstraints(),
                                          onPressed: () {
                                            setDialogState(() {
                                              txtWorkedBy2.clear();
                                              txtWorkedById2.clear();
                                            });
                                          },
                                        ),
                                      const SizedBox(width: 4),
                                      Icon(Icons.arrow_drop_down_rounded,
                                          color: primaryOrange, size: 28),
                                      const SizedBox(width: 8),
                                    ],
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 12),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide:
                                        BorderSide(color: Colors.grey.shade300),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(
                                      color: txtWorkedBy2.text.isNotEmpty
                                          ? accentOrange.withValues(alpha: 0.8)
                                          : Colors.grey.shade300,
                                      width: txtWorkedBy2.text.isNotEmpty
                                          ? 1.5
                                          : 1,
                                    ),
                                  ),
                                ),
                                child: Text(
                                  txtWorkedBy2.text.isEmpty
                                      ? "Pilih Mechanic ID 2 (opsional)..."
                                      : txtWorkedBy2.text,
                                  style: TextStyle(
                                    color: txtWorkedBy2.text.isEmpty
                                        ? Colors.grey.shade400
                                        : Colors.grey.shade900,
                                    fontSize: 13,
                                    fontWeight: txtWorkedBy2.text.isEmpty
                                        ? FontWeight.normal
                                        : FontWeight.w600,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),

                            // Notes TextField
                            TextField(
                              controller: txtWodNotes,
                              cursorColor: primaryOrange,
                              style: TextStyle(
                                  color: Colors.grey.shade900, fontSize: 13),
                              keyboardType: TextInputType.multiline,
                              maxLines: 2,
                              decoration: InputDecoration(
                                labelText: "Notes",
                                hintText: "Tulis catatan pekerjaan...",
                                isDense: true,
                                filled: true,
                                fillColor: Colors.white,
                                labelStyle: TextStyle(
                                    color: Colors.grey.shade700, fontSize: 13),
                                hintStyle: TextStyle(
                                    color: Colors.grey.shade400, fontSize: 13),
                                prefixIcon: Icon(Icons.edit_note_rounded,
                                    color: primaryOrange, size: 22),
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 10),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide:
                                      BorderSide(color: Colors.grey.shade300),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide:
                                      BorderSide(color: Colors.grey.shade300),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(
                                      color: primaryOrange, width: 2),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Action Buttons
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
                        child: Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                icon: Icon(Icons.close_rounded,
                                    size: 16, color: Colors.grey.shade700),
                                label: Text(
                                  'Batal',
                                  style: TextStyle(
                                    color: Colors.grey.shade800,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                                onPressed: () {
                                  Navigator.of(dialogContext).pop(false);
                                  resetTeks();
                                },
                                style: OutlinedButton.styleFrom(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 11),
                                  side: BorderSide(
                                      color: Colors.grey.shade400, width: 1.1),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton.icon(
                                icon: const Icon(Icons.play_arrow_rounded,
                                    size: 18, color: Colors.white),
                                label: const Text(
                                  'Start WO',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                  ),
                                ),
                                onPressed: () {
                                  var workedby = txtWorkedById.text;
                                  var workedby2 = txtWorkedById2.text;
                                  if (workedby.isEmpty &&
                                      txtWorkedBy.text.isNotEmpty) {
                                    workedby = txtWorkedBy.text;
                                  }
                                  if (workedby.isEmpty) {
                                    alert(
                                        dialogContext,
                                        0,
                                        "Mechanic ID 1 wajib dipilih!",
                                        "warning");
                                    return;
                                  }
                                  Navigator.of(dialogContext).pop(true);
                                  startRequestServiceForeman(
                                    item['srnumber'],
                                    item['wodwonbr'],
                                    workedby,
                                    workedby2,
                                    item['vhcid'],
                                    item['drvid'],
                                    item['srkm'],
                                    txtWodNotes.text,
                                    item['srtypeid'],
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  elevation: 2,
                                  backgroundColor: primaryOrange,
                                  foregroundColor: Colors.white,
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 11),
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
                ),
              ),
            );
          },
        );
      },
    );
  }

  void closeWoRequestService(String stSRNumber, String stWODNbr, String stVHCID,
      stDRVID, String woPrint, String wodNotes) async {
    try {
      if (stSRNumber == null || stSRNumber == "") {
        alert(globalScaffoldKey.currentContext!, 0,
            "SR Number tidak boleh kosong", "error");
      } else if (stWODNbr == null || stWODNbr == "") {
        alert(globalScaffoldKey.currentContext!, 0,
            "WOD Number tidak boleh kosong", "error");
      } else if (stVHCID == null || stVHCID == "") {
        alert(globalScaffoldKey.currentContext!, 0,
            "Vehicle ID tidak boleh kosong", "error");
      } else if (stDRVID == null || stDRVID == "") {
        alert(globalScaffoldKey.currentContext!, 0,
            "Driver ID tidak boleh kosong", "error");
      } else {
        EasyLoading.show();
        var encoded = Uri.encodeFull(
            "${BASE_URL}api/maintenance/sr/create_or_update.jsp");
        print(encoded);
        Uri urlEncode = Uri.parse(encoded);
        var method = 'close-request-sr-v2';
        var data = {
          'method': method,
          'srnumber': stSRNumber,
          'wodnumber': stWODNbr,
          'vhcid': stVHCID,
          'drvid': stDRVID,
          'woprint': woPrint,
          'wodnotes': wodNotes,
          'userid': userid.toUpperCase(),
          'company': 'AN'
        };
        //print(data);
        final response = await http.post(
          urlEncode,
          body: data,
          headers: {
            "Content-Type": "application/x-www-form-urlencoded",
          },
          encoding: Encoding.getByName('utf-8'),
        );
        //print(response.body);
        setState(() {
          if (response.statusCode == 200) {
            status_code = json.decode(response.body)["status_code"];
            message = json.decode(response.body)["message"];
            //print(response);
            if (status_code == 200) {
              if (EasyLoading.isShow) {
                EasyLoading.dismiss();
              }
              showDialog(
                context: globalScaffoldKey.currentContext!,
                builder: (context) => pmAlertDialog(
                  title: 'Information',
                  content: Text("$message"),
                  actions: <Widget>[
                    new ElevatedButton.icon(
                      icon: Icon(
                        Icons.info,
                        color: Colors.white,
                        size: 24.0,
                      ),
                      label: pmBtnLabel("Ok"),
                      onPressed: () {
                        Navigator.of(context, rootNavigator: true).pop();
                        getJSONDataFinish(true, "");
                      },
                      style: ElevatedButton.styleFrom(
                          elevation: 0.0,
                          backgroundColor: primaryOrange,
                          padding:
                              EdgeInsets.symmetric(horizontal: 5, vertical: 0),
                          textStyle: TextStyle(
                              fontSize: 12, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              );
            } else {
              if (EasyLoading.isShow) {
                EasyLoading.dismiss();
              }
              alert(
                  globalScaffoldKey.currentContext!, 0, "${message}", "error");
            }
          } else {
            if (EasyLoading.isShow) {
              EasyLoading.dismiss();
            }
            alert(globalScaffoldKey.currentContext!, 0,
                "${response.statusCode}", "error");
          }
        });
      }
    } catch (e) {
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
      alert(globalScaffoldKey.currentContext!, 0, "Client, ${e}", "error");
      print(e.toString());
    }
  }

  void closeWoRequestServicePROSES(String stSRNumber, String stWODNbr,
      String stVHCID, stDRVID, String woPrint, String wodNotes) async {
    try {
      if (stSRNumber == null || stSRNumber == "") {
        alert(globalScaffoldKey.currentContext!, 0,
            "SR Number tidak boleh kosong", "error");
      } else if (stWODNbr == null || stWODNbr == "") {
        alert(globalScaffoldKey.currentContext!, 0,
            "WOD Number tidak boleh kosong", "error");
      } else if (stVHCID == null || stVHCID == "") {
        alert(globalScaffoldKey.currentContext!, 0,
            "Vehicle ID tidak boleh kosong", "error");
      } else if (stDRVID == null || stDRVID == "") {
        alert(globalScaffoldKey.currentContext!, 0,
            "Driver ID tidak boleh kosong", "error");
      } else {
        EasyLoading.show();
        var encoded = Uri.encodeFull(
            "${BASE_URL}api/maintenance/sr/create_or_update.jsp");
        print(encoded);
        Uri urlEncode = Uri.parse(encoded);
        var method = 'close-request-sr-proses-v2';
        var data = {
          'method': method,
          'srnumber': stSRNumber,
          'wodnumber': stWODNbr,
          'vhcid': stVHCID,
          'drvid': stDRVID,
          'woprint': woPrint,
          'wodnotes': wodNotes,
          'userid': userid.toUpperCase(),
          'company': 'AN'
        };
        //print(data);
        //EasyLoading.show();
        final response = await http.post(
          urlEncode,
          body: data,
          headers: {
            "Content-Type": "application/x-www-form-urlencoded",
          },
          encoding: Encoding.getByName('utf-8'),
        );
        //print(response.body);

        setState(() {
          if (response.statusCode == 200) {
            status_code = json.decode(response.body)["status_code"];
            message = json.decode(response.body)["message"];
            //print(response);
            if (status_code == 200) {
              if (EasyLoading.isShow) {
                EasyLoading.dismiss();
              }
              showDialog(
                context: globalScaffoldKey.currentContext!,
                builder: (context) => pmAlertDialog(
                  title: 'Information',
                  content: Text("$message"),
                  actions: <Widget>[
                    new ElevatedButton.icon(
                      icon: Icon(
                        Icons.info,
                        color: Colors.white,
                        size: 24.0,
                      ),
                      label: pmBtnLabel("Ok"),
                      onPressed: () {
                        Navigator.of(context, rootNavigator: true).pop();
                        getJSONDataFinish(true, "");
                      },
                      style: ElevatedButton.styleFrom(
                          elevation: 0.0,
                          backgroundColor: primaryOrange,
                          padding:
                              EdgeInsets.symmetric(horizontal: 5, vertical: 0),
                          textStyle: TextStyle(
                              fontSize: 12, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              );
            } else {
              if (EasyLoading.isShow) {
                EasyLoading.dismiss();
              }
              alert(
                  globalScaffoldKey.currentContext!, 0, "${message}", "error");
            }
          } else {
            if (EasyLoading.isShow) {
              EasyLoading.dismiss();
            }
            alert(globalScaffoldKey.currentContext!, 0,
                "${response.statusCode}", "error");
          }
        });
      }
    } catch (e) {
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
      alert(globalScaffoldKey.currentContext!, 0, "Client, ${e}", "error");
      print(e.toString());
    }
  }

  void closeWoRequestServiceQC(String stSRNumber, String stWODNbr,
      String stVHCID, stDRVID, String woPrint, String wodNotes) async {
    try {
      if (stSRNumber == null || stSRNumber == "") {
        alert(globalScaffoldKey.currentContext!, 0,
            "SR Number tidak boleh kosong", "error");
      } else if (stWODNbr == null || stWODNbr == "") {
        alert(globalScaffoldKey.currentContext!, 0,
            "WOD Number tidak boleh kosong", "error");
      } else if (stVHCID == null || stVHCID == "") {
        alert(globalScaffoldKey.currentContext!, 0,
            "Vehicle ID tidak boleh kosong", "error");
      } else if (stDRVID == null || stDRVID == "") {
        alert(globalScaffoldKey.currentContext!, 0,
            "Driver ID tidak boleh kosong", "error");
      } else {
        EasyLoading.show();
        var encoded = Uri.encodeFull(
            "${BASE_URL}api/maintenance/sr/create_or_update.jsp");
        print(encoded);
        Uri urlEncode = Uri.parse(encoded);
        var method = 'close-request-sr-qc-v2';
        var data = {
          'method': method,
          'srnumber': stSRNumber,
          'wodnumber': stWODNbr,
          'vhcid': stVHCID,
          'drvid': stDRVID,
          'woprint': woPrint,
          'wodnotes': wodNotes,
          'userid': userid.toUpperCase(),
          'company': 'AN'
        };
        //print(data);
        final response = await http.post(
          urlEncode,
          body: data,
          headers: {
            "Content-Type": "application/x-www-form-urlencoded",
          },
          encoding: Encoding.getByName('utf-8'),
        );
        //print(response.body);
        setState(() {
          if (response.statusCode == 200) {
            if (EasyLoading.isShow) {
              EasyLoading.dismiss();
            }
            status_code = json.decode(response.body)["status_code"];
            message = json.decode(response.body)["message"];
            //print(response);
            if (status_code == 200) {
              showDialog(
                context: globalScaffoldKey.currentContext!,
                builder: (context) => pmAlertDialog(
                  title: 'Information',
                  content: Text("$message"),
                  actions: <Widget>[
                    new ElevatedButton.icon(
                      icon: Icon(
                        Icons.info,
                        color: Colors.white,
                        size: 24.0,
                      ),
                      label: pmBtnLabel("Ok"),
                      onPressed: () {
                        Navigator.of(context, rootNavigator: true).pop();
                        getJSONDataFinish(true, "");
                      },
                      style: ElevatedButton.styleFrom(
                          elevation: 0.0,
                          backgroundColor: primaryOrange,
                          padding:
                              EdgeInsets.symmetric(horizontal: 5, vertical: 0),
                          textStyle: TextStyle(
                              fontSize: 12, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              );
            } else {
              if (EasyLoading.isShow) {
                EasyLoading.dismiss();
              }
              alert(
                  globalScaffoldKey.currentContext!, 0, "${message}", "error");
            }
          } else {
            if (EasyLoading.isShow) {
              EasyLoading.dismiss();
            }
            alert(globalScaffoldKey.currentContext!, 0,
                "${response.statusCode}", "error");
          }
        });
      }
    } catch (e) {
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
      alert(globalScaffoldKey.currentContext!, 0, "Client, ${e}", "error");
      print(e.toString());
    }
  }

  void cancelRequestServiceForeman(
      String stSRNumber, String stVHCID, stDRVID) async {
    try {
      if (stSRNumber == null || stSRNumber == "") {
        alert(globalScaffoldKey.currentContext!, 0,
            "SR Number tidak boleh kosong", "error");
      } else if (stVHCID == null || stVHCID == "") {
        alert(globalScaffoldKey.currentContext!, 0,
            "Vehicle ID tidak boleh kosong", "error");
      } else if (stDRVID == null || stDRVID == "") {
        alert(globalScaffoldKey.currentContext!, 0,
            "Driver ID tidak boleh kosong", "error");
      } else {
        EasyLoading.show();
        var encoded = Uri.encodeFull(
            "${BASE_URL}api/maintenance/sr/create_or_update.jsp");
        print(encoded);
        Uri urlEncode = Uri.parse(encoded);
        var method = 'cancel-request-sr-v1';
        var data = {
          'method': method,
          'srnumber': stSRNumber,
          'vhcid': stVHCID,
          'drvid': stDRVID,
          'userid': userid.toUpperCase(),
          'company': 'AN'
        };
        //print(data);
        final response = await http.post(
          urlEncode,
          body: data,
          headers: {
            "Content-Type": "application/x-www-form-urlencoded",
          },
          encoding: Encoding.getByName('utf-8'),
        );
        //print(response.body);
        setState(() {
          if (response.statusCode == 200) {
            status_code = json.decode(response.body)["status_code"];
            message = json.decode(response.body)["message"];
            //print(response);
            if (status_code == 200) {
              if (EasyLoading.isShow) {
                EasyLoading.dismiss();
              }
              showDialog(
                context: globalScaffoldKey.currentContext!,
                builder: (context) => pmAlertDialog(
                  title: 'Information',
                  content: Text("$message"),
                  actions: <Widget>[
                    new ElevatedButton.icon(
                      icon: Icon(
                        Icons.info,
                        color: Colors.white,
                        size: 24.0,
                      ),
                      label: pmBtnLabel("Ok"),
                      onPressed: () {
                        Navigator.of(context, rootNavigator: true).pop();
                        getJSONData(true, '');
                      },
                      style: ElevatedButton.styleFrom(
                          elevation: 0.0,
                          backgroundColor: primaryOrange,
                          padding:
                              EdgeInsets.symmetric(horizontal: 5, vertical: 0),
                          textStyle: TextStyle(
                              fontSize: 12, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              );
            } else {
              if (EasyLoading.isShow) {
                EasyLoading.dismiss();
              }
              alert(
                  globalScaffoldKey.currentContext!, 0, "${message}", "error");
            }
          } else {
            if (EasyLoading.isShow) {
              EasyLoading.dismiss();
            }
            alert(globalScaffoldKey.currentContext!, 0,
                "${response.statusCode}", "error");
          }
        });
      }
    } catch (e) {
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
      alert(globalScaffoldKey.currentContext!, 0, "Client, ${e}", "error");
      print(e.toString());
    }
  }

  void cancelRequestService(String stSRNumber, String stVHCID, stDRVID) async {
    try {
      if (stSRNumber == null || stSRNumber == "") {
        alert(globalScaffoldKey.currentContext!, 0,
            "SR Number tidak boleh kosong", "error");
      } else if (stVHCID == null || stVHCID == "") {
        alert(globalScaffoldKey.currentContext!, 0,
            "Vehicle ID tidak boleh kosong", "error");
      } else if (stDRVID == null || stDRVID == "") {
        alert(globalScaffoldKey.currentContext!, 0,
            "Driver ID tidak boleh kosong", "error");
      } else {
        EasyLoading.show();
        var encoded = Uri.encodeFull(
            "${BASE_URL}api/maintenance/sr/create_or_update.jsp");
        print(encoded);
        Uri urlEncode = Uri.parse(encoded);
        var method = 'cancel-request-sr-v1';
        var data = {
          'method': method,
          'srnumber': stSRNumber,
          'vhcid': stVHCID,
          'drvid': stDRVID,
          'userid': userid.toUpperCase(),
          'company': 'AN'
        };
        //print(data);
        final response = await http.post(
          urlEncode,
          body: data,
          headers: {
            "Content-Type": "application/x-www-form-urlencoded",
          },
          encoding: Encoding.getByName('utf-8'),
        );
        //print(response.body);
        setState(() {
          if (response.statusCode == 200) {
            if (EasyLoading.isShow) {
              EasyLoading.dismiss();
            }
            status_code = json.decode(response.body)["status_code"];
            message = json.decode(response.body)["message"];
            //print(response);
            if (status_code == 200) {
              showDialog(
                context: globalScaffoldKey.currentContext!,
                builder: (context) => pmAlertDialog(
                  title: 'Information',
                  content: Text("$message"),
                  actions: <Widget>[
                    new ElevatedButton.icon(
                      icon: Icon(
                        Icons.info,
                        color: Colors.white,
                        size: 24.0,
                      ),
                      label: pmBtnLabel("Ok"),
                      onPressed: () {
                        Navigator.of(context, rootNavigator: true).pop();
                        getJSONData(true, '');
                      },
                      style: ElevatedButton.styleFrom(
                          elevation: 0.0,
                          backgroundColor: primaryOrange,
                          padding:
                              EdgeInsets.symmetric(horizontal: 5, vertical: 0),
                          textStyle: TextStyle(
                              fontSize: 12, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              );
            } else {
              if (EasyLoading.isShow) {
                EasyLoading.dismiss();
              }
              alert(
                  globalScaffoldKey.currentContext!, 0, "${message}", "error");
            }
          } else {
            if (EasyLoading.isShow) {
              EasyLoading.dismiss();
            }
            alert(globalScaffoldKey.currentContext!, 0,
                "${response.statusCode}", "error");
          }
        });
      }
    } catch (e) {
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
      alert(globalScaffoldKey.currentContext!, 0, "Client, ${e}", "error");
      print(e.toString());
    }
  }

  void UpdateDetailProses(String detail_id, String item_id) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      var qty = txtOpnameQtyEditProses.text;
      var status_item = selStatusItemEditProses;
      if (detail_id == null || detail_id == "") {
        alert(globalScaffoldKey.currentContext!, 0,
            "Detail ID tidak boleh kosong", "error");
      } else if (item_id == null || item_id == "") {
        alert(globalScaffoldKey.currentContext!, 0,
            "ITEM ID tidak boleh kosong", "error");
      } else if (selStatusItemEditProses == null ||
          selStatusItemEditProses == "") {
        alert(globalScaffoldKey.currentContext!, 0, "STatus tidak boleh kosong",
            "error");
      } else if (qty == null || qty == "") {
        alert(globalScaffoldKey.currentContext!, 0,
            "ITEM ID tidak boleh kosong", "error");
      } else if (int.parse(detail_id) <= 0) {
        alert(globalScaffoldKey.currentContext!, 0, "Detail ID tidak boleh 0",
            "error");
      } else if (int.parse(detail_id) <= 0) {
        alert(globalScaffoldKey.currentContext!, 0, "Detail ID tidak boleh 0",
            "error");
      } else if (double.parse(qty) <= 0) {
        alert(
            globalScaffoldKey.currentContext!, 0, "QTY tidak boleh 0", "error");
      } else {
        EasyLoading.show();
        var encoded = Uri.encodeFull(
            "${BASE_URL}api/maintenance/sr/create_or_update.jsp");
        print(encoded);
        Uri urlEncode = Uri.parse(encoded);
        var data = {
          'method': "update-proses-detail",
          'id_detail': detail_id,
          'item_id': item_id,
          'status_item': selStatusItemEditProses,
          'qty': qty,
          'userid': userid
        };
        //print(data); //DEMO
        final response = await http.post(
          urlEncode,
          body: data,
          headers: {
            "Content-Type": "application/x-www-form-urlencoded",
          },
          encoding: Encoding.getByName('utf-8'),
        );
        //print(response.body);

        setState(() {
          if (response.statusCode == 200) {
            status_code = json.decode(response.body)["status_code"];
            message = json.decode(response.body)["message"];
            //print(response);
            if (status_code == 200) {
              if (EasyLoading.isShow) {
                EasyLoading.dismiss();
              }
              showDialog(
                context: globalScaffoldKey.currentContext!,
                builder: (context) => pmAlertDialog(
                  title: 'Information',
                  content: Text("$message"),
                  actions: <Widget>[
                    new ElevatedButton.icon(
                      icon: Icon(
                        Icons.info,
                        color: Colors.white,
                        size: 24.0,
                      ),
                      label: pmBtnLabel("Ok"),
                      onPressed: () {
                        Navigator.of(context, rootNavigator: true).pop();
                        setState(() {
                          selStatusItemEditProses = "";
                          txtOpnameQtyEditProses.text = "";
                        });
                      },
                      style: ElevatedButton.styleFrom(
                          elevation: 0.0,
                          backgroundColor: primaryOrange,
                          padding:
                              EdgeInsets.symmetric(horizontal: 5, vertical: 0),
                          textStyle: TextStyle(
                              fontSize: 12, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              );
            } else {
              if (EasyLoading.isShow) {
                EasyLoading.dismiss();
              }
              alert(
                  globalScaffoldKey.currentContext!, 0, "${message}", "error");
            }
          } else {
            if (EasyLoading.isShow) {
              EasyLoading.dismiss();
            }
            alert(globalScaffoldKey.currentContext!, 0,
                "${response.statusCode}", "error");
          }
        });
      }
    } catch (e) {
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
      alert(globalScaffoldKey.currentContext!, 0, "Client, ${e}", "error");
      print(e.toString());
    }
  }

  void UpdateDetailQC(String detail_id, String item_id) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      var qty = txtOpnameQtyEditQC.text;
      var status_item = selStatusItemEditQC;
      if (detail_id == null || detail_id == "") {
        alert(globalScaffoldKey.currentContext!, 0,
            "Detail ID tidak boleh kosong", "error");
      } else if (item_id == null || item_id == "") {
        alert(globalScaffoldKey.currentContext!, 0,
            "ITEM ID tidak boleh kosong", "error");
      } else if (selStatusItemEditProses == null ||
          selStatusItemEditProses == "") {
        alert(globalScaffoldKey.currentContext!, 0, "STatus tidak boleh kosong",
            "error");
      } else if (qty == null || qty == "") {
        alert(globalScaffoldKey.currentContext!, 0,
            "ITEM ID tidak boleh kosong", "error");
      } else if (int.parse(detail_id) <= 0) {
        alert(globalScaffoldKey.currentContext!, 0, "Detail ID tidak boleh 0",
            "error");
      } else if (int.parse(detail_id) <= 0) {
        alert(globalScaffoldKey.currentContext!, 0, "Detail ID tidak boleh 0",
            "error");
      } else if (double.parse(qty) <= 0) {
        alert(
            globalScaffoldKey.currentContext!, 0, "QTY tidak boleh 0", "error");
      } else {
        EasyLoading.show();
        var encoded = Uri.encodeFull(
            "${BASE_URL}api/maintenance/sr/create_or_update.jsp");
        print(encoded);
        Uri urlEncode = Uri.parse(encoded);
        var data = {
          'method': "update-qc-detail",
          'id_detail': detail_id,
          'item_id': item_id,
          'status_item': selStatusItemEditQC,
          'qty': qty,
          'userid': userid
        };
        //print(data); //DEMO
        final response = await http.post(
          urlEncode,
          body: data,
          headers: {
            "Content-Type": "application/x-www-form-urlencoded",
          },
          encoding: Encoding.getByName('utf-8'),
        );
        //print(response.body);

        setState(() {
          if (response.statusCode == 200) {
            status_code = json.decode(response.body)["status_code"];
            message = json.decode(response.body)["message"];
            //print(response);
            if (status_code == 200) {
              if (EasyLoading.isShow) {
                EasyLoading.dismiss();
              }
              showDialog(
                context: globalScaffoldKey.currentContext!,
                builder: (context) => pmAlertDialog(
                  title: 'Information',
                  content: Text("$message"),
                  actions: <Widget>[
                    new ElevatedButton.icon(
                      icon: Icon(
                        Icons.info,
                        color: Colors.white,
                        size: 24.0,
                      ),
                      label: pmBtnLabel("Ok"),
                      onPressed: () {
                        Navigator.of(context, rootNavigator: true).pop();
                        setState(() {
                          selStatusItemEditQC = "";
                          txtOpnameQtyEditQC.text = "";
                        });
                      },
                      style: ElevatedButton.styleFrom(
                          elevation: 0.0,
                          backgroundColor: primaryOrange,
                          padding:
                              EdgeInsets.symmetric(horizontal: 5, vertical: 0),
                          textStyle: TextStyle(
                              fontSize: 12, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              );
            } else {
              if (EasyLoading.isShow) {
                EasyLoading.dismiss();
              }
              alert(
                  globalScaffoldKey.currentContext!, 0, "${message}", "error");
            }
          } else {
            if (EasyLoading.isShow) {
              EasyLoading.dismiss();
            }
            alert(globalScaffoldKey.currentContext!, 0,
                "${response.statusCode}", "error");
          }
        });
      }
    } catch (e) {
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
      alert(globalScaffoldKey.currentContext!, 0, "Client, ${e}", "error");
      print(e.toString());
    }
  }

  var username = "";
  var userid = "";
  var locid = "";

  void getSession() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    username = prefs.getString("username") ?? "";
    userid = prefs.getString("name") ?? "";
    locid = prefs.getString("locid") ?? "";
    //listLocid = locid.split(',');
    //print(listLocid);
  }

  //FOREMAN
  Future<String> getJSONData(bool isloading, String search) async {
    //EasyLoading.show();
    try {
      if (isloading == true) {
        EasyLoading.show();
      }

      SharedPreferences prefs = await SharedPreferences.getInstance();
      Uri myUri = Uri.parse(
          "${GlobalData.baseUrl}api/maintenance/sr/list_data_rs_opr.jsp?method=lookup-list-request-oprs-foreman-v1&search=" +
              search);
      print(myUri.toString());
      var response =
          await http.get(myUri, headers: {"Accept": "application/json"});
      if (isloading == true) {
        if (EasyLoading.isShow) {
          EasyLoading.dismiss();
        }
      }
      setState(() {
        // Get the JSON data
        dataListOprsStart = json.decode(response.body);
        //print(dataListOprsStart);
        if (dataListOprsStart == null || dataListOprsStart.length == 0) {
          if (search == '' || search == null) {
            alert(globalScaffoldKey.currentContext!, 2,
                "Data Request Foreman tidak di temukan", "error");
          }
        } else {
          dataListOprsStartDummy = dataListOprsStart;
        }
      });
    } catch (e) {
      if (isloading == true) {
        if (EasyLoading.isShow) {
          EasyLoading.dismiss();
        }
      }
    }
    return "Successfull";
  }

  //PROSES
  Future<String> getJSONDataFinish(bool isloading, String search) async {
    //EasyLoading.show();
    try {
      if (getAkses("FO")) {
        if (isloading == true) {
          EasyLoading.show();
        }

        SharedPreferences prefs = await SharedPreferences.getInstance();
        Uri myUri = Uri.parse(
            "${GlobalData.baseUrl}api/maintenance/sr/list_data_rs_opr.jsp?method=lookup-list-request-oprs-prosess-v1&search=" +
                search);
        print(myUri.toString());
        var response =
            await http.get(myUri, headers: {"Accept": "application/json"});
        if (isloading == true) {
          if (EasyLoading.isShow) {
            EasyLoading.dismiss();
          }
        }
        setState(() {
          // Get the JSON data
          //dataListOprsFinish = [];
          dataListOprsFinish = json.decode(response.body);
          if (dataListOprsFinishDummy.length == 0) {
            dataListOprsFinishDummy = dataListOprsFinish;
          }

          if (dataListOprsFinish == null || dataListOprsFinish.length == 0) {
            if (search != '' && search != null) {
              alert(globalScaffoldKey.currentContext!, 2,
                  "Tidak ada data yang ditemukan", "warning");
            } else {}
          }
        });
      } else {
        alert(globalScaffoldKey.currentContext!, 2, "Anda tidak punya akses",
            "warning");
      }
    } catch (e) {
      if (isloading == true) {
        if (EasyLoading.isShow) {
          EasyLoading.dismiss();
        }
      }
    }
    return "Successfull";
  }

  Future<String> getJSONDataQC(bool isloading, String search) async {
    //EasyLoading.show();
    try {
      if (getAkses("FO")) {
        if (isloading == true) {
          EasyLoading.show();
        }

        SharedPreferences prefs = await SharedPreferences.getInstance();
        Uri myUri = Uri.parse(
            "${GlobalData.baseUrl}api/maintenance/sr/list_data_rs_opr.jsp?method=lookup-list-request-oprs-qc-v1&search=" +
                search);
        print(myUri.toString());
        var response =
            await http.get(myUri, headers: {"Accept": "application/json"});
        if (isloading == true) {
          if (EasyLoading.isShow) {
            EasyLoading.dismiss();
          }
        }
        setState(() {
          // Get the JSON data
          //dataListOprsFinish = [];
          dataListOprsQC = json.decode(response.body);
          if (dataListOprsQCDummy.length == 0) {
            dataListOprsQCDummy = dataListOprsQC;
          }

          if (dataListOprsQC == null || dataListOprsQC.length == 0) {
            if (search != '' && search != null) {
              alert(globalScaffoldKey.currentContext!, 2,
                  "Tidak ada data yang ditemukan", "warning");
            } else {}
          }
        });
      } else {
        alert(globalScaffoldKey.currentContext!, 2, "Anda tidak punya akses",
            "warning");
      }
    } catch (e) {
      if (isloading == true) {
        if (EasyLoading.isShow) {
          EasyLoading.dismiss();
        }
      }
    }
    return "Successfull";
  }

  // var isLoadData = false;
  // void _dateTimeChange() {
  //   if (txtDate.text != "" && txtDate.text != null) {
  //     if (username == "ADI" || username == "MAJID" || username == "ADMIN") {
  //       alert(globalScaffoldKey.currentContext!, 0,
  //           "Anda tidak dapat melakukan transaksi ini", "error");
  //     }else{
  //       if (isLoadData == false) {
  //         setState(() {
  //           getDriverById();
  //           getVehicleList();
  //           getLocidList();
  //           isLoadData = true;
  //         });
  //       }
  //     }
  //
  //   }
  // }

  void _searchDriverName() {
    List dummyListData = [];
    if (txtSearchDriver.text != "" && txtSearchDriver.text != null) {
      if (txtSearchDriver.text.length >= 3) {
        for (var i = 0; i < dummySearchList.length; i++) {
          var dtC = dummySearchList[i]['title'].toLowerCase().toString();
          //print(dtC.contains(txtSearchDriver.text));
          if (dtC.contains(txtSearchDriver.text.toLowerCase().toString())) {
            //print(dtC);
            dummyListData.add({
              "value": dummySearchList[i]['value'].toString(),
              "title": dummySearchList[i]['title']
            });
          }
        }
      }
      if (dummyListData.length > 0) {
        if (mounted) {
          setState(() {
            listDriverId = [];
            listDriverId = dummyListData;
          });
        }
      }
      return;
    } //else {
    // print('else');
    // if (mounted) {
    //   if(listDriverId.length<=0){
    //     setState(() {
    //       listDriverId = [];
    //       listDriverId = dummySearchList;
    //     });
    //   }
    // }
    // return;
    //}
  }

  void _searchVehicleName() {
    List dummyListData2 = [];
    if (txtSearchVehicle.text != "" && txtSearchVehicle.text != null) {
      if (txtSearchVehicle.text.length >= 3) {
        for (var i = 0; i < dummySearchList2.length; i++) {
          var dtC = dummySearchList2[i]['value'].toLowerCase().toString();
          //print("${dtC} => ${txtSearchVehicle.text.toLowerCase().toString()}");
          if (dtC.contains(txtSearchVehicle.text.toLowerCase().toString())) {
            //print(dtC);
            dummyListData2.add({
              "value": dummySearchList2[i]['value'].toString(),
              "title": dummySearchList2[i]['title']
            });
          }
        }
      }
      if (dummyListData2.length > 0) {
        if (mounted) {
          setState(() {
            listVehicleId = [];
            listVehicleId = dummyListData2;
          });
        }
      }
      return;
    }
  }

  void _searchCabangName() {
    List dummyListData2 = [];
    if (txtSearchCabangName.text != "" && txtSearchCabangName.text != null) {
      if (txtSearchCabangName.text.length >= 3) {
        print('txtSearchCabangName ${txtSearchCabangName.text}');
        for (var i = 0; i < dummySearchListCabang.length; i++) {
          var dtC = dummySearchListCabang[i]['text'].toLowerCase().toString();
          print(
              "${dtC} => ${txtSearchCabangName.text.toLowerCase().toString()}");
          if (dtC.contains(txtSearchCabangName.text.toLowerCase().toString())) {
            //print("dtC");
            //(dtC);
            dummyListData2.add({
              "id": dummySearchListCabang[i]['id'].toString(),
              "text": dummySearchListCabang[i]['text']
            });
          }
        }
      }
      if (dummyListData2.length > 0) {
        if (mounted) {
          setState(() {
            listLocid = [];
            listLocid = dummyListData2;
          });
        }
      }
      return;
    } else {
      listLocid = [];
      listLocid = dummySearchListCabang;
    }
  }

  void _searchBengkelName() {
    List dummyListData2 = [];
    if (txtSearchBengkelName.text != "" && txtSearchBengkelName.text != null) {
      if (txtSearchBengkelName.text.length >= 3) {
        print('txtSearchBengkelName ${txtSearchBengkelName.text}');
        for (var i = 0; i < dummySearchListBengkel.length; i++) {
          var dtC = dummySearchListBengkel[i]['text'].toLowerCase().toString();
          print(
              "${dtC} => ${txtSearchBengkelName.text.toLowerCase().toString()}");
          if (dtC
              .contains(txtSearchBengkelName.text.toLowerCase().toString())) {
            //print("dtC");
            //(dtC);
            dummyListData2.add({
              "id": dummySearchListBengkel[i]['id'].toString(),
              "text": dummySearchListBengkel[i]['text']
            });
          }
        }
      }
      if (dummyListData2.length > 0) {
        if (mounted) {
          setState(() {
            listBengkel = [];
            listBengkel = dummyListData2;
          });
        }
      }
      return;
    } else {
      listBengkel = [];
      listBengkel = dummySearchListBengkel;
    }
  }

  void _searchMechanic() {
    List dummyListData2 = [];
    if (txtSearchMechanic.text != "" && txtSearchMechanic.text != null) {
      if (txtSearchMechanic.text.length >= 3) {
        for (var i = 0; i < dummySearchListMcn.length; i++) {
          var dtC = dummySearchListMcn[i]['title'].toLowerCase().toString();
          //print("${dtC} => ${txtSearchMechanic.text.toLowerCase().toString()}");
          if (dtC.contains(txtSearchMechanic.text.toLowerCase().toString())) {
            //print(dtC);
            dummyListData2.add({
              "value": dummySearchListMcn[i]['value'].toString(),
              "title": dummySearchListMcn[i]['title']
            });
          }
        }
      }
      if (dummyListData2.length > 0) {
        if (mounted) {
          setState(() {
            listMechanicId = [];
            listMechanicId = dummyListData2;
          });
        }
      }
      return;
    } else {
      listMechanicId = [];
      listMechanicId = dummySearchListMcn;
    }
  }

  void _searchVehicleNameFinish() {
    if (txtSearchVehicleFinish.text != "" &&
        txtSearchVehicleFinish.text != null) {
      if (txtSearchVehicleFinish.text.length >= 3) {
        print(txtSearchVehicleFinish.text);
        getJSONDataFinish(false, txtSearchVehicleFinish.text);
      } else {
        dataListOprsFinish = dataListOprsFinishDummy;
        return;
      }
    } else {
      dataListOprsFinish = dataListOprsFinishDummy;
      return;
    }
  }

  void _changeButtonSave() {
    if (txtSrTypeId.text.contains("BAN LUAR") ||
        txtSrTypeId.text.contains("BAN-LUAR") ||
        txtSrTypeId.text.contains("BANLUAR")) {
      setState(() {
        btnSubmitText = "Next";
        print(btnSubmitText);
      });
    } else {
      print('BUKAN BAN LUAR');
      setState(() {
        btnSubmitText = bSave;
      });
    }
  }

  void _searchVehicleNameStart() {
    if (txtSearchVehicleStart.text != "" &&
        txtSearchVehicleStart.text != null) {
      if (txtSearchVehicleStart.text.length >= 3) {
        print(txtSearchVehicleStart.text);
        getJSONData(false, txtSearchVehicleStart.text);
      } else {
        dataListOprsStart = dataListOprsStartDummy;
        return;
      }
    } else {
      dataListOprsStart = dataListOprsStartDummy;
      return;
    }
  }

  void _loadDataVehicle() {
    if (txtCabangId.text != "" && txtCabangId.text != null) {
      if (txtCabangId.text.length > 3) {
        //listVehicleId = [];
        //getVehicleList(txtCabangId.text);
      }
    }
  }

  Future<int> getIdHeader(String nopol) async {
    int id = 0;
    try {
      var urlData =
          "${GlobalData.baseUrl}api/maintenance/sr/get_id_header_opname.jsp?method=by-vhcid&vhcid=" +
              nopol;
      var encoded = Uri.encodeFull(urlData);
      print(urlData);
      Uri myUri = Uri.parse(encoded);
      var response =
          await http.get(myUri, headers: {"Accept": "application/json"});
      if (response.statusCode == 200) {
        if (id_header <= 0) {
          var a = json.decode(response.body)["id_header"];
          setState(() {
            id_header = a;
            print('id_header ${id_header}');
          });
        }
      }
    } catch (e) {
      id = 0;
    }
    return id;
  }

  void _handleTabSelection() async {
    if (_srTabCodes.isEmpty || _tabController.index >= _srTabCodes.length) return;
    if (_lastTabIndex == _tabController.index) return;
    _lastTabIndex = _tabController.index;
    _loadSrTabData(_srTabCodes[_tabController.index]);
  }

  void _loadSrTabData(String code) {
    switch (code) {
      case 'SR_TAB_CREATE':
        break;
      case 'SR_TAB_HANDOVER':
        setState(() { dataCHK = []; });
        getJSONDataCHK();
        getVehicleListCHK();
        break;
      case 'SR_TAB_OPNAME':
        break;
      case 'SR_TAB_FOREMAN':
        getJSONData(true, '');
        break;
      case 'SR_TAB_PROSES':
        getJSONDataFinish(true, '');
        break;
      case 'SR_TAB_QC':
        getJSONDataQC(true, '');
        break;
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    //txtSearchDriver.dispose();
    super.dispose();
  }

  bool getAkses(akses) {
    //print(globals.akses_pages);
    var isAkses = false;
    var isOK = globals.akses_pages == null
        ? globals.akses_pages
        : globals.akses_pages.where((x) => x == akses);
    //print("isOK ${isOK}");
    //print("isOK.length ${isOK.length}");
    if (isOK != null) {
      if (isOK.length > 0) {
        //print(isOK);
        isAkses = true;
      }
    }
    return isAkses;
  }

  bool getAksesMk() {
    var isAkses = false;
    var isOK = globals.akses_pages == null
        ? globals.akses_pages
        : globals.akses_pages.where((x) => x == "MK" || x == "ADMIN");
    if (isOK != null) {
      if (isOK.length > 0) {
        isAkses = true;
      }
    }
    return isAkses;
  }

  @override
  void initState() {
    if (Platform.isAndroid) WebView.platform = SurfaceAndroidWebView();
    _tabController = TabController(vsync: this, length: 0);
    _lastTabIndex = _tabController.index;
    txtSearchVehicleCHK.addListener(_searchVehicleNameCHK);
    txtSearchCabangNameCHK.addListener(_searchCabangNameCHK);
    txtSearchBengkelName.addListener(_searchBengkelName);
    //loopData();
    setState(() {
      txtVHCIDCHK.text = "";
      txtCabangIdCHK.text = "";
      txtKMCHK.text = "0";
      txtJenisTypeCHK.text = "";
    });
    setState(() {
      mechanicID = null;
      resetTeks();
      getSession();
      getListSR();
      getListCabang();
      getDriverById();
      getListMechanicStaff();
      getMenuKatalog();
    });
    _tabController.addListener(_handleTabSelection);
    txtSearchDriver.addListener(_searchDriverName);
    txtSearchVehicle.addListener(_searchVehicleName);
    //txtSearchVehicleFinish.addListener(_searchVehicleNameFinish);
    //txtSearchVehicleStart.addListener(_searchVehicleNameStart);
    txtSearchMechanic.addListener(_searchMechanic);
    txtSearchCabangName.addListener(_searchCabangName);
    //txtCabangId.addListener(_loadDataVehicle);
    txtSrTypeId.addListener(_changeButtonSave);
    if (EasyLoading.isShow) {
      EasyLoading.dismiss();
    }
    getVehicleListNonLocid('');
    super.initState();
    _loadSrTabs();
  }

  Widget buildButtonAddBan(BuildContext context, dynamic item) {
    // if (getAkses("OP") || username == "ADMIN") {
    // } else {
    //   return Container();
    // }
    txtGenuino.text = item["original_sn"] == null ||
            item["original_sn"] == '' ||
            item["original_sn"] == 'null'
        ? ''
        : item["original_sn"];
    return Expanded(
        child: ElevatedButton.icon(
      icon: Icon(
        Icons.save,
        color: Colors.white,
        size: 15.0,
      ),
      label: pmBtnLabel("Pilih item"),
      onPressed: () async {
        // print(collTyreNumber
        //     .where((x) => x['tyrenumber'] == item['tyrenumber'])
        //     .isEmpty);
        var isTyreNumberExists =
            collTyreNumber.where((x) => x['tyrenumber'] == item['tyrenumber']);
        print("isTyreNumberExists : ${isTyreNumberExists}");
        if (isTyreNumberExists.isEmpty) {
          Navigator.of(globalScaffoldKey.currentContext!).pop(false);
          collTyreNumber = [];
          collTyreNumber.add({
            'tyrenumber': item["tyrenumber"],
            'curdate': item["curdate"],
            'iditemid': item["iditemid"],
            'partname': item["partname"],
            'merk': item["merk"],
            'genuino': item["genuino"],
            'itmalias': item["itmalias"],
            'itdunitcost': item["itdunitcost"]
          });
          //print(collTyreNumber);
          showDialog(
            context: context,
            builder: (context) => new AlertDialog(
              scrollable: true,
              title: new Text('Information'),
              //content:
              //new Text("Save new request service?"),
              content: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                //position
                mainAxisSize: MainAxisSize.min,
                // wrap content in flutter
                children: <Widget>[
                  Container(
                    margin: EdgeInsets.only(
                        top: 5, bottom: 0.0, left: 10, right: 10),
                    child: Text("Tyre Number : ${item['tyrenumber']}",
                        style: TextStyle(color: Colors.black)),
                  ),
                  Container(
                    margin: EdgeInsets.only(
                        top: 5, bottom: 0.0, left: 10, right: 10),
                    child: Text(
                        "Part Name : ${item['partname']}- ${item['merk']}",
                        style: TextStyle(color: Colors.black)),
                  ),
                  Container(
                    margin: EdgeInsets.all(10.0),
                    child: TextField(
                      readOnly: false,
                      cursorColor: primaryOrange,
                      style: TextStyle(color: Colors.black87, fontSize: 14),
                      controller: txtGenuino,
                      keyboardType: TextInputType.text,
                      decoration: softDecoration(
                        label: "GENUINENO/ SN BAN",
                      ),
                    ),
                  ),
                  SmartSelect<String>.single(
                    title: 'FIT POST',
                    selectedValue: selFitPostId,
                    onChange: (selected) {
                      setState(() => selFitPostId = selected.value);
                    },
                    choiceType: S2ChoiceType.radios,
                    choiceItems: choices.collFitPost,
                    modalType: S2ModalType.popupDialog,
                    modalHeader: false,
                    modalConfig: const S2ModalConfig(
                      style: S2ModalStyle(
                        elevation: 3,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.all(Radius.circular(20.0)),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              actions: <Widget>[
                new ElevatedButton.icon(
                  icon: Icon(
                    Icons.close,
                    color: Colors.white,
                    size: 20.0,
                  ),
                  label: pmBtnLabel("Close"),
                  onPressed: () {
                    Navigator.of(context).pop(false);
                  },
                  style: ElevatedButton.styleFrom(
                      elevation: 0.0,
                      backgroundColor: Colors.red,
                      padding:
                          EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                      textStyle:
                          TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                ),
                new ElevatedButton.icon(
                  icon: Icon(
                    Icons.add,
                    color: Colors.white,
                    size: 20.0,
                  ),
                  label: pmBtnLabel("Add Ban"),
                  onPressed: () async {
                    var isOK = globals.akses_pages == null
                        ? globals.akses_pages
                        : globals.akses_pages.where((x) => x == "OP");
                    if (isOK != null) {
                      if (isOK.length > 0) {
                        //collTyreFit = [];
                        if (txtGenuino.text == null || txtGenuino.text == '') {
                          alert(globalScaffoldKey.currentContext!, 2,
                              "Genuine Number tidak boleh kosong", "warning");
                        } else if (txtGenuino.text.contains("|")) {
                          alert(
                              globalScaffoldKey.currentContext!,
                              2,
                              "Genuine Number Tidak boleh mengandung karakter '|' ",
                              "warning");
                        } else if (selFitPostId == null || selFitPostId == '') {
                          alert(globalScaffoldKey.currentContext!, 2,
                              "Fit Post tidak boleh kosong", "warning");
                        } else if (selFitPostId.contains("|")) {
                          alert(
                              globalScaffoldKey.currentContext!,
                              2,
                              "Fit Post Tidak boleh mengandung karakter '|' ",
                              "warning");
                        } else {
                          // collTyreNumber.add({'tyrenumber':item["tyrenumber"],'curdate':item["curdate"],'iditemid':item["iditemid"],'genuino':item["genuino"],'itmalias':item["itmalias"],'itdunitcost':item["itdunitcost"]});
                          // print(collTyreNumber);
                          var dataItmeTyre = collTyreNumber;
                          if (dataItmeTyre.length <= 0) {
                            alert(globalScaffoldKey.currentContext!, 2,
                                "Item belum ada yang di pilih", "warning");
                          } else {
                            var dataFit = collTyreFit.where((x) =>
                                x['fittyreid'] ==
                                dataItmeTyre[0]['tyrenumber']);
                            var fitDesc = choices.collFitPost
                                .singleWhere((x) => x.value == selFitPostId);
                            if (dataFit.isEmpty) {
                              fnVHCID = txtVehicleId.text;
                              //print(fnVHCID);
                              collTyreFit.add({
                                "fittyreid": dataItmeTyre[0]['tyrenumber'],
                                "fitserialno": dataItmeTyre[0]['tyrenumber'],
                                "startdate": dataItmeTyre[0]['curdate'],
                                "tyrebrand": dataItmeTyre[0]['merk'],
                                "partname": dataItmeTyre[0]['partname'],
                                "tyrepattern": dataItmeTyre[0]['itmalias'],
                                "tyreprice": dataItmeTyre[0]['itdunitcost'],
                                "genuino": txtGenuino.text,
                                "fitpost": selFitPostId.toString(),
                                "fitpost_desc": fitDesc.title
                              });
                              setState(() {
                                txtGenuino.text = '';
                                selFitPostId = '';
                              });
                              //print(collTyreFit);
                              await Future.delayed(Duration(seconds: 1));
                              Navigator.of(context).pop(false);
                            } else {
                              alert(
                                  globalScaffoldKey.currentContext!,
                                  2,
                                  "Tyre Number ${dataItmeTyre[0]['tyrenumber']} tersebut sudah ada,silahkan gunakan yang lain",
                                  "warning");
                            }
                          }
                        }
                      }
                    } else {
                      alert(globalScaffoldKey.currentContext!, 0,
                          "Anda tidak dapat melakukan transaksi ini", "error");
                    }
                  },
                  style: ElevatedButton.styleFrom(
                      elevation: 0.0,
                      backgroundColor: primaryOrange,
                      padding:
                          EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                      textStyle:
                          TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                ),
                new ElevatedButton.icon(
                  icon: Icon(
                    Icons.save,
                    color: Colors.white,
                    size: 20.0,
                  ),
                  label: pmBtnLabel("Submit"),
                  onPressed: () async {
                    Navigator.of(context).pop(false);
                    var isOK = globals.akses_pages == null
                        ? globals.akses_pages
                        : globals.akses_pages.where((x) => x == "OP");
                    if (isOK != null) {
                      if (isOK.length > 0) {
                        //collTyreFit = [];
                        if (collTyreFit.length > 0) {
                          //collTyreFit.add({"genuino": txtGenuino.text,"fitpost": selFitPostId.toString()});
                          selFitPostName = '';
                          for (var i = 0; i < collTyreFit.length; i++) {
                            var fitArr = i == (collTyreFit.length - 1)
                                ? "${collTyreFit[i]['fittyreid']};${collTyreFit[i]['fitserialno']};${collTyreFit[i]['startdate']};${collTyreFit[i]['tyrebrand']};${collTyreFit[i]['tyrepattern']};${collTyreFit[i]['tyreprice']};${collTyreFit[i]['genuino']};${collTyreFit[i]['fitpost']}"
                                : "${collTyreFit[i]['fittyreid']};${collTyreFit[i]['fitserialno']};${collTyreFit[i]['startdate']};${collTyreFit[i]['tyrebrand']};${collTyreFit[i]['tyrepattern']};${collTyreFit[i]['tyreprice']};${collTyreFit[i]['genuino']};${collTyreFit[i]['fitpost']}<=>";
                            selFitPostName += fitArr;
                          }
                          is_edit_req = false;
                          saveRequestService(
                              'save',
                              'yes',
                              item["iditemid"],
                              item["tyrenumber"],
                              item["curdate"],
                              '',
                              item["merk"],
                              item["itmalias"],
                              item["itdunitcost"],
                              item["original_sn"]);
                        }
                      }
                    } else {
                      alert(globalScaffoldKey.currentContext!, 0,
                          "Anda tidak dapat melakukan transaksi ini", "error");
                    }
                  },
                  style: ElevatedButton.styleFrom(
                      elevation: 0.0,
                      backgroundColor: primaryOrange,
                      padding:
                          EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                      textStyle:
                          TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          );
        } else {
          alert(globalScaffoldKey.currentContext!, 2,
              "Item tyre Number sudah ada", "warning");
        }

        // showDialog(
        //     context: context,
        //     builder: (_) => new AlertDialog(
        //       shape: RoundedRectangleBorder(
        //           borderRadius:
        //           BorderRadius.all(
        //               Radius.circular(10.0))),
        //       content: Builder(
        //         builder: (context) {
        //           // Get available height and width of the build area of this widget. Make a choice depending on the size.
        //           var height = MediaQuery.of(context).size.height;
        //           var width = MediaQuery.of(context).size.width;
        //
        //           return Container(
        //             height: height - 10,
        //             width: width - 10,
        //             child: ,
        //           );
        //         },
        //       ),
        //     )
        // );
      },
      style: ElevatedButton.styleFrom(
          elevation: 0.0,
          backgroundColor: primaryOrange,
          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          textStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
    ));
  }

  Widget buildButtonAddBanFinish(BuildContext context, dynamic item) {
    txtGenuinoFinish.text = item["original_sn"] == null ||
            item["original_sn"] == '' ||
            item["original_sn"] == 'null'
        ? ''
        : item["original_sn"];
    return Expanded(
        child: ElevatedButton.icon(
      icon: Icon(
        Icons.save,
        color: Colors.white,
        size: 15.0,
      ),
      label: pmBtnLabel("Pilih"),
      onPressed: () async {
        Navigator.of(globalScaffoldKey.currentContext!).pop(false);
        fnFITTYREID = item['iditemid'];
        fnFITSERIALNO = item['tyrenumber'];
        fnSTARTDATE = item['curdate'];
        //fnSTARTKM = '0';
        fnTYREBRAND = item['merk'];
        fnTYREPATTERN = item['itmalias'];
        fnTYREPRICE = item['itdunitcost'];
        //fnGENUINENO = '';
        //fnFitPost = '';
        //fnWONUMBER='';
        await Future.delayed(Duration(seconds: 1));
        //print("${fnFITTYREID},${fnFITSERIALNO},${fnSTARTDATE},${fnSTARTKM},${fnTYREBRAND},${fnTYREPATTERN},${fnTYREPRICE},${fnGENUINENO},${fnFitPost},${fnWONUMBER}");
        showDialog(
          context: context,
          builder: (context) => new AlertDialog(
            scrollable: true,
            title: new Text('Information'),
            //content:
            //new Text("Save new request service?"),
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              //position
              mainAxisSize: MainAxisSize.min,
              // wrap content in flutter
              children: <Widget>[
                Container(
                  margin:
                      EdgeInsets.only(top: 5, bottom: 0.0, left: 10, right: 10),
                  child: Text("Tyre Number : ${item['tyrenumber']}",
                      style: TextStyle(color: Colors.black)),
                ),
                Container(
                  margin:
                      EdgeInsets.only(top: 5, bottom: 0.0, left: 10, right: 10),
                  child: Text(
                      "Part Name : ${item['partname']}- ${item['merk']}",
                      style: TextStyle(color: Colors.black)),
                ),
                Container(
                  margin: EdgeInsets.all(10.0),
                  child: TextField(
                    readOnly: false,
                    cursorColor: Colors.black,
                    style: TextStyle(color: Colors.grey.shade800),
                    controller: txtGenuinoFinish,
                    keyboardType: TextInputType.text,
                    decoration: new InputDecoration(
                      fillColor: Colors.yellow,
                      filled: true,
                      isDense: true,
                      labelText: "GENUINENO/ SN BAN",
                      contentPadding: EdgeInsets.all(5.0),
                    ),
                  ),
                ),
                SmartSelect<String>.single(
                  title: 'FIT POST',
                  selectedValue: selFitPostIdFinish,
                  onChange: (selected) {
                    setState(() => selFitPostIdFinish = selected.value);
                  },
                  choiceType: S2ChoiceType.radios,
                  choiceItems: choices.collFitPost,
                  modalType: S2ModalType.popupDialog,
                  modalHeader: false,
                  modalConfig: const S2ModalConfig(
                    style: S2ModalStyle(
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.all(Radius.circular(20.0)),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            actions: <Widget>[
              new ElevatedButton.icon(
                icon: Icon(
                  Icons.close,
                  color: Colors.white,
                  size: 20.0,
                ),
                label: pmBtnLabel("Close"),
                onPressed: () {
                  Navigator.of(context).pop(false);
                },
                style: ElevatedButton.styleFrom(
                    elevation: 0.0,
                    backgroundColor: Colors.red,
                    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                    textStyle:
                        TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
              ),
              new ElevatedButton.icon(
                icon: Icon(
                  Icons.save,
                  color: Colors.white,
                  size: 20.0,
                ),
                label: pmBtnLabel("Save"),
                onPressed: () async {
                  Navigator.of(context).pop(false);
                  var isOK = globals.akses_pages == null
                      ? globals.akses_pages
                      : globals.akses_pages.where((x) => x == "OP");
                  if (isOK != null) {
                    if (isOK.length > 0) {
                      fnGENUINENO = txtGenuinoFinish.text;
                      fnFitPost = selFitPostIdFinish;
                      //print("${fnFITTYREID},${fnFITSERIALNO},${fnSTARTDATE},${fnSTARTKM},${fnTYREBRAND},${fnTYREPATTERN},${fnTYREPRICE},${fnGENUINENO},${fnFitPost},${fnWONUMBER}");
                      saveFitPost();
                    }
                  } else {
                    alert(globalScaffoldKey.currentContext!, 0,
                        "Anda tidak dapat melakukan transaksi ini", "error");
                  }
                },
                style: ElevatedButton.styleFrom(
                    elevation: 0.0,
                    backgroundColor: primaryOrange,
                    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                    textStyle:
                        TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        );
      },
      style: ElevatedButton.styleFrom(
          elevation: 0.0,
          backgroundColor: primaryOrange,
          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          textStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
    ));
  }

  Widget buildButtonAddBanQC(BuildContext context, dynamic item) {
    txtGenuinoQC.text = item["original_sn"] == null ||
            item["original_sn"] == '' ||
            item["original_sn"] == 'null'
        ? ''
        : item["original_sn"];
    return Expanded(
        child: ElevatedButton.icon(
      icon: Icon(
        Icons.save,
        color: Colors.white,
        size: 15.0,
      ),
      label: pmBtnLabel("Pilih"),
      onPressed: () async {
        Navigator.of(globalScaffoldKey.currentContext!).pop(false);
        fnFITTYREID = item['iditemid'];
        fnFITSERIALNO = item['tyrenumber'];
        fnSTARTDATE = item['curdate'];
        //fnSTARTKM = '0';
        fnTYREBRAND = item['merk'];
        fnTYREPATTERN = item['itmalias'];
        fnTYREPRICE = item['itdunitcost'];
        //fnGENUINENO = '';
        //fnFitPost = '';
        //fnWONUMBER='';
        await Future.delayed(Duration(seconds: 1));
        //print("${fnFITTYREID},${fnFITSERIALNO},${fnSTARTDATE},${fnSTARTKM},${fnTYREBRAND},${fnTYREPATTERN},${fnTYREPRICE},${fnGENUINENO},${fnFitPost},${fnWONUMBER}");
        showDialog(
          context: context,
          builder: (context) => new AlertDialog(
            scrollable: true,
            title: new Text('Information'),
            //content:
            //new Text("Save new request service?"),
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              //position
              mainAxisSize: MainAxisSize.min,
              // wrap content in flutter
              children: <Widget>[
                Container(
                  margin:
                      EdgeInsets.only(top: 5, bottom: 0.0, left: 10, right: 10),
                  child: Text("Tyre Number : ${item['tyrenumber']}",
                      style: TextStyle(color: Colors.black)),
                ),
                Container(
                  margin:
                      EdgeInsets.only(top: 5, bottom: 0.0, left: 10, right: 10),
                  child: Text(
                      "Part Name : ${item['partname']}- ${item['merk']}",
                      style: TextStyle(color: Colors.black)),
                ),
                Container(
                  margin: EdgeInsets.all(10.0),
                  child: TextField(
                    readOnly: false,
                    cursorColor: Colors.black,
                    style: TextStyle(color: Colors.grey.shade800),
                    controller: txtGenuinoQC,
                    keyboardType: TextInputType.text,
                    decoration: new InputDecoration(
                      fillColor: Colors.yellow,
                      filled: true,
                      isDense: true,
                      labelText: "GENUINENO/ SN BAN",
                      contentPadding: EdgeInsets.all(5.0),
                    ),
                  ),
                ),
                SmartSelect<String>.single(
                  title: 'FIT POST',
                  selectedValue: selFitPostIdQC,
                  onChange: (selected) {
                    setState(() => selFitPostIdQC = selected.value);
                  },
                  choiceType: S2ChoiceType.radios,
                  choiceItems: choices.collFitPost,
                  modalType: S2ModalType.popupDialog,
                  modalHeader: false,
                  modalConfig: const S2ModalConfig(
                    style: S2ModalStyle(
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.all(Radius.circular(20.0)),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            actions: <Widget>[
              new ElevatedButton.icon(
                icon: Icon(
                  Icons.close,
                  color: Colors.white,
                  size: 20.0,
                ),
                label: pmBtnLabel("Close"),
                onPressed: () {
                  Navigator.of(context).pop(false);
                },
                style: ElevatedButton.styleFrom(
                    elevation: 0.0,
                    backgroundColor: Colors.red,
                    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                    textStyle:
                        TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
              ),
              new ElevatedButton.icon(
                icon: Icon(
                  Icons.save,
                  color: Colors.white,
                  size: 20.0,
                ),
                label: pmBtnLabel("Save"),
                onPressed: () async {
                  Navigator.of(context).pop(false);
                  var isOK = globals.akses_pages == null
                      ? globals.akses_pages
                      : globals.akses_pages.where((x) => x == "OP");
                  if (isOK != null) {
                    if (isOK.length > 0) {
                      fnGENUINENO = txtGenuinoQC.text;
                      fnFitPost = selFitPostIdQC;
                      //print("${fnFITTYREID},${fnFITSERIALNO},${fnSTARTDATE},${fnSTARTKM},${fnTYREBRAND},${fnTYREPATTERN},${fnTYREPRICE},${fnGENUINENO},${fnFitPost},${fnWONUMBER}");
                      saveFitPost();
                    }
                  } else {
                    alert(globalScaffoldKey.currentContext!, 0,
                        "Anda tidak dapat melakukan transaksi ini", "error");
                  }
                },
                style: ElevatedButton.styleFrom(
                    elevation: 0.0,
                    backgroundColor: primaryOrange,
                    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                    textStyle:
                        TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        );
      },
      style: ElevatedButton.styleFrom(
          elevation: 0.0,
          backgroundColor: primaryOrange,
          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          textStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
    ));
  }

  String listSRNumberOpnameDetail = '';
  String status_apr = '';
  String tab_name = '';
  String listOpnameVHCID = '';
  String item_id_apr = '';
  var service_typeid = '';
  var pm_merk = '';
  var pm_vhttype = '';
  var pm_locid = '';
  var nama_katalog = '';
  Widget buildButtonOpnameDetail(BuildContext context, dynamic item) {
    return Expanded(
        child: ElevatedButton.icon(
      icon: Icon(
        Icons.add,
        color: Colors.white,
        size: 15.0,
      ),
      label: pmBtnLabel("Add"),
      onPressed: () async {
        Navigator.of(globalScaffoldKey.currentContext!).pop(false);
        showDialog(
          context: context,
          builder: (context) => new AlertDialog(
            title: new Text('Information'),
            //content:
            //new Text("Save new request service?"),
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              //position
              mainAxisSize: MainAxisSize.min,
              // wrap content in flutter
              children: <Widget>[
                Container(
                  margin: EdgeInsets.all(10.0),
                  child: Text("Add data?"),
                ),
              ],
            ),
            actions: <Widget>[
              new ElevatedButton.icon(
                icon: Icon(
                  Icons.add,
                  color: Colors.white,
                  size: 20.0,
                ),
                label: pmBtnLabel("Add"),
                onPressed: () async {
                  Navigator.of(context).pop(false);
                  setState(() {
                    txtItemID.text = "";
                    txtPartName.text = "";
                    txtItemSize.text = "";
                    txtTypeID.text = "";
                    txtTypeAccess.text = "";
                    txtGenuineNoOpname.text = "";
                    txtOpnameMerk.text = "";
                    txtOpnameWONUMBER.text = listSRNumberOpnameDetail;
                    txtOpnameVHCID.text = listOpnameVHCID;
                    print(item[0]['id_header']);
                    id_header = int.parse(item[0]['id_header'].toString());
                    item_id_apr = item[0]['item_id'].toString();
                    //txtItemID.text = item_id_apr;
                    METHOD_DETAIL = 'OPNAME';
                    status_apr = 'APR';
                  });
                  _openSrTab('SR_TAB_OPNAME');
                },
                style: ElevatedButton.styleFrom(
                    elevation: 0.0,
                    backgroundColor: primaryOrange,
                    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                    textStyle:
                        TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
              ),
              new ElevatedButton.icon(
                icon: Icon(
                  Icons.close,
                  color: Colors.white,
                  size: 20.0,
                ),
                label: pmBtnLabel("Close"),
                onPressed: () async {
                  Navigator.of(context).pop(false);
                },
                style: ElevatedButton.styleFrom(
                    elevation: 0.0,
                    backgroundColor: Colors.orangeAccent,
                    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                    textStyle:
                        TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        );
      },
      style: ElevatedButton.styleFrom(
          elevation: 0.0,
          backgroundColor: primaryOrange,
          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          textStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
    ));
  }

  Widget buildButtonDeleteBan(BuildContext context, dynamic item) {
    return Expanded(
        child: ElevatedButton.icon(
      icon: Icon(
        Icons.delete,
        color: Colors.white,
        size: 15.0,
      ),
      label: pmBtnLabel("Delete"),
      onPressed: () async {
        Navigator.of(globalScaffoldKey.currentContext!).pop(false);
        showDialog(
          context: context,
          builder: (context) => new AlertDialog(
            title: new Text('Information'),
            //content:
            //new Text("Save new request service?"),
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              //position
              mainAxisSize: MainAxisSize.min,
              // wrap content in flutter
              children: <Widget>[
                Container(
                  margin: EdgeInsets.all(10.0),
                  child: Text("Delete this data?"),
                ),
              ],
            ),
            actions: <Widget>[
              new ElevatedButton.icon(
                icon: Icon(
                  Icons.delete,
                  color: Colors.white,
                  size: 20.0,
                ),
                label: pmBtnLabel("Delete Ban"),
                onPressed: () async {
                  //Navigator.of(context).pop(false);
                  var isOK = globals.akses_pages == null
                      ? globals.akses_pages
                      : globals.akses_pages.where((x) => x == "OP");
                  if (isOK != null) {
                    if (isOK.length > 0) {
                      collTyreFit.removeWhere((x) =>
                          x['genuino'] == item['genuino'] &&
                          x['fitpost'] == item['fitpost']);
                      var isExists = collTyreFit.where((x) =>
                          x['genuino'] == item['genuino'] &&
                          x['fitpost'] == item['fitpost']);
                      //print(item);
                      collTyreNumber.removeWhere(
                          (x) => x['tyrenumber'] == item['fittyreid']);
                      //print(collTyreNumber.length);
                      //print(collTyreFit.length);
                      if (isExists.length > 0) {
                        alert(globalScaffoldKey.currentContext!, 0,
                            "Gagal delete this row", "error");
                      } else {
                        Navigator.of(context).pop(false);
                        alert(globalScaffoldKey.currentContext!, 1,
                            "Delete this row success", "success");
                      }
                    }
                  } else {
                    alert(globalScaffoldKey.currentContext!, 0,
                        "Anda tidak dapat melakukan transaksi ini", "error");
                  }
                },
                style: ElevatedButton.styleFrom(
                    elevation: 0.0,
                    backgroundColor: Colors.orangeAccent,
                    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                    textStyle:
                        TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
              ),
              new ElevatedButton.icon(
                icon: Icon(
                  Icons.save,
                  color: Colors.white,
                  size: 20.0,
                ),
                label: pmBtnLabel("Close"),
                onPressed: () async {
                  Navigator.of(context).pop(false);
                },
                style: ElevatedButton.styleFrom(
                    elevation: 0.0,
                    backgroundColor: Colors.orangeAccent,
                    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                    textStyle:
                        TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        );
      },
      style: ElevatedButton.styleFrom(
          elevation: 0.0,
          backgroundColor: primaryOrange,
          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          textStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
    ));
  }

  Widget buildButtonDeleteDetailOpname(dynamic item) {
    return Container(
        child: Row(
      children: <Widget>[
        Expanded(
            child: ElevatedButton.icon(
          icon: Icon(
            Icons.remove_circle,
            color: Colors.white,
            size: 15.0,
          ),
          label: pmBtnLabel("Delete"),
          onPressed: () async {
            Navigator.of(globalScaffoldKey.currentContext!).pop(false);
            showDialog(
              context: context,
              builder: (context) => new AlertDialog(
                title: new Text('Information'),
                //content:
                //new Text("Save new request service?"),
                content: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  //position
                  mainAxisSize: MainAxisSize.min,
                  // wrap content in flutter
                  children: <Widget>[
                    Container(
                      margin: EdgeInsets.all(10.0),
                      child: Text("Delete this data ?"),
                    ),
                  ],
                ),
                actions: <Widget>[
                  new ElevatedButton.icon(
                    icon: Icon(
                      Icons.save,
                      color: Colors.white,
                      size: 20.0,
                    ),
                    label: pmBtnLabel("Submit"),
                    onPressed: () async {
                      Navigator.of(context).pop(false);
                      setState(() {
                        var idheader = int.parse(item['id_header'].toString());
                        var iddetail = int.parse(item['id_detail'].toString());
                        print(idheader);
                        print(iddetail);
                        DeleteOpnameSrDetail(idheader, iddetail,
                            item['vhcid']?.toString() ?? '');
                      });
                    },
                    style: ElevatedButton.styleFrom(
                        elevation: 0.0,
                        backgroundColor: primaryOrange,
                        padding:
                            EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                        textStyle: TextStyle(
                            fontSize: 10, fontWeight: FontWeight.bold)),
                  ),
                  new ElevatedButton.icon(
                    icon: Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 20.0,
                    ),
                    label: pmBtnLabel("Close"),
                    onPressed: () async {
                      Navigator.of(context).pop(false);
                    },
                    style: ElevatedButton.styleFrom(
                        elevation: 0.0,
                        backgroundColor: Colors.orangeAccent,
                        padding:
                            EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                        textStyle: TextStyle(
                            fontSize: 10, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            );
          },
          style: ElevatedButton.styleFrom(
              elevation: 0.0,
              backgroundColor: Colors.orangeAccent,
              padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              textStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
        ))
      ],
    ));
  }

  Widget buildButtonCancelBan(BuildContext context) {
    return Expanded(
        child: ElevatedButton.icon(
      icon: Icon(
        Icons.cancel,
        color: Colors.white,
        size: 15.0,
      ),
      label: pmBtnLabel("Cancel"),
      onPressed: () async {
        listItemApprove = [];
        dummylistBanTms = [];
        txtWodCloseNotes.text = "";
        txtGenuino.text = "";
        Navigator.of(globalScaffoldKey.currentContext!).pop(false);
      },
      style: ElevatedButton.styleFrom(
          elevation: 0.0,
          backgroundColor: Colors.orangeAccent,
          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          textStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
    ));
  }

  Widget buildButtonCancelBanQC(BuildContext context) {
    return Expanded(
        child: ElevatedButton.icon(
      icon: Icon(
        Icons.cancel,
        color: Colors.white,
        size: 15.0,
      ),
      label: pmBtnLabel("Cancel"),
      onPressed: () async {
        listItemApprove = [];
        dummylistBanTmsQC = [];
        txtWodCloseNotesQC.text = "";
        txtGenuino.text = "";
        Navigator.of(globalScaffoldKey.currentContext!).pop(false);
      },
      style: ElevatedButton.styleFrom(
          elevation: 0.0,
          backgroundColor: Colors.orangeAccent,
          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          textStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
    ));
  }

  Widget _buildDListTempBan(dynamic item, int index) {
    return _pmListCard(
      title: "GenuineNo : ${_s(item['genuino'])}",
      rows: [
        _kv('Tyre Number', _s(item['fittyreid'])),
        _kv('Partname', _s(item['partname'])),
        _kv('Item Alias/Merk',
            '${_s(item['tyrepattern'])} / ${_s(item['tyrebrand'])}'),
        _kv('ID FitPOST', _s(item['fitpost'])),
        _kv('FitPOST Desc.', _s(item['fitpost_desc'])),
      ],
      actions: buildButtonDeleteBan(context, item),
    );
  }

  Widget _buildDListTempOpnameDetails(dynamic item, int index) {
    return _pmListCard(
      compact: true,
      title: "Item ID : ${_s(item['item_id'])}",
      rows: [
        _kv("Partname", _s(item['part_name']), dense: true),
        _kv("Type", _s(item['type']), dense: true),
        _kv("Merk", _s(item['merk']), dense: true),
        _kv("Quantity Stock Akhir", _s(item['quantity']), dense: true),
        _kv("ID ACCESS", _s(item['accessories']), dense: true),
        _kv("UOM", _s(item['uom_id']), dense: true),
        _kv("ITEM SIZE", _s(item['item_size']), dense: true),
        _kv("VHTID", _s(item['vhtid']), dense: true),
      ],
      actions: buildButtonDeleteDetailOpname(item),
    );
  }

  Widget _buildDListBanTms(dynamic item, int index) {
    return _pmListCard(
      title: "Tyre Number : ${_s(item['tyrenumber'])}",
      rows: [
        _kv('ID ItemID', _s(item['iditemid'])),
        _kv('PartName', _s(item['partname'])),
        _kv('Genuino', _s(item['genuino'])),
        _kv('Merk', _s(item['merk'])),
        _kv('Item Alias', _s(item['itmalias'])),
        _kv('ID Unit Cost', _s(item['itdunitcost'])),
        _kv('Original SN', _s(item['original_sn'])),
        _kv('WH', _s(item['wh'])),
      ],
      actions: buildButtonAddBan(context, item),
    );
  }

//PROSESS
  Widget _buildDListTyreFitDetailFinish(dynamic item, int index) {
    return Card(
      elevation: 8.0,
      margin: new EdgeInsets.symmetric(horizontal: 2.0, vertical: 2.0),
      child: Column(
        children: <Widget>[
          Container(
            width: MediaQuery.of(globalScaffoldKey.currentContext!).size.width,
            decoration: BoxDecoration(color: Color.fromRGBO(230, 232, 238, .9)),
            child: Container(
              child: ListTile(
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 10.0, vertical: 10.0),
                title: Text(
                  "VHCID : ${item['vhcid']}",
                  style: TextStyle(
                      color: Colors.black, fontWeight: FontWeight.bold),
                ),
                subtitle: Wrap(children: <Widget>[
                  Text("ItemID : ${item['item_id']}",
                      style: TextStyle(color: Colors.black)),
                  Divider(
                    color: Colors.transparent,
                    height: 0,
                  ),
                  Text("PartName : ${item['partname']}",
                      style: TextStyle(color: Colors.black)),
                  Divider(
                    color: Colors.transparent,
                    height: 0,
                  ),
                  Text("Genuino: ${item['genuineno']}",
                      style: TextStyle(color: Colors.black)),
                  Divider(
                    color: Colors.transparent,
                    height: 0,
                  ),
                  Text("Merk: ${item['merk']}",
                      style: TextStyle(color: Colors.black)),
                  Divider(
                    color: Colors.transparent,
                    height: 0,
                  ),
                  Text("IDAccess: ${item['idaccess']}",
                      style: TextStyle(color: Colors.black)),
                  Divider(
                    color: Colors.transparent,
                    height: 0,
                  ),
                  Text("Status Item: ${item['status_item']}",
                      style: TextStyle(color: Colors.black)),
                  Divider(
                    color: Colors.transparent,
                    height: 0,
                  ),
                  Text("QTY: ${item['qty']}",
                      style: TextStyle(color: Colors.black)),
                  Divider(
                    color: Colors.transparent,
                    height: 0,
                  )
                ]),
                // trailing: Icon(Icons.keyboard_arrow_right,
                //     color: Colors.black, size: 30.0)
              ),
            ),
          ),
          Container(
            width: MediaQuery.of(context).size.width,
            padding: EdgeInsets.all(10.0),
            decoration: BoxDecoration(color: Color.fromRGBO(230, 232, 238, .9)),
            child: Container(
              child: Row(children: <Widget>[
                buildDeleteProses(context, item),
                SizedBox(
                  width: 5,
                ),
                Expanded(
                    child: ElevatedButton.icon(
                  icon: Icon(
                    Icons.close,
                    color: Colors.white,
                    size: 15.0,
                  ),
                  label: pmBtnLabel("Close"),
                  onPressed: () async {
                    Navigator.of(globalScaffoldKey.currentContext!).pop(false);
                  },
                  style: ElevatedButton.styleFrom(
                      elevation: 0.0,
                      backgroundColor: Colors.orangeAccent,
                      padding:
                          EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                      textStyle:
                          TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                )),
                SizedBox(
                  width: 5,
                ),
                Expanded(
                    child: ElevatedButton.icon(
                  icon: Icon(
                    Icons.close,
                    color: Colors.white,
                    size: 15.0,
                  ),
                  label: pmBtnLabel("Edit"),
                  onPressed: () async {
                    print('Edit Proses');
                    Navigator.of(globalScaffoldKey.currentContext!).pop(false);
                    var item_id_edit = "${item['item_id']}";
                    var id_detail = "${item['id_detail']}";
                    setState(() {
                      selStatusItemEditProses = item['status_item'];
                      txtOpnameQtyEditProses.text = item['qty'];
                    });
                    showDialog(
                        context: context,
                        builder: (BuildContext context) {
                          return AlertDialog(
                            title: Text('Update Detail Item'),
                            content: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              //position
                              mainAxisSize: MainAxisSize.min,
                              // wrap content in flutter
                              children: <Widget>[
                                Container(
                                  margin: EdgeInsets.only(
                                      left: 10, top: 10, right: 10, bottom: 10),
                                  child: TextField(
                                    readOnly: false,
                                    cursorColor: Colors.black,
                                    style:
                                        TextStyle(color: Colors.grey.shade800),
                                    controller: txtOpnameQtyEditProses,
                                    keyboardType: TextInputType.number,
                                    decoration: new InputDecoration(
                                      //fillColor: Colors.black12,
                                      filled: true,
                                      labelText: 'QTY',
                                      isDense: true,
                                      contentPadding: EdgeInsets.all(2.0),
                                    ),
                                  ),
                                ),
                                SmartSelect<String>.single(
                                  title: 'Status Item',
                                  selectedValue: selStatusItemEditProses,
                                  onChange: (selected) {
                                    setState(() => selStatusItemEditProses =
                                        selected.value);
                                  },
                                  choiceType: S2ChoiceType.radios,
                                  choiceItems: choices.collStatusItemOpname,
                                  modalType: S2ModalType.popupDialog,
                                  modalHeader: false,
                                  modalConfig: const S2ModalConfig(
                                    style: S2ModalStyle(
                                      elevation: 3,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.all(
                                            Radius.circular(20.0)),
                                      ),
                                    ),
                                  ),
                                ),
                                Container(
                                  width: MediaQuery.of(context).size.width,
                                  padding: EdgeInsets.all(10.0),
                                  decoration: BoxDecoration(
                                      color: Color.fromRGBO(230, 232, 238, .9)),
                                  child: Container(
                                    child: Row(children: <Widget>[
                                      Expanded(
                                          child: ElevatedButton.icon(
                                        icon: Icon(
                                          Icons.close,
                                          color: Colors.white,
                                          size: 15.0,
                                        ),
                                        label: pmBtnLabel("Close"),
                                        onPressed: () async {
                                          Navigator.of(globalScaffoldKey
                                                  .currentContext!)
                                              .pop(false);
                                        },
                                        style: ElevatedButton.styleFrom(
                                            elevation: 0.0,
                                            backgroundColor:
                                                Colors.orangeAccent,
                                            padding: EdgeInsets.symmetric(
                                                horizontal: 10, vertical: 10),
                                            textStyle: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.bold)),
                                      )),
                                      SizedBox(
                                        width: 5,
                                      ),
                                      Expanded(
                                          child: ElevatedButton.icon(
                                        icon: Icon(
                                          Icons.close,
                                          color: Colors.white,
                                          size: 15.0,
                                        ),
                                        label: pmBtnLabel("Update"),
                                        onPressed: () async {
                                          print('Edit Proses');
                                          Navigator.of(globalScaffoldKey
                                                  .currentContext!)
                                              .pop(false);
                                          //print(id_detail);
                                          //print(item_id_edit);
                                          UpdateDetailProses(
                                              id_detail, item_id_edit);
                                        },
                                        style: ElevatedButton.styleFrom(
                                            elevation: 0.0,
                                            backgroundColor:
                                                Colors.orangeAccent,
                                            padding: EdgeInsets.symmetric(
                                                horizontal: 10, vertical: 10),
                                            textStyle: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.bold)),
                                      ))
                                    ]),
                                  ),
                                ),
                              ],
                            ),
                          );
                        });
                  },
                  style: ElevatedButton.styleFrom(
                      elevation: 0.0,
                      backgroundColor: const Color.fromARGB(255, 223, 103, 5),
                      padding:
                          EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                      textStyle:
                          TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                ))
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _kvItemDetail(String label, String val) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 3.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 85,
            child: Text(
              label,
              style: const TextStyle(fontSize: 12, color: Colors.black54),
            ),
          ),
          const Text(": ",
              style: TextStyle(fontSize: 12, color: Colors.black54)),
          Expanded(
            child: Text(
              val,
              style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDListTyreFitDetailQC(dynamic item, int index) {
    final vhcid = (item['vhcid'] ?? '-').toString();
    final itemid = (item['itemid'] ?? item['item_id'] ?? '-').toString();
    final partname = (item['partname'] ?? '-').toString();
    final genuineno = (item['genuineno'] ?? '-').toString();
    final merk = (item['merk'] ?? '-').toString();
    final idaccess = (item['idaccess'] ?? '-').toString();
    final status_item = (item['status_item'] ?? 'OK').toString();
    final qty = (item['qty'] ?? '0').toString();
    final isOk = status_item.toUpperCase() == 'OK';

    return Card(
      elevation: 2.0,
      margin: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 5.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: [
                Icon(Icons.directions_car, color: primaryOrange, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    "VHCID : $vhcid",
                    style: const TextStyle(
                        color: Colors.black87,
                        fontWeight: FontWeight.bold,
                        fontSize: 14),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: isOk ? Colors.green.shade50 : Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color:
                          isOk ? Colors.green.shade300 : Colors.orange.shade300,
                    ),
                  ),
                  child: Text(
                    status_item,
                    style: TextStyle(
                      color:
                          isOk ? Colors.green.shade800 : Colors.orange.shade800,
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 16),
            _kvItemDetail("ItemID", itemid),
            _kvItemDetail("Partname", partname),
            _kvItemDetail("Genuino", genuineno),
            _kvItemDetail("Merk", merk),
            _kvItemDetail("ID Access", idaccess),
            _kvItemDetail("Status Item", status_item),
            _kvItemDetail("QTY", qty),
            const SizedBox(height: 10),
            Container(
              width: MediaQuery.of(context).size.width,
              padding: const EdgeInsets.all(6.0),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8.0),
              ),
              child: Row(children: <Widget>[
                //buildDeleteQC(context, item),
                const SizedBox(width: 5),
                Expanded(
                    child: ElevatedButton.icon(
                  icon: const Icon(
                    Icons.close,
                    color: Colors.white,
                    size: 15.0,
                  ),
                  label: pmBtnLabel("Close"),
                  onPressed: () async {
                    Navigator.of(globalScaffoldKey.currentContext!).pop(false);
                  },
                  style: ElevatedButton.styleFrom(
                      elevation: 0.0,
                      backgroundColor: Colors.redAccent,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 10),
                      textStyle: const TextStyle(
                          fontSize: 12, fontWeight: FontWeight.bold)),
                )),
                const SizedBox(width: 5),
                // Expanded(
                //     child: ElevatedButton.icon(
                //   icon: const Icon(
                //     Icons.edit,
                //     color: Colors.white,
                //     size: 15.0,
                //   ),
                //   label: pmBtnLabel("Edit"),
                //   onPressed: () async {
                //     print('Edit QC');
                //     Navigator.of(globalScaffoldKey.currentContext!).pop(false);
                //     var item_id_edit =
                //         "${item['itemid'] ?? item['item_id'] ?? ''}";
                //     var id_detail = "${item['id_detail'] ?? item['id'] ?? ''}";
                //     setState(() {
                //       selStatusItemEditProses = item['status_item'];
                //       txtOpnameQtyEditProses.text =
                //           (item['qty'] ?? '0').toString();
                //     });
                //     showDialog(
                //         context: context,
                //         builder: (BuildContext context) {
                //           return AlertDialog(
                //             title: Text('Update Detail Item'),
                //             content: Column(
                //               crossAxisAlignment: CrossAxisAlignment.stretch,
                //               //position
                //               mainAxisSize: MainAxisSize.min,
                //               // wrap content in flutter
                //               children: <Widget>[
                //                 Container(
                //                   margin: EdgeInsets.only(
                //                       left: 10, top: 10, right: 10, bottom: 10),
                //                   child: TextField(
                //                     readOnly: false,
                //                     cursorColor: Colors.black,
                //                     style:
                //                         TextStyle(color: Colors.grey.shade800),
                //                     controller: txtOpnameQtyEditProses,
                //                     keyboardType: TextInputType.number,
                //                     decoration: new InputDecoration(
                //                       //fillColor: Colors.black12,
                //                       filled: true,
                //                       labelText: 'QTY',
                //                       isDense: true,
                //                       contentPadding: EdgeInsets.all(2.0),
                //                     ),
                //                   ),
                //                 ),
                //                 SmartSelect<String>.single(
                //                   title: 'Status Item 2',
                //                   selectedValue: selStatusItemEditQC,
                //                   onChange: (selected) {
                //                     setState(() =>
                //                         selStatusItemEditQC = selected.value);
                //                   },
                //                   choiceType: S2ChoiceType.radios,
                //                   choiceItems: choices.collStatusItemOpname,
                //                   modalType: S2ModalType.popupDialog,
                //                   modalHeader: false,
                //                   modalConfig: const S2ModalConfig(
                //                     style: S2ModalStyle(
                //                       elevation: 3,
                //                       shape: RoundedRectangleBorder(
                //                         borderRadius: BorderRadius.all(
                //                             Radius.circular(20.0)),
                //                       ),
                //                     ),
                //                   ),
                //                 ),
                //                 Container(
                //                   width: MediaQuery.of(context).size.width,
                //                   padding: EdgeInsets.all(10.0),
                //                   decoration: BoxDecoration(
                //                       color: Color.fromRGBO(230, 232, 238, .9)),
                //                   child: Container(
                //                     child: Row(children: <Widget>[
                //                       Expanded(
                //                           child: ElevatedButton.icon(
                //                         icon: Icon(
                //                           Icons.close,
                //                           color: Colors.white,
                //                           size: 15.0,
                //                         ),
                //                         label: pmBtnLabel("Close"),
                //                         onPressed: () async {
                //                           Navigator.of(globalScaffoldKey
                //                                   .currentContext!)
                //                               .pop(false);
                //                         },
                //                         style: ElevatedButton.styleFrom(
                //                             elevation: 0.0,
                //                             backgroundColor:
                //                                 Colors.orangeAccent,
                //                             padding: EdgeInsets.symmetric(
                //                                 horizontal: 10, vertical: 10),
                //                             textStyle: TextStyle(
                //                                 fontSize: 12,
                //                                 fontWeight: FontWeight.bold)),
                //                       )),
                //                       SizedBox(
                //                         width: 5,
                //                       ),
                //                       Expanded(
                //                           child: ElevatedButton.icon(
                //                         icon: Icon(
                //                           Icons.close,
                //                           color: Colors.white,
                //                           size: 15.0,
                //                         ),
                //                         label: pmBtnLabel("Update"),
                //                         onPressed: () async {
                //                           print('Edit Proses');
                //                           Navigator.of(globalScaffoldKey
                //                                   .currentContext!)
                //                               .pop(false);
                //                           //print(id_detail);
                //                           //print(item_id_edit);
                //                           UpdateDetailQC(
                //                               id_detail, item_id_edit);
                //                         },
                //                         style: ElevatedButton.styleFrom(
                //                             elevation: 0.0,
                //                             backgroundColor:
                //                                 Colors.orangeAccent,
                //                             padding: EdgeInsets.symmetric(
                //                                 horizontal: 10, vertical: 10),
                //                             textStyle: TextStyle(
                //                                 fontSize: 12,
                //                                 fontWeight: FontWeight.bold)),
                //                       ))
                //                     ]),
                //                   ),
                //                 ),
                //               ],
                //             ),
                //           );
                //         });
                //   },
                //   style: ElevatedButton.styleFrom(
                //       elevation: 0.0,
                //       backgroundColor: Colors.orangeAccent,
                //       padding:
                //           EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                //       textStyle:
                //           TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                // ))
              ]),
            ),
          ],
        ),
      ),
    );
  } //

  Widget _buildDListDetailOpname(dynamic item, int index) {
    return _pmListCard(
      compact: true,
      title:
          "Katalog : ${_katalogTitleOf((item['katalog'] ?? item['itpid'] ?? '').toString())}",
      rows: [
        _kv("ItemID", _s(item['itemid']), dense: true),
        _kv("TypID", _s(item['idtype']), dense: true),
        _kv("Genuino", _s(item['genuineno']), dense: true),
        _kv("Merk", _s(item['merk']), dense: true),
        _kv("Partname", _s(item['partname']), dense: true),
        _kv("Item Size", _s(item['item_size']), dense: true),
        _kv("QTY", _s(item['qty']), dense: true),
      ],
      actions: Row(
        children: [
          buildDeleteOpnameDetail(context, item),
          const SizedBox(width: 8),
          _pmBtn(
            icon: Icons.close,
            label: "Close",
            color: accentOrange,
            onPressed: () {
              Navigator.of(context, rootNavigator: true).pop(false);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDListDetailOpnameSr(dynamic item, int index) {
    return _pmListCard(
      compact: true,
      title: "SR Number : ${_s(item['srnumber'])}",
      rows: [
        _kv("SR DateTime", _fmtDt(item['requestdate']), dense: true),
        _kv("VHCID", _s(item['vhcid']), dense: true),
        _kv("LOCID", _s(item['srlocid']), dense: true),
        _kv("DRV. NAME", _s(item['drvname']), dense: true),
        _kv("NOTES", _s(item['srnotes']), dense: true),
      ],
      actions: Row(
        children: [
          _pmBtn(
            icon: Icons.add_circle_outline,
            label: "Add",
            color: primaryOrange,
            onPressed: () async {
              Navigator.of(context, rootNavigator: true).pop(false);
              service_typeid = item['srtypeid']?.toString() ?? '';
              pm_locid = item['srlocid']?.toString() ?? '';
              txtOpnameVHCID.text = item['vhcid'].toString();
              txtOpnameWONUMBER.text = item['srnumber'].toString();
              wonumberopname = item['wodwonbr']?.toString() ?? '';
              srnumberopname = item['srnumber']?.toString() ?? '';
              pm_merk = '';
              pm_vhttype = '';
              if (service_typeid == "PM1" ||
                  service_typeid == "PM2" ||
                  service_typeid == "PM3") {
                pm_merk = item['manufacturer']?.toString() ?? '';
                pm_vhttype = item['vhttype']?.toString() ?? '';
              }
              await getMenuKatalog();
              showDialog(
                context: context,
                builder: (context) => pmAlertDialog(
                  title: 'Information',
                  content: const Text("Save Opname ?"),
                  actions: [
                    ElevatedButton.icon(
                      icon:
                          const Icon(Icons.save, color: Colors.white, size: 16),
                      label: pmBtnLabel("Save Opname"),
                      style: pmBtnStyle(primaryOrange),
                      onPressed: () async {
                        Navigator.of(context, rootNavigator: true).pop(false);
                        createOpname();
                      },
                    ),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.close,
                          color: Colors.white, size: 16),
                      label: pmBtnLabel("Close"),
                      style: pmBtnStyle(accentOrange),
                      onPressed: () async {
                        Navigator.of(context, rootNavigator: true).pop(false);
                        setState(() {
                          wonumberopname = "";
                          txtOpnameVHCID.text = "";
                        });
                      },
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(width: 8),
          _pmBtn(
            icon: Icons.close,
            label: "Close",
            color: accentOrange,
            onPressed: () {
              Navigator.of(context, rootNavigator: true).pop(false);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDListDetailItem(dynamic item, int index) {
    return _pmListCard(
      compact: true,
      title: "Item ID : ${_s(item['item_id'])}",
      rows: [
        _kv("Partname", _s(item['part_name']), dense: true),
        _kv("Type", _s(item['type']), dense: true),
        _kv("Merk", _s(item['merk']), dense: true),
        _kv("Quantity Stock Akhir", _s(item['quantity']), dense: true),
        _kv("ID ACCESS", _s(item['accessories']), dense: true),
        _kv("UOM", _s(item['uom_id']), dense: true),
        _kv("ITEM SIZE", _s(item['item_size']), dense: true),
        _kv("VHTID", _s(item['vhtid']), dense: true),
      ],
      actions: Row(
        children: [
          _pmBtn(
            icon: Icons.check_circle_outline,
            label: "Pilih",
            color: primaryOrange,
            onPressed: () {
              Navigator.of(context, rootNavigator: true).pop(false);
              _applySparepartSelection(item);
            },
          ),
          const SizedBox(width: 8),
          _pmBtn(
            icon: Icons.close,
            label: "Close",
            color: accentOrange,
            onPressed: () {
              Navigator.of(context, rootNavigator: true).pop(false);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDListDetailMechanicProses(dynamic item, int index) {
    return _pmListCard(
      compact: true,
      title: "WOD : ${_s(item['wodwonbr'])}",
      rows: [
        _kv("WOD Number", (item['wodwonbr'] ?? '').toString(), dense: true),
        _kv("MechanicID", (item['mechanicid'] ?? '').toString(), dense: true),
        _kv("MechanicName", (item['mechanicname'] ?? '').toString(),
            dense: true),
        _kv("Start Date", _fmtDt(item['startdate']), dense: true),
        _kv("Start Note", (item['start_notes'] ?? '').toString(), dense: true),
        _kv("Stop Date", _fmtDt(item['stopdate']), dense: true),
        _kv("Stop Note", (item['stop_notes'] ?? '').toString(), dense: true),
      ],
    );
  }

  Widget _buildDListTyreFit(dynamic item, int index) {
    return Card(
      elevation: 8.0,
      margin: new EdgeInsets.symmetric(horizontal: 2.0, vertical: 2.0),
      child: Column(
        children: <Widget>[
          Container(
            width: MediaQuery.of(globalScaffoldKey.currentContext!).size.width,
            decoration: BoxDecoration(color: Color.fromRGBO(230, 232, 238, .9)),
            child: Container(
              child: ListTile(
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 10.0, vertical: 10.0),
                title: Text(
                  "Tyre Number : ${item['tyrenumber']}",
                  style: TextStyle(
                      color: Colors.black, fontWeight: FontWeight.bold),
                ),
                subtitle: Wrap(children: <Widget>[
                  Text("ID ItemID : ${item['iditemid']}",
                      style: TextStyle(color: Colors.black)),
                  Divider(
                    color: Colors.transparent,
                    height: 0,
                  ),
                  Text("PartName : ${item['partname']}",
                      style: TextStyle(color: Colors.black)),
                  Divider(
                    color: Colors.transparent,
                    height: 0,
                  ),
                  Text("Genuino: ${item['genuino']}",
                      style: TextStyle(color: Colors.black)),
                  Divider(
                    color: Colors.transparent,
                    height: 0,
                  ),
                  Text("Merk: ${item['merk']}",
                      style: TextStyle(color: Colors.black)),
                  Divider(
                    color: Colors.transparent,
                    height: 0,
                  ),
                  Text("Item Alias: ${item['itmalias']}",
                      style: TextStyle(color: Colors.black)),
                  Divider(
                    color: Colors.transparent,
                    height: 0,
                  ),
                  Text("ID Unit Cost: ${item['itdunitcost']}",
                      style: TextStyle(color: Colors.black)),
                  Divider(
                    color: Colors.transparent,
                    height: 0,
                  ),
                  Text("Original SN: ${item['original_sn']}",
                      style: TextStyle(color: Colors.black)),
                  Divider(
                    color: Colors.transparent,
                    height: 0,
                  ),
                  Text("WH: ${item['wh']}",
                      style: TextStyle(color: Colors.black)),
                  Divider(
                    color: Colors.transparent,
                    height: 0,
                  ),
                ]),
                // trailing: Icon(Icons.keyboard_arrow_right,
                //     color: Colors.black, size: 30.0)
              ),
            ),
          ),
          Container(
            width: MediaQuery.of(context).size.width,
            padding: EdgeInsets.all(10.0),
            decoration: BoxDecoration(color: Color.fromRGBO(230, 232, 238, .9)),
            child: Container(
              child: Row(children: <Widget>[buildDeleteTyreFit(context, item)]),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildDeleteTyreFit(BuildContext context, dynamic item) {
    return Expanded(
        child: ElevatedButton.icon(
      icon: Icon(
        Icons.cancel,
        color: Colors.white,
        size: 15.0,
      ),
      label: pmBtnLabel("Delete"),
      onPressed: () async {
        Navigator.of(globalScaffoldKey.currentContext!).pop(false);
        showDialog(
          context: globalScaffoldKey.currentContext!,
          builder: (context) => new AlertDialog(
            title: new Text('Information'),
            content: new Text("Delete this data?"),
            actions: <Widget>[
              new ElevatedButton.icon(
                icon: Icon(
                  Icons.close,
                  color: Colors.white,
                  size: 24.0,
                ),
                label: pmBtnLabel("Close"),
                onPressed: () async {
                  //Navigator.of(globalScaffoldKey.currentContext!).pop(false);
                  Navigator.of(globalScaffoldKey.currentContext!).pop(false);
                },
                style: ElevatedButton.styleFrom(
                    elevation: 0.0,
                    backgroundColor: Colors.redAccent,
                    padding: EdgeInsets.symmetric(horizontal: 5, vertical: 0),
                    textStyle:
                        TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              ),
              new ElevatedButton.icon(
                icon: Icon(
                  Icons.delete,
                  color: Colors.white,
                  size: 24.0,
                ),
                label: pmBtnLabel("Delete"),
                onPressed: () async {
                  print('show');
                  Navigator.of(globalScaffoldKey.currentContext!).pop(false);
                  //await Future.delayed(Duration(milliseconds: 1));
                  print(item['wonumber']);
                  print(item['id']);
                  if (item['id'] == '' || item['id'] == null) {
                    alert(globalScaffoldKey.currentContext!, 2,
                        "Id tidak boleh kosong", "warning");
                  } else if (item['wonumber'] == '' ||
                      item['wonumber'] == null) {
                    alert(globalScaffoldKey.currentContext!, 2,
                        "WO NUMBER tidak boleh kosong", "warning");
                  } else {
                    await DeleteTyreFit(true, item['wonumber'], item['id']);
                  }
                },
                style: ElevatedButton.styleFrom(
                    elevation: 0.0,
                    backgroundColor: primaryOrange,
                    padding: EdgeInsets.symmetric(horizontal: 5, vertical: 0),
                    textStyle:
                        TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        );
      },
      style: ElevatedButton.styleFrom(
          elevation: 0.0,
          backgroundColor: Colors.orangeAccent,
          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          textStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
    ));
  }

  Widget buildDeleteProses(BuildContext context, dynamic item) {
    return Expanded(
        child: ElevatedButton.icon(
      icon: Icon(
        Icons.cancel,
        color: Colors.white,
        size: 15.0,
      ),
      label: pmBtnLabel("Delete"),
      onPressed: () async {
        Navigator.of(globalScaffoldKey.currentContext!).pop(false);
        showDialog(
          context: globalScaffoldKey.currentContext!,
          builder: (context) => new AlertDialog(
            title: new Text('Information'),
            content: new Text("Delete this data?"),
            actions: <Widget>[
              new ElevatedButton.icon(
                icon: Icon(
                  Icons.close,
                  color: Colors.white,
                  size: 24.0,
                ),
                label: pmBtnLabel("Close"),
                onPressed: () async {
                  //Navigator.of(globalScaffoldKey.currentContext!).pop(false);
                  Navigator.of(globalScaffoldKey.currentContext!).pop(false);
                },
                style: ElevatedButton.styleFrom(
                    elevation: 0.0,
                    backgroundColor: Colors.redAccent,
                    padding: EdgeInsets.symmetric(horizontal: 5, vertical: 0),
                    textStyle:
                        TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              ),
              new ElevatedButton.icon(
                icon: Icon(
                  Icons.delete,
                  color: Colors.white,
                  size: 24.0,
                ),
                label: pmBtnLabel("Delete"),
                onPressed: () async {
                  print('show');
                  Navigator.of(globalScaffoldKey.currentContext!).pop(false);
                  //await Future.delayed(Duration(milliseconds: 1));
                  print(item['wonumber']);
                  print(item['id']);
                  if (item['id'] == '' || item['id'] == null) {
                    alert(globalScaffoldKey.currentContext!, 2,
                        "Id tidak boleh kosong", "warning");
                  } else if (item['wonumber'] == '' ||
                      item['wonumber'] == null) {
                    alert(globalScaffoldKey.currentContext!, 2,
                        "WO NUMBER tidak boleh kosong", "warning");
                  } else {
                    await DeleteViewProses(true, item['wonumber'], item['id']);
                  }
                },
                style: ElevatedButton.styleFrom(
                    elevation: 0.0,
                    backgroundColor: primaryOrange,
                    padding: EdgeInsets.symmetric(horizontal: 5, vertical: 0),
                    textStyle:
                        TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        );
      },
      style: ElevatedButton.styleFrom(
          elevation: 0.0,
          backgroundColor: Colors.orangeAccent,
          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          textStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
    ));
  }

  Widget buildDeleteQC(BuildContext context, dynamic item) {
    return Expanded(
        child: ElevatedButton.icon(
      icon: Icon(
        Icons.cancel,
        color: Colors.white,
        size: 15.0,
      ),
      label: pmBtnLabel("Delete"),
      onPressed: () async {
        Navigator.of(globalScaffoldKey.currentContext!).pop(false);
        showDialog(
          context: globalScaffoldKey.currentContext!,
          builder: (context) => new AlertDialog(
            title: new Text('Information'),
            content: new Text("Delete this data?"),
            actions: <Widget>[
              new ElevatedButton.icon(
                icon: Icon(
                  Icons.close,
                  color: Colors.white,
                  size: 24.0,
                ),
                label: pmBtnLabel("Close"),
                onPressed: () async {
                  //Navigator.of(globalScaffoldKey.currentContext!).pop(false);
                  Navigator.of(globalScaffoldKey.currentContext!).pop(false);
                },
                style: ElevatedButton.styleFrom(
                    elevation: 0.0,
                    backgroundColor: Colors.redAccent,
                    padding: EdgeInsets.symmetric(horizontal: 5, vertical: 0),
                    textStyle:
                        TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              ),
              new ElevatedButton.icon(
                icon: Icon(
                  Icons.delete,
                  color: Colors.white,
                  size: 24.0,
                ),
                label: pmBtnLabel("Delete"),
                onPressed: () async {
                  print('show');
                  Navigator.of(globalScaffoldKey.currentContext!).pop(false);
                  //await Future.delayed(Duration(milliseconds: 1));
                  print(item['wonumber']);
                  print(item['id']);
                  if (item['id'] == '' || item['id'] == null) {
                    alert(globalScaffoldKey.currentContext!, 2,
                        "Id tidak boleh kosong", "warning");
                  } else if (item['wonumber'] == '' ||
                      item['wonumber'] == null) {
                    alert(globalScaffoldKey.currentContext!, 2,
                        "WO NUMBER tidak boleh kosong", "warning");
                  } else {
                    await DeleteViewQC(true, item['wonumber'], item['id']);
                  }
                },
                style: ElevatedButton.styleFrom(
                    elevation: 0.0,
                    backgroundColor: primaryOrange,
                    padding: EdgeInsets.symmetric(horizontal: 5, vertical: 0),
                    textStyle:
                        TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        );
      },
      style: ElevatedButton.styleFrom(
          elevation: 0.0,
          backgroundColor: Colors.orangeAccent,
          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          textStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
    ));
  }

  Widget buildDeleteOpnameDetail(BuildContext context, dynamic item) {
    return Expanded(
        child: ElevatedButton.icon(
      icon: Icon(
        Icons.cancel,
        color: Colors.white,
        size: 15.0,
      ),
      label: pmBtnLabel("Delete"),
      onPressed: () async {
        Navigator.of(globalScaffoldKey.currentContext!).pop(false);
        showDialog(
          context: globalScaffoldKey.currentContext!,
          builder: (context) => new AlertDialog(
            title: new Text('Information'),
            content: new Text("Delete this data?"), //DELETE OPNAME
            actions: <Widget>[
              new ElevatedButton.icon(
                icon: Icon(
                  Icons.close,
                  color: Colors.white,
                  size: 24.0,
                ),
                label: pmBtnLabel("Close"),
                onPressed: () async {
                  //Navigator.of(globalScaffoldKey.currentContext!).pop(false);
                  Navigator.of(globalScaffoldKey.currentContext!).pop(false);
                },
                style: ElevatedButton.styleFrom(
                    elevation: 0.0,
                    backgroundColor: Colors.redAccent,
                    padding: EdgeInsets.symmetric(horizontal: 5, vertical: 0),
                    textStyle:
                        TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              ),
              new ElevatedButton.icon(
                icon: Icon(
                  Icons.delete,
                  color: Colors.white,
                  size: 24.0,
                ),
                label: pmBtnLabel("Delete"),
                onPressed: () async {
                  print('show');
                  Navigator.of(globalScaffoldKey.currentContext!).pop(false);
                  print(item['id']);
                  if (item['id'] == '' || item['id'] == null) {
                    alert(globalScaffoldKey.currentContext!, 2,
                        "Id tidak boleh kosong", "warning");
                  } else {
                    await DeleteOpnameDetail(true, item['vhcid'], item['id'],
                        item['itemid']?.toString() ?? '');
                  }
                },
                style: ElevatedButton.styleFrom(
                    elevation: 0.0,
                    backgroundColor: primaryOrange,
                    padding: EdgeInsets.symmetric(horizontal: 5, vertical: 0),
                    textStyle:
                        TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        );
      },
      style: ElevatedButton.styleFrom(
          elevation: 0.0,
          backgroundColor: Colors.redAccent,
          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          textStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
    ));
  }

  Widget _buildDListBanTmsFinish(dynamic item, int index) {
    return _pmListCard(
      title: "Tyre Number : ${_s(item['tyrenumber'])}",
      rows: [
        _kv('ID ItemID', _s(item['iditemid'])),
        _kv('PartName', _s(item['partname'])),
        _kv('Genuino', _s(item['genuino'])),
        _kv('Merk', _s(item['merk'])),
        _kv('Item Alias', _s(item['itmalias'])),
        _kv('ID Unit Cost', _s(item['itdunitcost'])),
        _kv('Original SN', _s(item['original_sn'])),
        _kv('WH', _s(item['wh'])),
      ],
      actions: Row(children: <Widget>[
        buildButtonAddBanFinish(context, item),
        SizedBox(width: 10),
        buildButtonCancelBan(context)
      ]),
    );
  }

  Widget _buildDListBanTmsQC(dynamic item, int index) {
    return _pmListCard(
      title: "Tyre Number : ${_s(item['tyrenumber'])}",
      rows: [
        _kv('ID ItemID', _s(item['iditemid'])),
        _kv('PartName', _s(item['partname'])),
        _kv('Genuino', _s(item['genuino'])),
        _kv('Merk', _s(item['merk'])),
        _kv('Item Alias', _s(item['itmalias'])),
        _kv('ID Unit Cost', _s(item['itdunitcost'])),
        _kv('Original SN', _s(item['original_sn'])),
        _kv('WH', _s(item['wh'])),
      ],
      actions: Row(children: <Widget>[
        buildButtonAddBanQC(context, item),
        SizedBox(width: 10),
        buildButtonCancelBanQC(context)
      ]),
    );
  }

  Widget setupAlertDialoadContainerTyreFitFinish(BuildContext context) {
    return SingleChildScrollView(
      //shrinkWrap: true,
      padding: EdgeInsets.all(2.0),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
              height: MediaQuery.of(context)
                  .size
                  .height, // Change as per your requirement
              width: MediaQuery.of(context).size.width,
              child: ListView.builder(
                  scrollDirection: Axis.vertical,
                  shrinkWrap: true,
                  physics: ScrollPhysics(),
                  padding: const EdgeInsets.all(2.0),
                  itemCount:
                      dataListTyreFit == null ? 0 : dataListTyreFit.length,
                  itemBuilder: (BuildContext context, int index) {
                    return _buildDListTyreFitDetailFinish(
                        dataListTyreFit[index], index);
                  }))
        ],
      ),
    );
  }

  Widget setupAlertDialoadContainerViewQC(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return SizedBox(
      width: size.width,
      height: size.height * 0.75,
      child: dataListTyreFitQC.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.inbox_outlined,
                      size: 48, color: Colors.grey.shade400),
                  const SizedBox(height: 8),
                  Text(
                    "Tidak ada data item",
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                  ),
                ],
              ),
            )
          : ListView.builder(
              scrollDirection: Axis.vertical,
              shrinkWrap: true,
              physics: const BouncingScrollPhysics(),
              padding:
                  const EdgeInsets.symmetric(horizontal: 2.0, vertical: 4.0),
              itemCount: dataListTyreFitQC.length,
              itemBuilder: (BuildContext context, int index) {
                return _buildDListTyreFitDetailQC(
                    dataListTyreFitQC[index], index);
              }),
    );
  }

  Widget listDataOpnameDetail(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return SizedBox(
      width: size.width,
      height: size.height * 0.62,
      child: dataListOpnameDetail.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.search_off, size: 40, color: Colors.grey.shade400),
                  const SizedBox(height: 8),
                  Text(
                    "tidak ada data yang di temukan",
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.only(bottom: 4),
              itemCount: dataListOpnameDetail.length,
              itemBuilder: (context, index) {
                return _buildDListDetailOpname(
                    dataListOpnameDetail[index], index);
              },
            ),
    );
  }

  Widget listDataSrOpname(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return StatefulBuilder(
      builder: (context, setDialogState) {
        final items = List<Map<String, dynamic>>.from(dataListSrOpname);
        Future<void> _reload(String raw) async {
          final q = raw.trim();
          if (q.isEmpty || METHOD_DETAIL != '') return;
          await getListDataSr(true, q.split('/')[0]);
          if (context.mounted) setDialogState(() {});
        }

        return SizedBox(
          width: size.width,
          height: size.height * 0.7,
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: txtSearchVehicleSr,
                      cursorColor: primaryOrange,
                      style:
                          TextStyle(color: Colors.grey.shade800, fontSize: 14),
                      keyboardType: TextInputType.text,
                      textInputAction: TextInputAction.search,
                      onSubmitted: _reload,
                      decoration: softDecoration(
                        label: "VHCID",
                        hint: "Cari VHCID",
                        prefixIcon:
                            Icon(Icons.search, color: primaryOrange, size: 20),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () => _reload(txtSearchVehicleSr.text),
                    style: pmBtnStyle(primaryOrange),
                    child: pmBtnLabel("Search"),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Expanded(
                child: items.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.search_off,
                                size: 40, color: Colors.grey.shade400),
                            const SizedBox(height: 8),
                            Text(
                              "Data SR tidak di temukan",
                              style: TextStyle(
                                  color: Colors.grey.shade600, fontSize: 13),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        key: ValueKey('sr-opname-${items.length}'),
                        padding: const EdgeInsets.only(bottom: 4),
                        itemCount: items.length,
                        itemBuilder: (context, index) {
                          if (index < 0 || index >= items.length) {
                            return const SizedBox.shrink();
                          }
                          return _buildDListDetailOpnameSr(items[index], index);
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget listDataSearchItem(BuildContext context) {
    return SingleChildScrollView(
      //shrinkWrap: true,
      padding: EdgeInsets.all(2.0),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            margin: EdgeInsets.all(10.0), //
            child: TextField(
              readOnly: false,
              cursorColor: Colors.black,
              style: TextStyle(color: Colors.grey.shade800),
              controller: txtSearchPartname,
              keyboardType: TextInputType.text,
              decoration: softDecoration(
                label: "Partname",
                prefixIcon: Icon(Icons.search, color: primaryOrange),
                suffixIcon: IconButton(
                  icon: new Image.asset(
                    "assets/img/search.png",
                    width: 32.0,
                    height: 32.0,
                  ),
                  onPressed: () async {
                    if (txtSearchPartname.text != null &&
                        txtSearchPartname.text != "") {
                      await getListDataItem(true, txtSearchPartname.text, 0);
                    }
                  },
                ),
              ),
            ),
          ),
          Container(
              height: MediaQuery.of(context)
                  .size
                  .height, // Change as per your requirement
              width: MediaQuery.of(context).size.width,
              child: ListView.builder(
                  scrollDirection: Axis.vertical,
                  shrinkWrap: true,
                  physics: ScrollPhysics(),
                  padding: const EdgeInsets.all(2.0),
                  itemCount: dataListItemSearch == null
                      ? 0
                      : dataListItemSearch.length,
                  itemBuilder: (BuildContext context, int index) {
                    return _buildDListDetailItem(
                        dataListItemSearch[index], index);
                  }))
        ],
      ),
    );
  }

  Widget listDataMechanicProses(BuildContext context) {
    return SingleChildScrollView(
      //shrinkWrap: true,
      padding: EdgeInsets.all(2.0),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
              height: MediaQuery.of(context)
                  .size
                  .height, // Change as per your requirement
              width: MediaQuery.of(context).size.width + 10,
              child: ListView.builder(
                  scrollDirection: Axis.vertical,
                  shrinkWrap: true,
                  physics: ScrollPhysics(),
                  padding: const EdgeInsets.all(2.0),
                  itemCount: dataListMechanicProses == null
                      ? 0
                      : dataListMechanicProses.length,
                  itemBuilder: (BuildContext context, int index) {
                    return _buildDListDetailMechanicProses(
                        dataListMechanicProses[index], index);
                  }))
        ],
      ),
    );
  }

  Widget setupAlertDialoadContainerFinish(BuildContext context) {
    return SingleChildScrollView(
      //shrinkWrap: true,
      padding: EdgeInsets.all(2.0),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(5.0),
            child: TextField(
              controller: txtSearchListBanFinish,
              onChanged: (value) async {
                if (value != '' && value != null) {
                  if (value.length > 2) {
                    await getListBanTMS(false, txtSearchListBanFinish.text);
                  }
                }
              },
              decoration: InputDecoration(
                  labelText: "Search",
                  hintText: "Search partname/ ID...",
                  prefixIcon: Icon(Icons.search),
                  suffixIcon: IconButton(
                      icon: Icon(Icons.close),
                      onPressed: () async {
                        if (txtSearchListBanFinish.text.length > 0) {
                          txtSearchListBanFinish.text = "";
                          listBanTms = [];
                          dummylistBanTms = [];
                          await getListBanTMS(true, '');
                        }
                      }),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(10.0)))),
            ),
          ),
          Container(
              height: MediaQuery.of(context)
                  .size
                  .height, // Change as per your requirement
              width: MediaQuery.of(context).size.width,
              child: ListView.builder(
                  scrollDirection: Axis.vertical,
                  shrinkWrap: true,
                  physics: ScrollPhysics(),
                  padding: const EdgeInsets.all(2.0),
                  itemCount: listBanTms == null ? 0 : listBanTms.length,
                  itemBuilder: (BuildContext context, int index) {
                    return _buildDListBanTmsFinish(listBanTms[index], index);
                  }))
        ],
      ),
    );
    // return Container(
    //   height: MediaQuery.of(context).size.height, // Change as per your requirement
    //   width: MediaQuery.of(context).size.width, // Change as per your requirement
    //   child: ListView.builder(
    //     shrinkWrap: true,
    //     itemCount: listBanTms.length==0?0:listBanTms.length,
    //     itemBuilder: (BuildContext context, int index) {
    //       return _buildDListBanTms(
    //           listBanTms[index], index);
    //     },
    //   ),
    // );
  }

  Widget setupAlertDialoadContainerQC(BuildContext context) {
    return SingleChildScrollView(
      //shrinkWrap: true,
      padding: EdgeInsets.all(2.0),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(5.0),
            child: TextField(
              controller: txtSearchListBanQC,
              onChanged: (value) async {
                if (value != '' && value != null) {
                  if (value.length > 2) {
                    await getListBanTMSQC(false, txtSearchListBanQC.text);
                  }
                }
              },
              decoration: InputDecoration(
                  labelText: "Search",
                  hintText: "Search partname/ ID...",
                  prefixIcon: Icon(Icons.search),
                  suffixIcon: IconButton(
                      icon: Icon(Icons.close),
                      onPressed: () async {
                        if (txtSearchListBanQC.text.length > 0) {
                          txtSearchListBanQC.text = "";
                          listBanTmsQC = [];
                          dummylistBanTmsQC = [];
                          await getListBanTMSQC(true, '');
                        }
                      }),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(10.0)))),
            ),
          ),
          Container(
              height: MediaQuery.of(context)
                  .size
                  .height, // Change as per your requirement
              width: MediaQuery.of(context).size.width,
              child: ListView.builder(
                  scrollDirection: Axis.vertical,
                  shrinkWrap: true,
                  physics: ScrollPhysics(),
                  padding: const EdgeInsets.all(2.0),
                  itemCount: listBanTmsQC == null ? 0 : listBanTmsQC.length,
                  itemBuilder: (BuildContext context, int index) {
                    return _buildDListBanTmsQC(listBanTmsQC[index], index);
                  }))
        ],
      ),
    );
    // return Container(
    //   height: MediaQuery.of(context).size.height, // Change as per your requirement
    //   width: MediaQuery.of(context).size.width, // Change as per your requirement
    //   child: ListView.builder(
    //     shrinkWrap: true,
    //     itemCount: listBanTms.length==0?0:listBanTms.length,
    //     itemBuilder: (BuildContext context, int index) {
    //       return _buildDListBanTms(
    //           listBanTms[index], index);
    //     },
    //   ),
    // );
  }

  Widget setupAlertDialoadContainer(BuildContext context) {
    return SingleChildScrollView(
      //shrinkWrap: true,
      padding: EdgeInsets.all(2.0),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(5.0),
            child: TextField(
              controller: txtSearchListBan,
              onChanged: (value) async {
                if (value != '' && value != null) {
                  if (value.length > 2) {
                    await getListBanTMS(false, txtSearchListBan.text);
                  }
                }
              },
              decoration: InputDecoration(
                  labelText: "Search",
                  hintText: "Search partname/ ID...",
                  prefixIcon: Icon(Icons.search),
                  suffixIcon: IconButton(
                      icon: Icon(Icons.close),
                      onPressed: () async {
                        if (txtSearchListBan.text.length > 0) {
                          txtSearchListBan.text = "";
                          listBanTms = [];
                          dummylistBanTms = [];
                          await getListBanTMS(true, '');
                        }
                      }),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(10.0)))),
            ),
          ),
          Container(
              height: MediaQuery.of(context)
                  .size
                  .height, // Change as per your requirement
              width: MediaQuery.of(context).size.width,
              child: ListView.builder(
                  scrollDirection: Axis.vertical,
                  shrinkWrap: true,
                  physics: ScrollPhysics(),
                  padding: const EdgeInsets.all(2.0),
                  itemCount: listBanTms == null ? 0 : listBanTms.length,
                  itemBuilder: (BuildContext context, int index) {
                    return _buildDListBanTms(listBanTms[index], index);
                  }))
        ],
      ),
    );
    // return Container(
    //   height: MediaQuery.of(context).size.height, // Change as per your requirement
    //   width: MediaQuery.of(context).size.width, // Change as per your requirement
    //   child: ListView.builder(
    //     shrinkWrap: true,
    //     itemCount: listBanTms.length==0?0:listBanTms.length,
    //     itemBuilder: (BuildContext context, int index) {
    //       return _buildDListBanTms(
    //           listBanTms[index], index);
    //     },
    //   ),
    // );
  }

  Widget setupAlertDialoadContainerTempBan(BuildContext context) {
    return SingleChildScrollView(
      //shrinkWrap: true,
      padding: EdgeInsets.all(2.0),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
              height: MediaQuery.of(context)
                  .size
                  .height, // Change as per your requirement
              width: MediaQuery.of(context).size.width,
              child: ListView.builder(
                  scrollDirection: Axis.vertical,
                  shrinkWrap: true,
                  physics: ScrollPhysics(),
                  padding: const EdgeInsets.all(2.0),
                  itemCount: collTyreFit == null ? 0 : collTyreFit.length,
                  itemBuilder: (BuildContext context, int index) {
                    return _buildDListTempBan(collTyreFit[index], index);
                  }))
        ],
      ),
    );
  }

  Widget setupAlertDialoagContainerOpnamDetail(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final items = List<Map<String, dynamic>>.from(dataListItemSearch);
    return SizedBox(
      width: size.width,
      height: size.height * 0.62,
      child: Column(
        children: [
          Row(
            children: [
              buildButtonOpnameDetail(context, dataListItemSearch),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: items.isEmpty
                ? Center(
                    child: Text(
                      "tidak ada data yang di temukan",
                      style:
                          TextStyle(color: Colors.grey.shade600, fontSize: 13),
                    ),
                  )
                : ListView.builder(
                    key: ValueKey('opname-detail-${items.length}'),
                    padding: const EdgeInsets.only(bottom: 4),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      if (index < 0 || index >= items.length) {
                        return const SizedBox.shrink();
                      }
                      return _buildDListTempOpnameDetails(items[index], index);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _showOpnameDetailDialog(BuildContext context) async {
    await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          insetPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 24),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          backgroundColor: cardColor,
          titlePadding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          contentPadding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
          actionsPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          title: Row(
            children: [
              Icon(Icons.inventory_2_outlined, color: darkOrange, size: 22),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'List Item',
                  style: TextStyle(
                    color: Color(0xFFE07B39),
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: lightOrange,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${dataListItemSearch.length}',
                  style: TextStyle(
                    color: primaryOrange,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          content: setupAlertDialoagContainerOpnamDetail(context),
          actions: [
            ElevatedButton.icon(
              icon: const Icon(Icons.close, color: Colors.white, size: 16),
              label: pmBtnLabel("Close"),
              style: pmBtnStyle(accentOrange),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        );
      },
    );
  }

  //int selectedPage=1;
  //_RegisterNewDriverState(this.selectedPage);
  Widget _buildListViewCREATE(BuildContext context) {
    if (_hasSrTab('SR_TAB_CREATE')) {
      return Container(
        margin: EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: cardColor,
          boxShadow: [
            BoxShadow(color: shadowColor, blurRadius: 10, offset: Offset(0, 4)),
          ],
        ),
        child: SingleChildScrollView(
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: <Widget>[
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: lightOrange,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(16),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(Icons.assignment_outlined,
                        color: primaryOrange, size: 24),
                    SizedBox(width: 12),
                    Text(
                      'Data Create SR',
                      style: TextStyle(
                        color: darkOrange,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                margin: EdgeInsets.all(12.0),
                child: TextField(
                  readOnly: true,
                  cursorColor: primaryOrange,
                  style: TextStyle(color: Colors.black87, fontSize: 14),
                  controller: txtSRNumber,
                  keyboardType: TextInputType.text,
                  decoration: softDecoration(
                    label: "SR Number",
                  ),
                ),
              ),
              Container(
                margin: EdgeInsets.all(12.0),
                child: TextField(
                  readOnly: true,
                  cursorColor: primaryOrange,
                  style: TextStyle(color: Colors.black87, fontSize: 14),
                  controller: txtDate,
                  keyboardType: TextInputType.text,
                  decoration: softDecoration(
                    label: "SR DateTime",
                  ),
                ),
              ),
              Container(
                margin: EdgeInsets.all(12.0),
                child: TextField(
                  readOnly: is_edit_req == true ? true : false,
                  cursorColor: primaryOrange,
                  style: TextStyle(color: Colors.black87, fontSize: 14),
                  controller: txtCabangId,
                  onTap: () {
                    setState(() {
                      print('is_edit_req ${is_edit_req}');
                      if (is_edit_req == null || is_edit_req == false) {
                        _showModalListCabang(context);
                        print('load cabang');
                      } else {
                        print('not load cabang');
                      }
                    });
                  },
                  keyboardType: TextInputType.text,
                  decoration: softDecoration(
                    label: "LOCID",
                  ),
                ),
              ),
              Container(
                margin: EdgeInsets.all(12.0),
                child: TextField(
                  readOnly: is_edit_req == true ? true : false,
                  cursorColor: primaryOrange,
                  style: TextStyle(color: Colors.black87, fontSize: 14),
                  controller: txtBengkelId,
                  onTap: () {
                    setState(() {
                      print('is_edit_req ${is_edit_req}');
                      if (is_edit_req == null || is_edit_req == false) {
                        _showModalListBengkel(context);
                        print('load bengkel');
                      } else {
                        print('not load bengkel');
                      }
                    });
                  },
                  keyboardType: TextInputType.text,
                  decoration: softDecoration(
                    label: "Bengkel",
                  ),
                ),
              ),
              Container(
                margin: EdgeInsets.all(12.0),
                child: TextField(
                  readOnly: true,
                  cursorColor: primaryOrange,
                  style: TextStyle(color: Colors.black87, fontSize: 14),
                  controller: txtVehicleName,
                  // onChanged: (value){
                  // print(value);
                  //   if(value!=null && value!=''){
                  //     setState(() {
                  //       id_header=0;
                  //      txtOpnameWONUMBER.text="";
                  //      txtOpnameVHCID.text="";
                  //     });
                  //   }
                  // },
                  onTap: () {
                    setState(() {
                      print('is_edit_req ${is_edit_req}');
                      if (is_edit_req == null || is_edit_req == false) {
                        _showModalListVehicle(context);
                        print('load vehicle');
                      } else {
                        print('not load vehicle');
                      }
                    });
                    //_showModalListVehicle(context);
                  },
                  keyboardType: TextInputType.text,
                  decoration: softDecoration(
                    label: "Vehicle Name",
                  ),
                ),
              ),
              Container(
                margin: EdgeInsets.all(12.0),
                child: TextField(
                  readOnly:
                      is_edit_req != null && is_edit_req == true ? true : false,
                  cursorColor: primaryOrange,
                  style: TextStyle(color: Colors.black87, fontSize: 14),
                  controller: txtDriverName,
                  onTap: () {
                    if (is_edit_req == null || is_edit_req == false) {
                      _showModalListDriver(context);
                    }
                  },
                  keyboardType: TextInputType.text,
                  decoration: softDecoration(
                    label: "Driver Name",
                  ),
                ),
              ),
              Container(
                margin: EdgeInsets.all(12.0),
                child: TextField(
                  readOnly: true,
                  cursorColor: primaryOrange,
                  style: TextStyle(color: Colors.black87, fontSize: 14),
                  controller: txtSrType,
                  // onChanged: (value){
                  //   print(value);
                  //   if(value!=null && value!=''){
                  //     if(value.toString().contains("BAN LUAR") || value.toString().contains("BANLUAR") || value.toString().contains("BAN-LUAR")){
                  //       print('Show Button');
                  //     }
                  //   }
                  // },
                  onTap: () {
                    _showModalListSR(context);
                  },
                  keyboardType: TextInputType.text,
                  decoration: softDecoration(
                    label: "Service Type",
                  ),
                ),
              ),
              Container(
                margin: EdgeInsets.all(12.0),
                child: TextField(
                  //readOnly: true,
                  cursorColor: primaryOrange,
                  style: TextStyle(color: Colors.black87, fontSize: 14),
                  controller: txtKM,
                  keyboardType: TextInputType.number,
                  decoration: new InputDecoration(
                    //fillColor: HexColor("FFF6F1BF"),
                    filled: true,
                    isDense: true,
                    labelText: "KM",
                    contentPadding: EdgeInsets.all(5.0),
                  ),
                ),
              ),
              Container(
                margin: EdgeInsets.all(12.0),
                child: TextField(
                  cursorColor: primaryOrange,
                  style: TextStyle(color: Colors.black87, fontSize: 14),
                  controller: txtNotes,
                  keyboardType: TextInputType.text,
                  decoration: softDecoration(
                    label: "Notes",
                  ),
                ),
              ),
              Container(
                margin: EdgeInsets.only(left: 5, top: 8, right: 5, bottom: 20),
                child: Row(children: <Widget>[
                  Expanded(
                      child: ElevatedButton.icon(
                    icon: Icon(
                      Icons.cancel,
                      color: Colors.white,
                      size: 15.0,
                    ),
                    label: pmBtnLabel("Cancel"),
                    onPressed: () async {
                      resetTeks();
                      setState(() {
                        btnSubmitText = bSave;
                      });
                    },
                    style: ElevatedButton.styleFrom(
                        elevation: 0.0,
                        backgroundColor: Colors.orangeAccent,
                        padding:
                            EdgeInsets.symmetric(horizontal: 5, vertical: 10),
                        textStyle: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.bold)),
                  )),
                  SizedBox(width: 5),
                  Expanded(
                      child: ElevatedButton.icon(
                    icon: Icon(
                      Icons.save,
                      color: Colors.white,
                      size: 15.0,
                    ),
                    label: pmBtnLabel("${btnSubmitText}"),
                    onPressed: () async {
                      if (is_edit_req != null && is_edit_req == true) {
                        showDialog(
                          context: context,
                          builder: (context) => new AlertDialog(
                            title: new Text('Information'),
                            content: new Text("${bUpdate}?"),
                            actions: <Widget>[
                              new ElevatedButton.icon(
                                icon: Icon(
                                  Icons.close,
                                  color: Colors.white,
                                  size: 20.0,
                                ),
                                label: pmBtnLabel("No"),
                                onPressed: () {
                                  Navigator.of(context).pop(false);
                                },
                                style: ElevatedButton.styleFrom(
                                    elevation: 0.0,
                                    backgroundColor: Colors.red,
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 0),
                                    textStyle: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold)),
                              ),
                              new ElevatedButton.icon(
                                icon: Icon(
                                  Icons.save,
                                  color: Colors.white,
                                  size: 20.0,
                                ),
                                label: pmBtnLabel("Ok"),
                                onPressed: () async {
                                  Navigator.of(context).pop(false);
                                  var isOK = globals.akses_pages == null
                                      ? globals.akses_pages
                                      : globals.akses_pages.where((x) =>
                                          x == "OP" || username == "ADMIN");
                                  if (isOK != null) {
                                    if (isOK.length > 0) {
                                      saveRequestService('update', 'no', '', '',
                                          '', '', '', '', '', '');
                                    }
                                  } else {
                                    alert(
                                        globalScaffoldKey.currentContext!,
                                        0,
                                        "Anda tidak dapat melakukan transaksi ini",
                                        "error");
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                    elevation: 0.0,
                                    backgroundColor: primaryOrange,
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 0),
                                    textStyle: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold)),
                              ),
                            ],
                          ),
                        );
                        print('Update');
                      } else {
                        print(txtSrTypeId.text);
                        //SHOW MODAL LIST BAN
                        if (txtSrTypeId.text.contains("BAN LUAR") ||
                            txtSrTypeId.text.contains("BANLUAR") ||
                            txtSrTypeId.text.contains("BAN-LUAR")) {
                          if (collTyreFit.length > 0) {
                            showDialog(
                              context: globalScaffoldKey.currentContext!,
                              builder: (context) => new AlertDialog(
                                title: new Text('Information'),
                                content: new Text("Save/ pilih item kembali?"),
                                actions: <Widget>[
                                  new ElevatedButton.icon(
                                    icon: Icon(
                                      Icons.check,
                                      color: Colors.white,
                                      size: 24.0,
                                    ),
                                    label: pmBtnLabel("pilih"),
                                    onPressed: () async {
                                      //Navigator.of(globalScaffoldKey.currentContext!).pop(false);
                                      Navigator.of(
                                              globalScaffoldKey.currentContext!)
                                          .pop(false);
                                      await Future.delayed(
                                          Duration(seconds: 1));
                                      fnVHCID = txtVehicleId.text;
                                      print("VEHICL ID ${fnVHCID}");
                                      await getListBanTMS(true, '');
                                      showDialog(
                                          context:
                                              globalScaffoldKey.currentContext!,
                                          builder: (BuildContext context) {
                                            return AlertDialog(
                                              title:
                                                  Text('List Ban Create SR '),
                                              content:
                                                  setupAlertDialoadContainer(
                                                      context),
                                            );
                                          });
                                    },
                                    style: ElevatedButton.styleFrom(
                                        elevation: 0.0,
                                        backgroundColor: Colors.green,
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 5, vertical: 0),
                                        textStyle: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold)),
                                  ),
                                  new ElevatedButton.icon(
                                    icon: Icon(
                                      Icons.save,
                                      color: Colors.white,
                                      size: 24.0,
                                    ),
                                    label: pmBtnLabel("Save"),
                                    onPressed: () {
                                      fnVHCID = txtVehicleId.text;
                                      print("VEHICL ID ${fnVHCID}");
                                      Navigator.of(
                                              globalScaffoldKey.currentContext!)
                                          .pop(false);
                                      selFitPostName = '';
                                      for (var i = 0;
                                          i < collTyreFit.length;
                                          i++) {
                                        var fitArr = i ==
                                                (collTyreFit.length - 1)
                                            ? "${collTyreFit[i]['fittyreid']};${collTyreFit[i]['fitserialno']};${collTyreFit[i]['startdate']};${collTyreFit[i]['tyrebrand']};${collTyreFit[i]['tyrepattern']};${collTyreFit[i]['tyreprice']};${collTyreFit[i]['genuino']};${collTyreFit[i]['fitpost']}"
                                            : "${collTyreFit[i]['fittyreid']};${collTyreFit[i]['fitserialno']};${collTyreFit[i]['startdate']};${collTyreFit[i]['tyrebrand']};${collTyreFit[i]['tyrepattern']};${collTyreFit[i]['tyreprice']};${collTyreFit[i]['genuino']};${collTyreFit[i]['fitpost']}<=>";
                                        selFitPostName += fitArr;
                                      }
                                      //print(selFitPostName);
                                      is_edit_req = false;
                                      saveRequestService('save', 'yes', '', '',
                                          '', '', '', '', '', '');
                                    },
                                    style: ElevatedButton.styleFrom(
                                        elevation: 0.0,
                                        backgroundColor: primaryOrange,
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 5, vertical: 0),
                                        textStyle: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold)),
                                  ),
                                ],
                              ),
                            );
                          } else {
                            await getListBanTMS(true, '');
                            showDialog(
                                context: context,
                                builder: (BuildContext context) {
                                  return AlertDialog(
                                    title: Text('List Ban Create SR'),
                                    content:
                                        setupAlertDialoadContainer(context),
                                  );
                                });
                          }
                        } else {
                          showDialog(
                            context: context,
                            builder: (context) => new AlertDialog(
                              title: new Text('Information'),
                              content: new Text("Save new request service?"),
                              actions: <Widget>[
                                new ElevatedButton.icon(
                                  icon: Icon(
                                    Icons.close,
                                    color: Colors.white,
                                    size: 20.0,
                                  ),
                                  label: pmBtnLabel("No"),
                                  onPressed: () {
                                    Navigator.of(context).pop(false);
                                  },
                                  style: ElevatedButton.styleFrom(
                                      elevation: 0.0,
                                      backgroundColor: Colors.red,
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 0),
                                      textStyle: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold)),
                                ),
                                new ElevatedButton.icon(
                                  icon: Icon(
                                    Icons.save,
                                    color: Colors.white,
                                    size: 20.0,
                                  ),
                                  label: pmBtnLabel("Ok"),
                                  onPressed: () async {
                                    Navigator.of(context).pop(false);
                                    var isOK = globals.akses_pages == null
                                        ? globals.akses_pages
                                        : globals.akses_pages
                                            .where((x) => x == "OP");
                                    if (isOK != null) {
                                      if (isOK.length > 0) {
                                        is_edit_req = false;
                                        saveRequestService('save', 'no', '', '',
                                            '', '', '', '', '', '');
                                      }
                                    } else {
                                      alert(
                                          globalScaffoldKey.currentContext!,
                                          0,
                                          "Anda tidak dapat melakukan transaksi ini",
                                          "error");
                                    }
                                  },
                                  style: ElevatedButton.styleFrom(
                                      elevation: 0.0,
                                      backgroundColor: primaryOrange,
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 0),
                                      textStyle: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold)),
                                ),
                              ],
                            ),
                          );
                          print('save');
                        }
                      }
                    },
                    style: ElevatedButton.styleFrom(
                        elevation: 0.0,
                        backgroundColor: primaryOrange,
                        padding:
                            EdgeInsets.symmetric(horizontal: 5, vertical: 10),
                        textStyle: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.bold)),
                  )),
                  SizedBox(width: 5),
                  Expanded(
                      child: ElevatedButton.icon(
                    icon: Icon(
                      Icons.details_outlined,
                      color: Colors.white,
                      size: 15.0,
                    ),
                    label: pmBtnLabel("Detail List Ban"),
                    onPressed: () async {
                      var value = txtSrTypeId.text;
                      if (value != null && value != '') {
                        if (value.toString().contains("BAN LUAR") ||
                            value.toString().contains("BANLUAR") ||
                            value.toString().contains("BAN-LUAR")) {
                          if (collTyreFit.length > 0) {
                            print('List total fit post ${collTyreFit.length}');
                            // collTyreFit.add({"genuino": i.toString(),"fitpost": i.toString()});
                            showDialog(
                                context: context,
                                builder: (BuildContext context) {
                                  return AlertDialog(
                                    title: Text('List Ban'),
                                    content: setupAlertDialoadContainerTempBan(
                                        context),
                                  );
                                });
                          } else {
                            alert(
                                globalScaffoldKey.currentContext!,
                                2,
                                "Maaf,Tidak ada data, silahkan add terlebih dahulu",
                                "warning");
                          }
                        }
                      }
                    },
                    style: ElevatedButton.styleFrom(
                        elevation: 0.0,
                        backgroundColor: primaryOrange,
                        padding:
                            EdgeInsets.symmetric(horizontal: 5, vertical: 10),
                        textStyle: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.bold)),
                  )),
                ]),
              ),
              SizedBox(height: 8),
            ],
          ),
        ),
      );
    } else {
      return Container(
          child: Center(
        child: Text(
          "Anda tidak punya akses",
          textAlign: TextAlign.center,
        ),
      ));
    }
  }

  void reloadWebView() {
    _controllerWeb.reload();
  }

  final _debouncer = Debouncer(delay: const Duration(seconds: 1));

  Widget _buildListViewCHKUNITS(BuildContext context) {
    // if (getAkses("SA")) {
    //
    // } else {
    //   return Container(
    //       child: Center(
    //     child: Text(
    //       "Anda tidak punya akses",
    //       textAlign: TextAlign.center,
    //     ),
    //   ));
    // }
    // return Container(
    //     margin: EdgeInsets.all(10.0),
    //     decoration: BoxDecoration(
    //       borderRadius: BorderRadius.circular(10),
    //       color: Colors.white,
    //       boxShadow: [
    //         BoxShadow(color: Colors.blue, spreadRadius: 1),
    //       ],
    //     ),
    //     height: MediaQuery.of(context).size.height,
    //     child: WebView(
    //         onWebViewCreated: (controller) {
    //           _controllerWeb = controller;
    //         },
    //         initialUrl:
    //             'http://apps.tuluatas.com:8080/trucking/mobile/portal/form_checklist_kendaraan.jsp?method=check-kendaraan&vhcid=${txtOpnameVHCID.text}&wonumber=${txtOpnameWONUMBER.text}&userid=${username}',
    //         gestureRecognizers: Set()
    //           ..add(
    //             Factory<VerticalDragGestureRecognizer>(
    //               () => VerticalDragGestureRecognizer(),
    //             ), // or null
    //           ),
    //         key: Key("webview1"),
    //         debuggingEnabled: true,
    //         javascriptMode: JavascriptMode.unrestricted));

    return Container(
      margin: EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 8.0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: cardColor,
        boxShadow: [
          BoxShadow(color: shadowColor, blurRadius: 10, offset: Offset(0, 4)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.max,
        children: [
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: lightOrange,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.handshake_outlined, color: primaryOrange, size: 24),
                SizedBox(width: 12),
                Text(
                  'Data Serah Terima',
                  style: TextStyle(
                    color: darkOrange,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Column(
            children: [
              Container(
                margin: EdgeInsets.fromLTRB(12.0, 6.0, 12.0, 2.0),
                child: TextField(
                  cursorColor: primaryOrange,
                  style: TextStyle(color: Colors.black87, fontSize: 14),
                  controller: txtVHCIDCHK,
                  onTap: () {
                    _showModalListVehicleCHK(context);
                  },
                  keyboardType: TextInputType.text,
                  decoration: softDecoration(
                    label: "Nopol",
                  ),
                ),
              ),
              Container(
                margin: EdgeInsets.fromLTRB(12.0, 2.0, 12.0, 2.0),
                child: TextField(
                  readOnly: true,
                  cursorColor: primaryOrange,
                  style: TextStyle(color: Colors.black87, fontSize: 14),
                  controller: txtCabangIdCHK,
                  keyboardType: TextInputType.text,
                  decoration: softDecoration(
                    label: "Locid",
                  ),
                ),
              ),
              Container(
                margin: EdgeInsets.fromLTRB(12.0, 2.0, 12.0, 2.0),
                child: TextField(
                  readOnly: true,
                  cursorColor: primaryOrange,
                  style: TextStyle(color: Colors.black87, fontSize: 14),
                  controller: txtJenisTypeCHK,
                  keyboardType: TextInputType.text,
                  decoration: softDecoration(
                    label: "Jenis Type/Kendaraan",
                  ),
                ),
              ),
              Container(
                margin: EdgeInsets.fromLTRB(12.0, 4.0, 12.0, 4.0),
                child: TextField(
                  readOnly: true,
                  cursorColor: primaryOrange,
                  style: TextStyle(color: Colors.black87, fontSize: 14),
                  controller: txtWOCHK,
                  onTap: () {
                    _showModalListWOCHK(context);
                  },
                  keyboardType: TextInputType.text,
                  decoration: softDecoration(
                    label: "WO Number",
                  ),
                ),
              ),
              Container(
                margin: EdgeInsets.fromLTRB(12.0, 4.0, 12.0, 6.0),
                child: TextField(
                  cursorColor: primaryOrange,
                  style: TextStyle(color: Colors.black87, fontSize: 14),
                  controller: txtKMCHK,
                  keyboardType: TextInputType.number,
                  decoration: softDecoration(
                    label: "Millage/KM",
                  ),
                ),
              ),
            ],
          ),
          Container(
              width: double.infinity,
              height: 36,
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              margin: const EdgeInsets.fromLTRB(8.0, 0, 8.0, 4.0),
              alignment: Alignment.centerLeft,
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Colors.black26,
                    width: 1.5,
                  )),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Note:',
                        style: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w700)),
                    SizedBox(width: 8),
                    Text('Baik',
                        style: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w600)),
                    Radio(
                      value: "0",
                      visualDensity:
                          VisualDensity(horizontal: -4, vertical: -4),
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      fillColor: MaterialStateColor.resolveWith(
                          (states) => Colors.green),
                    ),
                    SizedBox(width: 8),
                    Text('Tidak Baik',
                        style: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w600)),
                    Radio(
                      value: "0",
                      visualDensity:
                          VisualDensity(horizontal: -4, vertical: -4),
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      fillColor: MaterialStateColor.resolveWith(
                          (states) => Colors.orange),
                    ),
                    SizedBox(width: 8),
                    Text('Tidak Ada',
                        style: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w600)),
                    Radio(
                      value: "0",
                      visualDensity:
                          VisualDensity(horizontal: -4, vertical: -4),
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      fillColor: MaterialStateColor.resolveWith(
                          (states) => Colors.red),
                    ),
                  ],
                ),
              )),
          SizedBox(height: 4),
          Expanded(
            child: GroupedListView<dynamic, String>(
              elements: dataCHK,
              groupBy: (element) => element['nama_group'],
              groupComparator: (value1, value2) => value2.compareTo(value1),
              itemComparator: (item1, item2) =>
                  item1['nama_group'].compareTo(item2['nama_group']),
              order: GroupedListOrder.DESC,
              useStickyGroupSeparators: false,
              padding: EdgeInsets.only(bottom: 8),
              groupSeparatorBuilder: (String value) => Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  value,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
              itemBuilder: (c, element) {
                //var indexs =element['id']==null?0: int.parse(element['id'])-1;
                //print('index ${element['index']}');
                return Card(
                  child: Column(
                    //mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      ListTile(
                        visualDensity:
                            VisualDensity(horizontal: 0, vertical: -4),
                        //leading: Icon(Icons.album),
                        title:
                            Text("${element['seq']}. ${element['question']}"),
                        //subtitle: Text(element['note']!=null && element['note']!="null"?element['note']:""),
                      ),
                      Padding(
                        padding: EdgeInsets.only(
                            top: 0, bottom: 0.0, left: 18, right: 0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: <Widget>[
                            if (element['baik'] == "1" &&
                                element['type'] == "1") ...[
                              //Text("Baik"),
                              Radio(
                                value: "baik$element['index']",
                                groupValue:
                                    listChecklistValueCHK[element['index']],
                                fillColor: MaterialStateColor.resolveWith(
                                    (states) => Colors.green),
                                onChanged: (val) {
                                  setState(() {
                                    listChecklistValueCHK[element['index']] =
                                        val.toString();
                                  });
                                  saveOrUpdate(
                                      element['id_question'],
                                      element['nama_group'],
                                      element['question'],
                                      1,
                                      '',
                                      1);
                                },
                              )
                            ],
                            if (element['tidak_baik'] == "1" &&
                                element['type'] == "1") ...[
                              //Text("Tidak Baik"),
                              Radio(
                                value: "tidak_baik$element['index']",
                                groupValue:
                                    listChecklistValueCHK[element['index']],
                                fillColor: MaterialStateColor.resolveWith(
                                    (states) => Colors.orange),
                                onChanged: (val) {
                                  setState(() {
                                    listChecklistValueCHK[element['index']] =
                                        val.toString();
                                  });
                                  saveOrUpdate(
                                      element['id_question'],
                                      element['nama_group'],
                                      element['question'],
                                      2,
                                      '',
                                      1);
                                },
                              )
                            ],
                            if (element['tidak_ada'] == "1" &&
                                element['type'] == "1") ...[
                              //Text("Tidak Ada"),
                              Radio(
                                value: "tidak_ada$element['index']",
                                groupValue:
                                    listChecklistValueCHK[element['index']],
                                fillColor: MaterialStateColor.resolveWith(
                                    (states) => Colors.red),
                                onChanged: (val) {
                                  setState(() {
                                    listChecklistValueCHK[element['index']] =
                                        val.toString();
                                  });
                                  saveOrUpdate(
                                      element['id_question'],
                                      element['nama_group'],
                                      element['question'],
                                      3,
                                      '',
                                      1);
                                },
                              )
                            ],
                            if (element['type'] == "2") ...[
                              Container(
                                child: TextField(
                                  controller: txtInputCHK,
                                  onChanged: (val) {
                                    if (val != null && val != '') {
                                      saveOrUpdate(
                                          element['id_question'],
                                          element['nama_group'],
                                          element['question'],
                                          0,
                                          val.toString(),
                                          0);
                                    }
                                  },
                                  decoration: InputDecoration(
                                      hintText: element['question']),
                                ),
                                width: MediaQuery.of(context).size.width * 0.5,
                              )
                            ]
                          ],
                        ),
                      ),
                      if (element['note'] != null &&
                          element['note'] != "null") ...[
                        ListTile(
                            visualDensity:
                                VisualDensity(horizontal: 0, vertical: -4),
                            title: Text("Note: ${element['note']}")),
                      ]
                    ],
                  ),
                );
                // return Card(
                //   elevation: 8.0,
                //   margin: const EdgeInsets.symmetric(
                //       horizontal: 3.0, vertical: 3.0),
                //   child: SizedBox(
                //     child: Row(
                //       //mainAxisAlignment: MainAxisAlignment.spaceBetween,
                //       children: [
                //         Container(
                //           child: Text(
                //               " ${element['seq']}. ${element['question']}"),
                //         ),
                //         Expanded(
                //           //1 baik, 2 tidak baik, 3, tidak ada
                //           child: Column(
                //             children: [
                //               if (element['baik'] == "1" &&
                //                   element['type'] == "1") ...[
                //                 Text("B"),
                //                 Radio(
                //                   value: "baik$element['index']",
                //                   groupValue: listChecklistValueCHK[
                //                   element['index']],
                //                   fillColor:
                //                   MaterialStateColor.resolveWith(
                //                           (states) => Colors.black),
                //                   onChanged: (val) {
                //                     setState(() {
                //                       listChecklistValueCHK[
                //                       element['index']] =
                //                           val.toString();
                //                     });
                //                     saveOrUpdate(
                //                         element['id_question'],
                //                         element['nama_group'],
                //                         element['question'],
                //                         1,
                //                         '',
                //                         1);
                //                   },
                //                 )
                //               ],
                //               if (element['tidak_baik'] == "1" &&
                //                   element['type'] == "1") ...[
                //                 Text("T.B"),
                //                 Radio(
                //                   value: "tidak_baik$element['index']",
                //                   groupValue: listChecklistValueCHK[
                //                   element['index']],
                //                   fillColor:
                //                   MaterialStateColor.resolveWith(
                //                           (states) => Colors.black),
                //                   onChanged: (val) {
                //                     setState(() {
                //                       listChecklistValueCHK[
                //                       element['index']] =
                //                           val.toString();
                //                     });
                //                     saveOrUpdate(
                //                         element['id_question'],
                //                         element['nama_group'],
                //                         element['question'],
                //                         2,
                //                         '',
                //                         1);
                //                   },
                //                 )
                //               ],
                //               if (element['tidak_ada'] == "1" &&
                //                   element['type'] == "1") ...[
                //                 Text("T.A"),
                //                 Radio(
                //                   value: "tidak_ada$element['index']",
                //                   groupValue: listChecklistValueCHK[
                //                   element['index']],
                //                   fillColor:
                //                   MaterialStateColor.resolveWith(
                //                           (states) => Colors.black),
                //                   onChanged: (val) {
                //                     setState(() {
                //                       listChecklistValueCHK[
                //                       element['index']] =
                //                           val.toString();
                //                     });
                //                     saveOrUpdate(
                //                         element['id_question'],
                //                         element['nama_group'],
                //                         element['question'],
                //                         3,
                //                         '',
                //                         1);
                //                   },
                //                 )
                //               ],
                //               if (element['type'] == "2") ...[
                //                 Container(
                //                   child: TextField(
                //                     controller: txtInputCHK,
                //                     onChanged: (val) {
                //                       if (val != null && val != '') {
                //                         saveOrUpdate(
                //                             element['id_question'],
                //                             element['nama_group'],
                //                             element['question'],
                //                             0,
                //                             val.toString(),
                //                             0);
                //                       }
                //                     },
                //                     decoration: InputDecoration(
                //                         hintText: element['question']),
                //                   ),
                //                   width:
                //                   MediaQuery.of(context).size.width *
                //                       0.5,
                //                 )
                //               ]
                //             ],
                //           ),
                //         ),
                //       ],
                //     ),
                //   ),
                // );
              },
            ),
          ),
          Container(
            //height: 150,
            decoration: BoxDecoration(
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                ),
                gradient: LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: [
                    Colors.grey,
                    Colors.black12,
                  ],
                )),
            margin: EdgeInsets.only(left: 0, right: 0, top: 4, bottom: 0),
            padding: EdgeInsets.fromLTRB(10, 10, 10, 14),
            child: Row(children: <Widget>[
              Expanded(
                  child: ElevatedButton.icon(
                icon: Icon(
                  Icons.delete,
                  color: Colors.white,
                  size: 15.0,
                ),
                label: pmBtnLabel("Cancel"),
                onPressed: () async {
                  await DeleteDraft();
                  print('Delete');
                },
                style: ElevatedButton.styleFrom(
                    elevation: 0.0,
                    backgroundColor: Colors.orangeAccent,
                    padding: EdgeInsets.symmetric(horizontal: 0, vertical: 10),
                    textStyle:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              )),
              SizedBox(width: 10),
              Expanded(
                  child: ElevatedButton.icon(
                icon: Icon(
                  Icons.save,
                  color: Colors.white,
                  size: 15.0,
                ),
                label: pmBtnLabel("Submit"),
                onPressed: () async {
                  if (txtCabangIdCHK.text == null ||
                      txtCabangIdCHK.text == '') {
                    alert(globalScaffoldKey.currentContext!, 2,
                        "Cabang tidak boleh kosong", "warning");
                  } else if (txtVHCIDCHK.text == null ||
                      txtVHCIDCHK.text == '') {
                    alert(globalScaffoldKey.currentContext!, 2,
                        "Nopol tidak boleh kosong", "warning");
                  } else if (txtJenisTypeCHK.text == null ||
                      txtJenisTypeCHK.text == '') {
                    alert(globalScaffoldKey.currentContext!, 2,
                        "Type Kendaraan tidak boleh kosong", "warning");
                  } else if (txtKMCHK.text == null || txtKMCHK.text == '') {
                    alert(globalScaffoldKey.currentContext!, 2,
                        "Milage/KM Kendaraan tidak boleh kosong", "warning");
                  } else if (int.parse(txtKMCHK.text) <= 0) {
                    alert(globalScaffoldKey.currentContext!, 2,
                        "Milage/KM Kendaraan tidak boleh kosong", "warning");
                  } else {
                    SharedPreferences prefs =
                        await SharedPreferences.getInstance();
                    if (prefs.getString("trxnumber_form_check") == null) {
                      alert(globalScaffoldKey.currentContext!, 2,
                          "Anda belum memilih form checklist", "warning");
                    } else {
                      showDialog(
                        context: globalScaffoldKey.currentContext!,
                        builder: (context) => new AlertDialog(
                          title: new Text('Information'),
                          content: new Text("Save data form checklist?"),
                          actions: <Widget>[
                            new ElevatedButton.icon(
                              icon: Icon(
                                Icons.info,
                                color: Colors.white,
                                size: 24.0,
                              ),
                              label: pmBtnLabel("Cancel"),
                              onPressed: () {
                                Navigator.of(context, rootNavigator: true)
                                    .pop();
                              },
                              style: ElevatedButton.styleFrom(
                                  elevation: 0.0,
                                  backgroundColor: primaryOrange,
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 5, vertical: 0),
                                  textStyle: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold)),
                            ),
                            SizedBox(width: 10),
                            new ElevatedButton.icon(
                              icon: Icon(
                                Icons.info,
                                color: Colors.white,
                                size: 24.0,
                              ),
                              label: pmBtnLabel("Ok"),
                              onPressed: () async {
                                Navigator.of(context, rootNavigator: true)
                                    .pop();
                                await UpdateAll();
                              },
                              style: ElevatedButton.styleFrom(
                                  elevation: 0.0,
                                  backgroundColor: primaryOrange,
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 5, vertical: 0),
                                  textStyle: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ),
                      );
                    }
                    print('Save');
                  }
                },
                style: ElevatedButton.styleFrom(
                    elevation: 0.0,
                    backgroundColor: primaryOrange,
                    padding: EdgeInsets.symmetric(horizontal: 0, vertical: 12),
                    textStyle:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              )),
            ]),
          )
        ],
      ),
    );
  }

  Widget _buildListViewOPNAME(BuildContext context) {
    if (_hasSrTab('SR_TAB_OPNAME')) {
      print('view list');
      return Container(
        margin: EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: cardColor,
          boxShadow: [
            BoxShadow(color: shadowColor, blurRadius: 10, offset: Offset(0, 4)),
          ],
        ),
        child: SingleChildScrollView(
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: <Widget>[
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: lightOrange,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(16),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(Icons.inventory_2_outlined,
                        color: primaryOrange, size: 24),
                    SizedBox(width: 12),
                    Text(
                      'Data Opname',
                      style: TextStyle(
                        color: darkOrange,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              if (isCreatePrNumber) ...[
                Container(
                  margin: EdgeInsets.all(12.0),
                  child: TextField(
                    readOnly: true,
                    cursorColor: primaryOrange,
                    style: TextStyle(color: Colors.black87, fontSize: 14),
                    controller: txtPrNumber,
                    keyboardType: TextInputType.text,
                    decoration: softDecoration(
                      label: "PR Number",
                      readOnly: true,
                    ),
                  ),
                ),
              ],
              Container(
                margin: EdgeInsets.all(12.0),
                child: TextField(
                  readOnly: true,
                  cursorColor: primaryOrange,
                  style: TextStyle(color: Colors.black87, fontSize: 14),
                  controller: txtOpnameVHCID,
                  keyboardType: TextInputType.text,
                  decoration: new InputDecoration(
                    suffixIcon: IconButton(
                      icon: new Image.asset(
                        "assets/img/search.png",
                        width: 32.0,
                        height: 32.0,
                      ),
                      onPressed: () async {
                        print('clicked');
                        // if (txtOpnameVHCID.text == null ||
                        //     txtOpnameVHCID.text == '') {
                        //   alert(globalScaffoldKey.currentContext!, 0,
                        //       "Vehicle ID tidak boleh kosong", "error");
                        // } else {
                        //   await createOpname();
                        //   // id_header =
                        //   //     await getIdHeader(txtOpnameVHCID.text);
                        // }
                        print(METHOD_DETAIL);
                        if (METHOD_DETAIL == '') {
                          await getListDataSr(true, txtOpnameVHCID.text);
                        }

                        await Future.delayed(Duration(milliseconds: 1));
                        if (dataListSrOpname.length > 0) {
                          print('OK load data');
                          //await Future.delayed(Duration(milliseconds: 2));
                          Timer(Duration(seconds: 1), () {
                            showDialog(
                                context: context,
                                builder: (BuildContext context) {
                                  return pmAlertDialog(
                                    title: 'List Detail SR',
                                    content: listDataSrOpname(context),
                                    actions: [
                                      ElevatedButton.icon(
                                        icon: const Icon(Icons.close,
                                            color: Colors.white, size: 16),
                                        label: pmBtnLabel("Close"),
                                        style: pmBtnStyle(accentOrange),
                                        onPressed: () =>
                                            Navigator.of(context).pop(),
                                      ),
                                    ],
                                  );
                                });
                          });
                        }
                      },
                    ),
                    fillColor: HexColor("FFF6F1BF"),
                    filled: true,
                    isDense: true,
                    labelText: "Search VHCID by list Sr",
                    contentPadding: EdgeInsets.all(5.0),
                  ),
                ),
              ),
              Container(
                margin: EdgeInsets.all(12.0),
                child: TextField(
                  readOnly: true,
                  cursorColor: primaryOrange,
                  style: TextStyle(color: Colors.black87, fontSize: 14),
                  controller: txtOpnameWONUMBER,
                  keyboardType: TextInputType.text,
                  decoration: softDecoration(
                    label: "SR Number",
                  ),
                ),
              ),
              SmartSelect<String>.single(
                key: ValueKey('katalog-$selKatalog-${lstVKatalog.length}'),
                title: 'Katalog ${nama_katalog}',
                selectedValue: selKatalog,
                placeholder: 'Pilih satu',
                onChange: (selected) async {
                  final val = selected.value;
                  setState(() {
                    selKatalog = val ?? '';
                    nama_katalog = selKatalog.isEmpty
                        ? ''
                        : '(${_katalogTitleOf(selKatalog)})';
                  });
                  if (val == null || val == '') {
                    alert(globalScaffoldKey.currentContext!, 0,
                        "Katalog ID Kosong", "error");
                    return;
                  }
                  await _openItemSearchDialog(search: txtPartName.text);
                },
                choiceItems: S2Choice.listFrom<String, Map>(
                    source: lstVKatalog,
                    value: (index, item) => item['value']?.toString() ?? '',
                    title: (index, item) => _katalogChoiceTitle(item)),
                //choiceGrouped: true,
                modalFilter: true,
                modalFilterAuto: true,
              ),
              Container(
                margin: EdgeInsets.all(12.0),
                child: TextField(
                  readOnly: true,
                  cursorColor: primaryOrange,
                  style: TextStyle(color: Colors.black87, fontSize: 14),
                  controller: txtItemID,
                  keyboardType: TextInputType.text,
                  // onChanged: (value) {
                  //   updateButtonState(value);
                  // },
                  decoration: new InputDecoration(
                    suffixIcon: IconButton(
                      icon: new Image.asset(
                        "assets/img/search.png",
                        width: 32.0,
                        height: 32.0,
                      ),
                      onPressed: () {
                        if (txtItemID.text == null || txtItemID.text == "") {
                        } else {
                          print(txtItemID.text);
                        }
                        showDialog(
                          context: globalScaffoldKey.currentContext!,
                          builder: (BuildContext context) => new AlertDialog(
                            title: new Text('Information'),
                            content:
                                new Text("Search Partname/ Item By Scan Code"),
                            actions: <Widget>[
                              new ElevatedButton.icon(
                                icon: Icon(
                                  Icons.search,
                                  color: Colors.white,
                                  size: 24.0,
                                ),
                                label: pmBtnLabel("Searh Partname"),
                                onPressed: () async {
                                  Navigator.of(context, rootNavigator: true)
                                      .pop();
                                  txtPartName.text = "";
                                  await _openItemSearchDialog(
                                      search: txtPartName.text);
                                },
                                style: ElevatedButton.styleFrom(
                                    elevation: 0.0,
                                    backgroundColor: primaryOrange,
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 5, vertical: 0),
                                    textStyle: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold)),
                              ),
                              new SizedBox(width: 5),
                              new ElevatedButton.icon(
                                icon: Icon(
                                  Icons.qr_code_scanner,
                                  color: Colors.white,
                                  size: 24.0,
                                ),
                                label: pmBtnLabel("Scan Code"),
                                onPressed: () async {
                                  Navigator.of(context, rootNavigator: true)
                                      .pop();
                                  if (selKatalog == null || selKatalog == '') {
                                    alert(globalScaffoldKey.currentContext!, 0,
                                        "Katalog tidak boleh kosong", "error");
                                  } else {
                                    scanQRCode();
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                    elevation: 0.0,
                                    backgroundColor: primaryOrange,
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 5, vertical: 0),
                                    textStyle: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold)),
                              )
                            ],
                          ),
                        );
                      },
                    ),
                    fillColor: Colors.black12,
                    filled: true,
                    labelText: 'Item ID',
                    isDense: true,
                    contentPadding: EdgeInsets.all(2.0),
                  ),
                ),
              ),
              Container(
                margin: EdgeInsets.all(12.0),
                child: TextField(
                  readOnly: true,
                  cursorColor: primaryOrange,
                  style: TextStyle(color: Colors.black87, fontSize: 14),
                  controller: txtPartName,
                  keyboardType: TextInputType.text,
                  decoration: softDecoration(
                    label: "Part Name",
                    readOnly: true,
                  ),
                ),
              ),
              Container(
                margin: EdgeInsets.all(12.0),
                child: TextField(
                  readOnly: true,
                  cursorColor: primaryOrange,
                  style: TextStyle(color: Colors.black87, fontSize: 14),
                  controller: txtItemSize,
                  keyboardType: TextInputType.text,
                  decoration: softDecoration(
                    label: "Item Size",
                    readOnly: true,
                  ),
                ),
              ),
              Container(
                margin: EdgeInsets.all(12.0),
                child: TextField(
                  readOnly: true,
                  cursorColor: primaryOrange,
                  style: TextStyle(color: Colors.black87, fontSize: 14),
                  controller: txtTypeID,
                  keyboardType: TextInputType.text,
                  decoration: softDecoration(
                    label: "Type ID",
                    readOnly: true,
                  ),
                ),
              ),
              Container(
                margin: EdgeInsets.all(12.0),
                child: TextField(
                  readOnly: true,
                  cursorColor: primaryOrange,
                  style: TextStyle(color: Colors.black87, fontSize: 14),
                  controller: txtTypeAccess,
                  keyboardType: TextInputType.text,
                  decoration: softDecoration(
                    label: "IDACCESS",
                    readOnly: true,
                  ),
                ),
              ),
              Container(
                margin: EdgeInsets.all(12.0),
                child: TextField(
                  readOnly: true,
                  cursorColor: primaryOrange,
                  style: TextStyle(color: Colors.black87, fontSize: 14),
                  controller: txtGenuineNoOpname,
                  keyboardType: TextInputType.text,
                  decoration: softDecoration(
                    label: "GENUINENO",
                    readOnly: true,
                  ),
                ),
              ),
              Container(
                margin: EdgeInsets.all(12.0),
                child: TextField(
                  readOnly: true,
                  cursorColor: primaryOrange,
                  style: TextStyle(color: Colors.black87, fontSize: 14),
                  controller: txtOpnameMerk,
                  keyboardType: TextInputType.text,
                  decoration: softDecoration(
                    label: "Merk",
                    readOnly: true,
                  ),
                ),
              ),
              Container(
                margin: EdgeInsets.all(12.0),
                child: TextField(
                  readOnly: false,
                  cursorColor: primaryOrange,
                  style: TextStyle(color: Colors.black87, fontSize: 14),
                  controller: txtOpnameQty,
                  keyboardType: TextInputType.number,
                  decoration: new InputDecoration(
                    //fillColor: Colors.black12,
                    filled: true,
                    labelText: 'QTY',
                    isDense: true,
                    contentPadding: EdgeInsets.all(2.0),
                  ),
                ),
              ),
              SmartSelect<String>.single(
                title: 'Status Item',
                selectedValue: selStatusItem,
                onChange: (selected) {
                  setState(() => selStatusItem = selected.value);
                },
                choiceType: S2ChoiceType.radios,
                choiceItems: choices.collStatusItemOpname,
                modalType: S2ModalType.popupDialog,
                modalHeader: false,
                modalConfig: const S2ModalConfig(
                  style: S2ModalStyle(
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.all(Radius.circular(20.0)),
                    ),
                  ),
                ),
              ),
              // SmartSelect<String>.single(
              //   title: 'Estimasi',
              //   value: selEstimasi,
              //   onChange: (selected) {
              //     setState(() => selEstimasi = selected.value);
              //   },
              //   choiceType: S2ChoiceType.radios,
              //   choiceItems: choices.collEstimasi,
              //   modalType: S2ModalType.popupDialog,
              //   modalHeader: false,
              //   modalConfig: const S2ModalConfig(
              //     style: S2ModalStyle(
              //       elevation: 3,
              //       shape: RoundedRectangleBorder(
              //         borderRadius:
              //         BorderRadius.all(Radius.circular(20.0)),
              //       ),
              //     ),
              //   ),
              // ),
              Container(
                margin: EdgeInsets.all(12.0),
                child: TextField(
                  onTap: () {
                    dateTimePickerWidget(context);
                  },
                  readOnly: true,
                  cursorColor: primaryOrange,
                  style: TextStyle(color: Colors.black87, fontSize: 14),
                  controller: txtEstimasi,
                  keyboardType: TextInputType.datetime,
                  decoration: new InputDecoration(
                    //fillColor: Colors.black12,
                    filled: true,
                    labelText: 'Estimasi',
                    isDense: true,
                    contentPadding: EdgeInsets.all(2.0),
                  ),
                ),
              ),
              Container(
                margin: EdgeInsets.only(left: 10, top: 0, right: 10, bottom: 0),
                child: Row(children: <Widget>[
                  // Expanded(
                  //     child: ElevatedButton.icon(
                  //   icon: Icon(
                  //     Icons.cancel,
                  //     color: Colors.white,
                  //     size: 15.0,
                  //   ),
                  //   label: pmBtnLabel("Cancel"),
                  //   onPressed: () async {
                  //     print('cancel');
                  //   },
                  //   style: ElevatedButton.styleFrom(
                  //       elevation: 0.0,
                  //       backgroundColor: Colors.orangeAccent,
                  //       padding: EdgeInsets.symmetric(
                  //           horizontal: 5, vertical: 0),
                  //       textStyle: TextStyle(
                  //           fontSize: 12, fontWeight: FontWeight.bold)),
                  // )),
                  // SizedBox(width: 10),
                  Expanded(
                      child: ElevatedButton.icon(
                    icon: Icon(
                      Icons.save,
                      color: Colors.white,
                      size: 15.0,
                    ),
                    label: pmBtnLabel("Create"),
                    onPressed: () async {
                      print(fnWONUMBER);
                      print("METHOD_DETAIL ${METHOD_DETAIL}");
                      print(id_header);
                      if (txtOpnameVHCID.text == null ||
                          txtOpnameVHCID.text == '') {
                        alert(globalScaffoldKey.currentContext!, 0,
                            "Vehicle ID tidak boleh kosong", "error");
                      } else {
                        if (id_header > 0 && METHOD_DETAIL != '') {
                          showDialog(
                            context: globalScaffoldKey.currentContext!,
                            builder: (context) => new AlertDialog(
                              title: new Text('Information'),
                              content: new Text("Create new detail opname?"),
                              actions: <Widget>[
                                new ElevatedButton.icon(
                                  icon: Icon(
                                    Icons.cancel,
                                    color: Colors.white,
                                    size: 24.0,
                                  ),
                                  label: pmBtnLabel("Cancel"),
                                  onPressed: () async {
                                    Navigator.of(context, rootNavigator: true)
                                        .pop();
                                  },
                                  style: ElevatedButton.styleFrom(
                                      elevation: 0.0,
                                      backgroundColor: Colors.orangeAccent,
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 5, vertical: 0),
                                      textStyle: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold)),
                                ),
                                new SizedBox(width: 10),
                                new ElevatedButton.icon(
                                  icon: Icon(
                                    Icons.info,
                                    color: Colors.white,
                                    size: 24.0,
                                  ),
                                  label: pmBtnLabel("Ok"),
                                  onPressed: () async {
                                    Navigator.of(context, rootNavigator: true)
                                        .pop();
                                    createOpnameDetail(); //TEST
                                  },
                                  style: ElevatedButton.styleFrom(
                                      elevation: 0.0,
                                      backgroundColor: primaryOrange,
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 5, vertical: 0),
                                      textStyle: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold)),
                                ),
                              ],
                            ),
                          );
                        }

                        if (fnWONUMBER != '' && METHOD_DETAIL == 'PROSES') {
                          showDialog(
                            context: globalScaffoldKey.currentContext!,
                            builder: (context) => new AlertDialog(
                              title: new Text('Information'),
                              content: new Text("Create new detail opname?"),
                              actions: <Widget>[
                                new ElevatedButton.icon(
                                  icon: Icon(
                                    Icons.cancel,
                                    color: Colors.white,
                                    size: 24.0,
                                  ),
                                  label: pmBtnLabel("Cancel"),
                                  onPressed: () async {
                                    Navigator.of(context, rootNavigator: true)
                                        .pop();
                                  },
                                  style: ElevatedButton.styleFrom(
                                      elevation: 0.0,
                                      backgroundColor: Colors.orangeAccent,
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 5, vertical: 0),
                                      textStyle: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold)),
                                ),
                                new SizedBox(width: 10),
                                new ElevatedButton.icon(
                                  icon: Icon(
                                    Icons.info,
                                    color: Colors.white,
                                    size: 24.0,
                                  ),
                                  label: pmBtnLabel("Ok"),
                                  onPressed: () async {
                                    Navigator.of(context, rootNavigator: true)
                                        .pop();
                                    createOpnameDetailProses();
                                  },
                                  style: ElevatedButton.styleFrom(
                                      elevation: 0.0,
                                      backgroundColor: primaryOrange,
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 5, vertical: 0),
                                      textStyle: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold)),
                                ),
                              ],
                            ),
                          );
                        }

                        if (fnWONUMBERQC != '' && METHOD_DETAIL == 'QC') {
                          showDialog(
                            context: globalScaffoldKey.currentContext!,
                            builder: (context) => new AlertDialog(
                              title: new Text('Information'),
                              content: new Text("Create new detail opname?"),
                              actions: <Widget>[
                                new ElevatedButton.icon(
                                  icon: Icon(
                                    Icons.cancel,
                                    color: Colors.white,
                                    size: 24.0,
                                  ),
                                  label: pmBtnLabel("Cancel"),
                                  onPressed: () async {
                                    Navigator.of(context, rootNavigator: true)
                                        .pop();
                                  },
                                  style: ElevatedButton.styleFrom(
                                      elevation: 0.0,
                                      backgroundColor: Colors.orangeAccent,
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 5, vertical: 0),
                                      textStyle: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold)),
                                ),
                                new SizedBox(width: 10),
                                new ElevatedButton.icon(
                                  icon: Icon(
                                    Icons.info,
                                    color: Colors.white,
                                    size: 24.0,
                                  ),
                                  label: pmBtnLabel("Ok"),
                                  onPressed: () async {
                                    Navigator.of(context, rootNavigator: true)
                                        .pop();
                                    createOpnameDetailQC();
                                  },
                                  style: ElevatedButton.styleFrom(
                                      elevation: 0.0,
                                      backgroundColor: primaryOrange,
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 5, vertical: 0),
                                      textStyle: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold)),
                                ),
                              ],
                            ),
                          );
                        }
                        print('save detail opname');
                      }
                    },
                    style: ElevatedButton.styleFrom(
                        elevation: 0.0,
                        backgroundColor: primaryOrange,
                        padding:
                            EdgeInsets.symmetric(horizontal: 5, vertical: 0),
                        textStyle: TextStyle(
                            fontSize: 14, fontWeight: FontWeight.bold)),
                  )),
                  SizedBox(width: 5),
                  Expanded(
                      child: ElevatedButton.icon(
                    icon: Icon(
                      Icons.book,
                      color: Colors.white,
                      size: 15.0,
                    ),
                    label: pmBtnLabel("List Detail"),
                    onPressed: () async {
                      print("Button List Detail Opname");
                      //txtOpnameVHCID.text = 'B 9474 YU/B 9474 YU'; //DEV
                      //id_header = 3740;
                      if (txtOpnameVHCID.text == null ||
                          txtOpnameVHCID.text == '') {
                        alert(globalScaffoldKey.currentContext!, 0,
                            "Vehicle ID tidak boleh kosong", "error");
                      } else {
                        dataListOpnameDetail = [];
                        await getListDataOpnameDetail(
                            true, id_header.toString(), txtOpnameVHCID.text);

                        await Future.delayed(Duration(milliseconds: 1));
                        if (dataListOpnameDetail.length > 0) {
                          //Navigator.of(context).pop(false);
                          await Future.delayed(Duration(milliseconds: 1));
                          showDialog(
                              context: context,
                              builder: (BuildContext context) {
                                return AlertDialog(
                                    insetPadding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 24),
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(16)),
                                    backgroundColor: cardColor,
                                    titlePadding: const EdgeInsets.fromLTRB(
                                        16, 16, 16, 0),
                                    contentPadding: const EdgeInsets.fromLTRB(
                                        12, 12, 12, 8),
                                    actionsPadding: const EdgeInsets.fromLTRB(
                                        12, 0, 12, 12),
                                    title: Row(
                                      children: [
                                        Icon(Icons.inventory_2_outlined,
                                            color: darkOrange, size: 22),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            'List Detail',
                                            style: TextStyle(
                                              color: darkOrange,
                                              fontWeight: FontWeight.w700,
                                              fontSize: 16,
                                            ),
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 8, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: lightOrange,
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                          child: Text(
                                            '${dataListOpnameDetail.length}',
                                            style: TextStyle(
                                              color: primaryOrange,
                                              fontWeight: FontWeight.w700,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    content: listDataOpnameDetail(context),
                                    actions: <Widget>[
                                      Flex(
                                        direction: Axis.horizontal,
                                        children: [
                                          Expanded(
                                              child: ElevatedButton.icon(
                                            icon: Icon(
                                              Icons.book,
                                              color: Colors.white,
                                              size: 15.0,
                                            ),
                                            label: pmBtnLabel(
                                                "Approve"), //Approve Opname
                                            onPressed: () async {
                                              //selEstimasi = "1";
                                              //id_header=88;
                                              //print('getAkses("FO") ${getAkses("FO")}');
                                              if (username == "ADMIN" ||
                                                  getAkses("SA")) {
                                                if (txtOpnameVHCID.text ==
                                                        null ||
                                                    txtOpnameVHCID.text == '') {
                                                  alert(
                                                      globalScaffoldKey
                                                          .currentContext!,
                                                      0,
                                                      "Vehicle ID tidak boleh kosong",
                                                      "error");
                                                } else if (id_header <= 0) {
                                                  alert(
                                                      globalScaffoldKey
                                                          .currentContext!,
                                                      0,
                                                      "ID Opname tidak boleh kosong",
                                                      "error");
                                                } else if (selEstimasi ==
                                                        null ||
                                                    selEstimasi == "") {
                                                  alert(
                                                      globalScaffoldKey
                                                          .currentContext!,
                                                      0,
                                                      "Estimasi tidak boleh kosong 2",
                                                      "error");
                                                } else {
                                                  Navigator.of(context)
                                                      .pop(false);
                                                  showDialog(
                                                    context: context,
                                                    builder: (context) =>
                                                        new AlertDialog(
                                                      title: new Text(
                                                          'Information'),
                                                      //content:
                                                      //new Text("Save new request service?"),
                                                      content: Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .stretch,
                                                        //position
                                                        mainAxisSize:
                                                            MainAxisSize.min,
                                                        // wrap content in flutter
                                                        children: <Widget>[
                                                          Container(
                                                            margin:
                                                                EdgeInsets.all(
                                                                    10.0),
                                                            child: Text(
                                                                "Approve this data?"),
                                                          ),
                                                        ],
                                                      ),
                                                      actions: <Widget>[
                                                        new ElevatedButton.icon(
                                                          icon: Icon(
                                                            Icons.delete,
                                                            color: Colors.white,
                                                            size: 20.0,
                                                          ),
                                                          label: pmBtnLabel(
                                                              "Approve"),
                                                          onPressed: () async {
                                                            Navigator.of(
                                                                    context)
                                                                .pop(false);
                                                            await Future.delayed(
                                                                Duration(
                                                                    milliseconds:
                                                                        1));
                                                            await ApproveOpnameDetail(
                                                                true,
                                                                txtOpnameVHCID
                                                                    .text,
                                                                id_header
                                                                    .toString());
                                                          },
                                                          style: ElevatedButton.styleFrom(
                                                              elevation: 0.0,
                                                              backgroundColor:
                                                                  Colors.blue,
                                                              padding: EdgeInsets
                                                                  .symmetric(
                                                                      horizontal:
                                                                          10,
                                                                      vertical:
                                                                          0),
                                                              textStyle: TextStyle(
                                                                  fontSize: 10,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold)),
                                                        ),
                                                        new ElevatedButton.icon(
                                                          icon: Icon(
                                                            Icons.save,
                                                            color: Colors.white,
                                                            size: 20.0,
                                                          ),
                                                          label: pmBtnLabel(
                                                              "Close"),
                                                          onPressed: () async {
                                                            Navigator.of(
                                                                    context)
                                                                .pop(false);
                                                          },
                                                          style: ElevatedButton.styleFrom(
                                                              elevation: 0.0,
                                                              backgroundColor:
                                                                  Colors
                                                                      .orangeAccent,
                                                              padding: EdgeInsets
                                                                  .symmetric(
                                                                      horizontal:
                                                                          10,
                                                                      vertical:
                                                                          0),
                                                              textStyle: TextStyle(
                                                                  fontSize: 10,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold)),
                                                        ),
                                                      ],
                                                    ),
                                                  );
                                                }
                                              } else {
                                                alert(
                                                    globalScaffoldKey
                                                        .currentContext!,
                                                    0,
                                                    "Anda tidak punya izin untuk melakukan approval",
                                                    "error");
                                              }
                                            },
                                            style: ElevatedButton.styleFrom(
                                                elevation: 0.0,
                                                backgroundColor: primaryOrange,
                                                padding: EdgeInsets.symmetric(
                                                    horizontal: 5, vertical: 0),
                                                textStyle: TextStyle(
                                                    fontSize: 12,
                                                    fontWeight:
                                                        FontWeight.bold)),
                                          )),
                                        ],
                                      ),
                                    ]);
                              });
                        } else {
                          //Navigator.of(context).pop(false);
                          await Future.delayed(Duration(milliseconds: 1));
                          alert(context, 2, "tidak ada data yang di temukan",
                              "warning");
                        }
                      }
                    },
                    style: ElevatedButton.styleFrom(
                        elevation: 0.0,
                        backgroundColor: primaryOrange,
                        padding:
                            EdgeInsets.symmetric(horizontal: 5, vertical: 0),
                        textStyle: TextStyle(
                            fontSize: 14, fontWeight: FontWeight.bold)),
                  )),
                  //SizedBox(width: 5),
                ]),
              ),
              Container(
                margin:
                    EdgeInsets.only(left: 10, top: 0, right: 10, bottom: 50),
                child: Row(children: <Widget>[
                  Expanded(
                      child: ElevatedButton.icon(
                    icon: Icon(
                      Icons.cancel,
                      color: Colors.white,
                      size: 15.0,
                    ),
                    label: pmBtnLabel("Clear"),
                    onPressed: () async {
                      setState(() {
                        btnNameCreatePR = "Create PR";
                        isCreatePrNumber = false;
                        txtPrNumber.text = "";
                        id_header = 0;
                        wonumberopname = "";
                        txtOpnameVHCID.text = "";
                        txtOpnameMerk.text = "";
                        txtOpnameWONUMBER.text = "";
                        txtGenuineNoOpname.text = "";
                        txtItemID.text = "";
                        txtPartName.text = "";
                        selKatalog = "";
                        selStatusItem = "";
                        txtTypeID.text = "";
                        txtTypeAccess.text = "";
                        txtEstimasi.text = "";
                        selEstimasi = "";
                        METHOD_DETAIL = '';
                        fnVHCID = '';
                        fnSTARTKM = '';
                        fnWONUMBER = '';
                        fnSRNUMBER = '';
                        fnWONUMBERQC = '';
                        nama_katalog = '';
                        status_apr = 'NEW';
                        tab_name = '';
                      });
                    },
                    style: ElevatedButton.styleFrom(
                        elevation: 0.0,
                        backgroundColor: Colors.orangeAccent,
                        padding:
                            EdgeInsets.symmetric(horizontal: 5, vertical: 0),
                        textStyle: TextStyle(
                            fontSize: 14, fontWeight: FontWeight.bold)),
                  )),
                ]),
              ),
            ],
          ),
        ),
      );
    } else {
      return Container(
          child: Center(
        child: Text(
          "Anda tidak punya akses",
          textAlign: TextAlign.center,
        ),
      ));
    }
  }

  List<Map<String, dynamic>> dataListItemForeman = [];
  TextEditingController txtSearchPartnameForeman = new TextEditingController();

  Future getListDataItemForeman(String wonumber_detail) async {
    try {
      EasyLoading.show();

      var url =
          "${BASE_URL}api/inventory/list_inventory_trans.jsp?method=list-inventory-trans2-v1&wonumber=${wonumber_detail}";

      var urlData = Uri.parse(url);
      //var encoded = Uri.encodeFull(urlData);
      print(urlData);
      Uri myUri = urlData;
      var response =
          await http.get(myUri, headers: {"Accept": "application/json"});
      if (response.statusCode == 200) {
        //print(jsonDecode(response.body));
        setState(() {
          print(jsonDecode(response.body));
          dataListItemSearch = (jsonDecode(response.body) as List)
              .map((dynamic e) => e as Map<String, dynamic>)
              .toList();
          // var jsonData = {"id_detail": "18154", "item_id": "00-66-06-01", "quantity": 1, "merk": "HINO", "type": "GENUINE", "accessories": "STD", "part_name": "ALTERNATOR ASSY", "genuine_no": "27060-E0270", "item_size": "12 VOLT", "id_header": "16308"};
          // var jsonData1 = {"id_detail": "18155", "item_id": "00-66-06-01", "quantity": 1, "merk": "HINO", "type": "GENUINE", "accessories": "STD", "part_name": "ALTERNATOR ASSY", "genuine_no": "27060-E0270", "item_size": "12 VOLT", "id_header": "16308"};
          // var jsonData2 = {"id_detail": "18156", "item_id": "00-66-06-01", "quantity": 1, "merk": "HINO", "type": "GENUINE", "accessories": "STD", "part_name": "ALTERNATOR ASSY", "genuine_no": "27060-E0270", "item_size": "12 VOLT", "id_header": "16308"};
          // var jsonData3 = {"id_detail": "18157", "item_id": "00-66-06-01", "quantity": 1, "merk": "HINO", "type": "GENUINE", "accessories": "STD", "part_name": "ALTERNATOR ASSY", "genuine_no": "27060-E0270", "item_size": "12 VOLT", "id_header": "16308"};
          // var jsonData4 = {"id_detail": "18158", "item_id": "00-66-06-01", "quantity": 1, "merk": "HINO", "type": "GENUINE", "accessories": "STD", "part_name": "ALTERNATOR ASSY", "genuine_no": "27060-E0270", "item_size": "12 VOLT", "id_header": "16308"};
          // var jsonData5 = {"id_detail": "18159", "item_id": "00-66-06-01", "quantity": 1, "merk": "HINO", "type": "GENUINE", "accessories": "STD", "part_name": "ALTERNATOR ASSY", "genuine_no": "27060-E0270", "item_size": "12 VOLT", "id_header": "16308"};
          // var jsonData6 = {"id_detail": "181589", "item_id": "00-66-06-01", "quantity": 1, "merk": "HINO", "type": "GENUINE", "accessories": "STD", "part_name": "ALTERNATOR ASSY", "genuine_no": "27060-E0270", "item_size": "12 VOLT", "id_header": "16308"};
          // var jsonData7 = {"id_detail": "181587", "item_id": "00-66-06-01", "quantity": 1, "merk": "HINO", "type": "GENUINE", "accessories": "STD", "part_name": "ALTERNATOR ASSY", "genuine_no": "27060-E0270", "item_size": "12 VOLT", "id_header": "16308"};
          // var jsonData8 = {"id_detail": "181857", "item_id": "00-66-06-01", "quantity": 1, "merk": "HINO", "type": "GENUINE", "accessories": "STD", "part_name": "ALTERNATOR ASSY", "genuine_no": "27060-E0270", "item_size": "12 VOLT", "id_header": "16308"};

          // dataListItemSearch.add(jsonData);
          // dataListItemSearch.add(jsonData1);
          // dataListItemSearch.add(jsonData2);
          // dataListItemSearch.add(jsonData3);
          // dataListItemSearch.add(jsonData4);
          // dataListItemSearch.add(jsonData5);
          // dataListItemSearch.add(jsonData6);
          // dataListItemSearch.add(jsonData7);
          // dataListItemSearch.add(jsonData8);
        });
      } else {
        alert(globalScaffoldKey.currentContext!, 0, "Gagal load data item",
            "error");
      }
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
    } catch (e) {
      alert(globalScaffoldKey.currentContext!, 0, "Client, Load data item",
          "error");
      print(e.toString());
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
    }
  }

  Widget _buildListViewStartFOREMAN(BuildContext context) {
    //if (getAkses("MT") || username == "ADMIN") {
    //print("getAkses('FO') ${getAkses("FO")}");
    if (_hasSrTab('SR_TAB_FOREMAN')) {
      return SingleChildScrollView(
        //shrinkWrap: true,
        padding: EdgeInsets.all(2.0),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            Container(
              margin: EdgeInsets.all(12.0),
              child: TextField(
                controller: txtSearchVehicleStart,
                cursorColor: primaryOrange,
                style: TextStyle(color: Colors.black87, fontSize: 14),
                decoration: softDecoration(
                  label: "Search",
                  hint: "Search nopol/locid",
                  suffixIcon: IconButton(
                    onPressed: () {
                      getJSONData(true, txtSearchVehicleStart.text);
                    },
                    icon: Icon(Icons.search, color: primaryOrange),
                  ),
                  prefixIcon: Icon(Icons.search, color: primaryOrange),
                ),
              ),
            ),
            Container(
                child: ListView.builder(
                    scrollDirection: Axis.vertical,
                    shrinkWrap: true,
                    physics: ScrollPhysics(),
                    //padding: const EdgeInsets.all(5.0),
                    padding: const EdgeInsets.only(
                        top: 5.0, left: 5.0, right: 5.0, bottom: 300),
                    itemCount: dataListOprsStart == null
                        ? 0
                        : dataListOprsStart.length,
                    itemBuilder: (context, index) {
                      return _buildDListRequestOprsStartFOREMAN(
                          dataListOprsStart[index], index);
                    }))
          ],
        ),
      );
    } else {
      return Container(
          child: Center(
        child: Text(
          "Anda tidak punya akses",
          textAlign: TextAlign.center,
        ),
      ));
    }
  }

  Widget _buildListViewFinish(BuildContext context) {
    if (_hasSrTab('SR_TAB_PROSES')) {
      return SingleChildScrollView(
          //shrinkWrap: true,
          padding: EdgeInsets.all(2.0),
          clipBehavior: Clip.antiAlias,
          //margin: EdgeInsets.only(left: 0, top: 0, right: 0, bottom: 5),
          //onRefresh: getJSONData,
          child: Column(
            children: [
              Container(
                margin: EdgeInsets.all(12.0),
                child: TextField(
                  controller: txtSearchVehicleFinish,
                  cursorColor: primaryOrange,
                  style: TextStyle(color: Colors.black87, fontSize: 14),
                  decoration: softDecoration(
                    label: "Search",
                    hint: "Search nopol/wo/sr number",
                    suffixIcon: IconButton(
                      onPressed: () {
                        getJSONDataFinish(false, txtSearchVehicleFinish.text);
                      },
                      icon: Icon(Icons.search, color: primaryOrange),
                    ),
                    prefixIcon: Icon(Icons.search, color: primaryOrange),
                  ),
                ),
              ),
              Container(
                //padding: const EdgeInsets.all(8.0),
                child: ListView.builder(
                    scrollDirection: Axis.vertical,
                    shrinkWrap: true,
                    physics: ScrollPhysics(),
                    //padding: const EdgeInsets.all(5.0),
                    padding: const EdgeInsets.only(
                        top: 5.0, left: 5.0, right: 5.0, bottom: 300),
                    itemCount: dataListOprsFinish == null
                        ? 0
                        : dataListOprsFinish.length,
                    itemBuilder: (context, index) {
                      //PROSES
                      return _buildDListRequestOprsFinish(
                          dataListOprsFinish[index], index);
                    }),
              )
            ],
          ));
    } else {
      return Container(
          child: Center(
        child: Text(
          "Anda tidak punya akses",
          textAlign: TextAlign.center,
        ),
      ));
    }
  }

  Widget _buildListViewQC(BuildContext context) {
    // print(getAkses("MT"));
    // print(username);
    // if (getAkses("MT") || username == "ADMIN") {
    if (_hasSrTab('SR_TAB_QC')) {
      return SingleChildScrollView(
          //shrinkWrap: true,
          padding: EdgeInsets.all(2.0),
          clipBehavior: Clip.antiAlias,
          //margin: EdgeInsets.only(left: 0, top: 0, right: 0, bottom: 5),
          //onRefresh: getJSONData,
          child: Column(
            children: [
              Container(
                margin: EdgeInsets.all(12.0),
                child: TextField(
                  controller: txtSearchVehicleQC,
                  cursorColor: primaryOrange,
                  style: TextStyle(color: Colors.black87, fontSize: 14),
                  decoration: softDecoration(
                    label: "Search",
                    hint: "Search nopol/wo/sr number",
                    suffixIcon: IconButton(
                      onPressed: () {
                        getJSONDataQC(true, txtSearchVehicleQC.text);
                      },
                      icon: Icon(Icons.search, color: primaryOrange),
                    ),
                    prefixIcon: Icon(Icons.search, color: primaryOrange),
                  ),
                ),
              ),
              Container(
                //padding: const EdgeInsets.all(8.0),
                child: ListView.builder(
                    scrollDirection: Axis.vertical,
                    shrinkWrap: true,
                    physics: ScrollPhysics(),
                    //padding: const EdgeInsets.all(5.0),
                    padding: const EdgeInsets.only(
                        top: 5.0, left: 5.0, right: 5.0, bottom: 300),
                    itemCount:
                        dataListOprsQC == null ? 0 : dataListOprsQC.length,
                    itemBuilder: (context, index) {
                      return _buildDListRequestOprQC(
                          dataListOprsQC[index], index);
                    }),
              )
            ],
          ));
    } else {
      return Container(
          child: Center(
        child: Text(
          "Anda tidak punya akses",
          textAlign: TextAlign.center,
        ),
      ));
    }
  }

//OK
  Widget _buildDListRequestOprsStartFOREMAN(dynamic item, int index) {
    return _pmListCard(
      title: "SR : ${_s(item['srnumber'])}",
      rows: [
        _kv("SR DateTime", (item['requestdate'] ?? '').toString()),
        _kv("Original SR Number", (item['orisrnumber'] ?? '').toString()),
        _kv("VHCID", (item['vhcid'] ?? '').toString()),
        _kv("LOCID", (item['srlocid'] ?? '').toString()),
        _kv("DRV. NAME", (item['drvname'] ?? '').toString()),
        _kv("Notes", (item['srnotes'] ?? '').toString()),
      ],
      actions: _ButtonListSrForeman(globalScaffoldKey.currentContext!, item),
    );
  }

  Widget _ButtonListSrForeman(BuildContext context, dynamic item) {
    if (_hasSrTab('SR_TAB_FOREMAN')) {
      return Container(
        width: MediaQuery.of(context).size.width,
        padding: EdgeInsets.all(10.0),
        decoration: BoxDecoration(color: Color.fromRGBO(230, 232, 238, .9)),
        child: Container(
          child: Row(children: <Widget>[
            Expanded(
                child: ElevatedButton.icon(
              icon: Icon(
                Icons.list,
                color: Colors.white,
                size: 15.0,
              ),
              label: Text("Opname", style: TextStyle(color: Colors.white)),
              onPressed: () async {
                print('OPNAME FOREMAN LIST ${item['wodwonbr']}');
                print('show dialog');
                txtOpnameWONUMBER.text = item['srnumber'];
                wonumberopname = item['wodwonbr'];
                await getListDataItemForeman(item["wodwonbr"]);
                if (dataListItemSearch.length > 0) {
                  print("item ${item['id_header'].toString()}");
                  listSRNumberOpnameDetail = item['srnumber'];
                  listOpnameVHCID = item['vhcid'];
                  //print(dataListItemSearch);
                }

                await _showOpnameDetailDialog(context);
              },
              style: ElevatedButton.styleFrom(
                  elevation: 0.0,
                  backgroundColor: primaryOrange,
                  padding: EdgeInsets.symmetric(horizontal: 5, vertical: 10),
                  textStyle:
                      TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            )),
            SizedBox(width: 2),
            Expanded(
                child: ElevatedButton.icon(
              icon: Icon(
                Icons.delete,
                color: Colors.white,
                size: 15.0,
              ),
              label: pmBtnLabel("Cancel"),
              onPressed: () async {
                showDialog(
                  context: globalScaffoldKey.currentContext!,
                  builder: (context) => pmAlertDialog(
                    title: 'Information',
                    content: Text("Cancel data ${item['srnumber']}"),
                    actions: <Widget>[
                      ElevatedButton(
                        onPressed: () {
                          Navigator.of(globalScaffoldKey.currentContext!)
                              .pop(false);
                        },
                        child: pmBtnLabel('No'),
                        style: pmBtnStyle(Colors.grey.shade500),
                      ),
                      ElevatedButton(
                        onPressed: () async {
                          //_tabController.animateTo(0);
                          Navigator.of(globalScaffoldKey.currentContext!)
                              .pop(false);
                          cancelRequestService(
                              item['srnumber'], item['vhcid'], item['drvid']);
                          //
                        },
                        child: pmBtnLabel('Ok'),
                        style: pmBtnStyle(primaryOrange),
                      ),
                    ],
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                  elevation: 0.0,
                  backgroundColor: Colors.redAccent,
                  padding: EdgeInsets.symmetric(horizontal: 5, vertical: 10),
                  textStyle:
                      TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            )),
            SizedBox(width: 2),
            Expanded(
                child: ElevatedButton.icon(
              icon: Icon(
                Icons.edit,
                color: Colors.white,
                size: 15.0,
              ),
              label: pmBtnLabel("WO Start"), //
              onPressed: () async {
                resetTeks();
                _showDialogStartWo(context, item);
              },
              style: ElevatedButton.styleFrom(
                  elevation: 0.0,
                  backgroundColor: primaryOrange,
                  padding: EdgeInsets.symmetric(horizontal: 5, vertical: 10),
                  textStyle:
                      TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            )),
          ]),
        ),
      );
    } else {
      if (getAkses("OP") || username == "ADMIN") {
        return Container(
          width: MediaQuery.of(context).size.width,
          padding: EdgeInsets.all(10.0),
          decoration: BoxDecoration(color: Color.fromRGBO(230, 232, 238, .9)),
          child: Container(
            child: Row(children: <Widget>[
              Expanded(
                  child: ElevatedButton.icon(
                icon: Icon(
                  Icons.edit,
                  color: Colors.white,
                  size: 15.0,
                ),
                label: pmBtnLabel("Edit"),
                onPressed: () async {
                  showDialog(
                    context: globalScaffoldKey.currentContext!,
                    builder: (context) => pmAlertDialog(
                      title: 'Information',
                      content: Text("Edit data ${item['srnumber']}"),
                      actions: <Widget>[
                        ElevatedButton(
                          onPressed: () {
                            Navigator.of(globalScaffoldKey.currentContext!)
                                .pop(false);
                            resetTeks();
                          },
                          child: pmBtnLabel('No'),
                          style: pmBtnStyle(Colors.grey.shade500),
                        ),
                        ElevatedButton(
                          onPressed: () async {
                            //_tabController.animateTo(0);
                            setState(() {
                              is_edit_req = true;
                              txtSRNumber.text = item['srnumber'];
                              txtDate.text = item['requestdate'];
                              txtSrType.text = item['srtypeiddesc'];
                              txtSrTypeId.text = item['srtypeid'];
                              txtDriverIdList.text = item['drvid'];
                              txtVehicleIdList.text = item['vhcid'];
                              txtVehicleName.text = item['vhcid'];
                              txtDriverName.text = item['drvname'];
                              txtNotes.text = item['srnotes'];
                              txtKM.text = item['srkm'];
                              srnumber = item['srnumber'];
                              txtCabangId.text = item['srlocid'];
                              btnSubmitText = bUpdate;
                            });
                            Navigator.of(globalScaffoldKey.currentContext!)
                                .pop(false);
                            await Future.delayed(Duration(milliseconds: 50));
                            _openSrTab('SR_TAB_CREATE');
                            //
                          },
                          child: pmBtnLabel('Ok'),
                          style: pmBtnStyle(primaryOrange),
                        ),
                      ],
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                    elevation: 0.0,
                    backgroundColor: Colors.orangeAccent,
                    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                    textStyle:
                        TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              )),
            ]),
          ),
        );
      } else {
        return Container();
      }
    }
  }

  Widget _ButtonListSr(BuildContext context, dynamic item) {
    if (getAkses("OP") || username == "ADMIN") {
      return Container(
        width: MediaQuery.of(context).size.width,
        padding: EdgeInsets.all(10.0),
        decoration: BoxDecoration(color: Color.fromRGBO(230, 232, 238, .9)),
        child: Container(
          child: Row(children: <Widget>[
            Expanded(
                child: ElevatedButton.icon(
              icon: Icon(
                Icons.edit,
                color: Colors.white,
                size: 15.0,
              ),
              label: pmBtnLabel("Edit"),
              onPressed: () async {
                showDialog(
                  context: globalScaffoldKey.currentContext!,
                  builder: (context) => pmAlertDialog(
                    title: 'Information',
                    content: Text("Edit data ${item['srnumber']}"),
                    actions: <Widget>[
                      ElevatedButton(
                        onPressed: () {
                          Navigator.of(globalScaffoldKey.currentContext!)
                              .pop(false);
                          resetTeks();
                        },
                        child: pmBtnLabel('No'),
                        style: pmBtnStyle(Colors.grey.shade500),
                      ),
                      ElevatedButton(
                        onPressed: () async {
                          //_tabController.animateTo(0);
                          setState(() {
                            is_edit_req = true;
                            txtSRNumber.text = item['srnumber'];
                            txtDate.text = item['requestdate'];
                            txtSrType.text = item['srtypeiddesc'];
                            txtSrTypeId.text = item['srtypeid'];
                            txtDriverIdList.text = item['drvid'];
                            txtVehicleIdList.text = item['vhcid'];
                            txtVehicleName.text = item['vhcid'];
                            txtDriverName.text = item['drvname'];
                            txtNotes.text = item['srnotes'];
                            txtKM.text = item['srkm'];
                            srnumber = item['srnumber'];
                            txtCabangId.text = item['srlocid'];
                            btnSubmitText = bUpdate;
                          });
                          Navigator.of(globalScaffoldKey.currentContext!)
                              .pop(false);
                          await Future.delayed(Duration(milliseconds: 50));
                          _openSrTab('SR_TAB_CREATE');
                          //
                        },
                        child: pmBtnLabel('Ok'),
                        style: pmBtnStyle(primaryOrange),
                      ),
                    ],
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                  elevation: 0.0,
                  backgroundColor: Colors.orangeAccent,
                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  textStyle:
                      TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            )),
            SizedBox(width: 10),
            Expanded(
                child: ElevatedButton.icon(
              icon: Icon(
                Icons.delete,
                color: Colors.white,
                size: 15.0,
              ),
              label: pmBtnLabel("Cancel"),
              onPressed: () async {
                showDialog(
                  context: globalScaffoldKey.currentContext!,
                  builder: (context) => pmAlertDialog(
                    title: 'Information',
                    content: Text("Cancel data ${item['srnumber']}"),
                    actions: <Widget>[
                      ElevatedButton(
                        onPressed: () {
                          Navigator.of(globalScaffoldKey.currentContext!)
                              .pop(false);
                        },
                        child: pmBtnLabel('No'),
                        style: pmBtnStyle(Colors.grey.shade500),
                      ),
                      ElevatedButton(
                        onPressed: () async {
                          //_tabController.animateTo(0);
                          Navigator.of(globalScaffoldKey.currentContext!)
                              .pop(false);
                          cancelRequestService(
                              item['srnumber'], item['vhcid'], item['drvid']);
                          //
                        },
                        child: pmBtnLabel('Ok'),
                        style: pmBtnStyle(primaryOrange),
                      ),
                    ],
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                  elevation: 0.0,
                  backgroundColor: Colors.redAccent,
                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  textStyle:
                      TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            )),
            SizedBox(width: 10),
            Expanded(
                child: ElevatedButton.icon(
              icon: Icon(
                Icons.edit,
                color: Colors.white,
                size: 15.0,
              ),
              label: pmBtnLabel("Start"),
              onPressed: () async {
                resetTeks();
                _showDialogStartWo(context, item);
              },
              style: ElevatedButton.styleFrom(
                  elevation: 0.0,
                  backgroundColor: primaryOrange,
                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  textStyle:
                      TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            )),
          ]),
        ),
      );
    } else {
      if (getAkses("OP") || username == "ADMIN") {
        return Container(
          width: MediaQuery.of(context).size.width,
          padding: EdgeInsets.all(10.0),
          decoration: BoxDecoration(color: Color.fromRGBO(230, 232, 238, .9)),
          child: Container(
            child: Row(children: <Widget>[
              Expanded(
                  child: ElevatedButton.icon(
                icon: Icon(
                  Icons.edit,
                  color: Colors.white,
                  size: 15.0,
                ),
                label: pmBtnLabel("Edit"),
                onPressed: () async {
                  showDialog(
                    context: globalScaffoldKey.currentContext!,
                    builder: (context) => pmAlertDialog(
                      title: 'Information',
                      content: Text("Edit data ${item['srnumber']}"),
                      actions: <Widget>[
                        ElevatedButton(
                          onPressed: () {
                            Navigator.of(globalScaffoldKey.currentContext!)
                                .pop(false);
                            resetTeks();
                          },
                          child: pmBtnLabel('No'),
                          style: pmBtnStyle(Colors.grey.shade500),
                        ),
                        ElevatedButton(
                          onPressed: () async {
                            //_tabController.animateTo(0);
                            setState(() {
                              is_edit_req = true;
                              txtSRNumber.text = item['srnumber'];
                              txtDate.text = item['requestdate'];
                              txtSrType.text = item['srtypeiddesc'];
                              txtSrTypeId.text = item['srtypeid'];
                              txtDriverIdList.text = item['drvid'];
                              txtVehicleIdList.text = item['vhcid'];
                              txtVehicleName.text = item['vhcid'];
                              txtDriverName.text = item['drvname'];
                              txtNotes.text = item['srnotes'];
                              txtKM.text = item['srkm'];
                              srnumber = item['srnumber'];
                              txtCabangId.text = item['srlocid'];
                              btnSubmitText = bUpdate;
                            });
                            Navigator.of(globalScaffoldKey.currentContext!)
                                .pop(false);
                            await Future.delayed(Duration(milliseconds: 50));
                            _openSrTab('SR_TAB_CREATE');
                            //
                          },
                          child: pmBtnLabel('Ok'),
                          style: pmBtnStyle(primaryOrange),
                        ),
                      ],
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                    elevation: 0.0,
                    backgroundColor: Colors.orangeAccent,
                    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                    textStyle:
                        TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              )),
            ]),
          ),
        );
      } else {
        return Container();
      }
    }
  }

  //PROSES//
  Widget _buildDListRequestOprsFinish(dynamic item, int index) {
    return _pmListCard(
      title: "SR Number : ${_s(item['srnumber'])}",
      rows: [
        _kv("WO Number", (item['wodwonbr'] ?? '').toString()),
        _kv("VHCID", (item['vhcid'] ?? '').toString()),
        _kv("DRV. NAME", (item['drvname'] ?? '').toString()),
        _kv("Notes", (item['srnotes'] ?? '').toString()),
      ],
      actions: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: ElevatedButton.icon(
                  icon: const Icon(
                    Icons.build_circle,
                    color: Colors.white,
                    size: 16.0,
                  ),
                  label: pmBtnLabel("Add/Update"),
                  onPressed: () async {
                    mechanicID = null;

                    SharedPreferences prefs =
                        await SharedPreferences.getInstance();

                    prefs.setString("wo_mcn_detail", item['wodwonbr']);
                    prefs.setString("srnumber_mcn_detail", item['srnumber']);

                    EasyLoading.show();

                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ViewListMcnDetail(),
                      ),
                    );
                  },
                  style: pmBtnStyle(primaryOrange),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                  icon: const Icon(
                    Icons.list_alt,
                    color: Colors.white,
                    size: 16.0,
                  ),
                  label: pmBtnLabel("Detail List."),
                  onPressed: () async {
                    await getListDataListMechanic(item['wodwonbr']);

                    if (dataListMechanicProses.isNotEmpty) {
                      showDialog(
                        context: context, //
                        builder: (BuildContext context) {
                          return AlertDialog(
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16)),
                            backgroundColor: cardColor,
                            title: Text(
                              'List Detail Mechanic',
                              style: TextStyle(
                                  color: darkOrange,
                                  fontWeight: FontWeight.w600),
                            ),
                            content: listDataMechanicProses(context),
                            actions: <Widget>[
                              ElevatedButton.icon(
                                icon: Icon(
                                  Icons.close,
                                  color: Colors.white,
                                  size: 16.0,
                                ),
                                label: pmBtnLabel("Close"),
                                onPressed: () {
                                  Navigator.of(context).pop(false);
                                },
                                style: ElevatedButton.styleFrom(
                                  elevation: 0.0,
                                  backgroundColor: Colors.orangeAccent,
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 8),
                                  textStyle: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          );
                        },
                      );
                    }
                  },
                  style: pmBtnStyle(accentOrange2),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              icon: const Icon(
                Icons.inventory_2_rounded,
                color: Colors.white,
                size: 16.0,
              ),
              label: pmBtnLabel("Opname"),
              onPressed: () async {
                print('OPNAME PROSES ${item['wodwonbr']}');
                await getListDataItemForeman(item["wodwonbr"]);
                txtOpnameWONUMBER.text = item['srnumber'];
                wonumberopname = item['wodwonbr'];
                if (dataListItemSearch.length > 0) {
                  listSRNumberOpnameDetail = item['srnumber'];
                  listOpnameVHCID = item['vhcid'];
                }
                await _showOpnameDetailDialog(context);
              },
              style: pmBtnStyle(accentOrange),
            ),
          ),
        ],
      ),
    );
  }

  void _showCatatanDialogQC(BuildContext context, dynamic item) {
    final TextEditingController txtCatatan = TextEditingController();
    final String existingNote = (item['srnotes'] ?? '').toString();
    // if (existingNote.isNotEmpty && existingNote != '-') {
    //   txtCatatan.text = existingNote;
    // }

    final stt.SpeechToText speech = stt.SpeechToText();
    bool isListening = false;
    bool isSpeechInit = false;

    showDialog(
      context: globalScaffoldKey.currentContext!,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            Future<void> toggleListening() async {
              try {
                if (isListening) {
                  await speech.stop();
                  if (dialogContext.mounted) {
                    setDialogState(() => isListening = false);
                  }
                  return;
                }

                var status = await Permission.microphone.request();
                if (!status.isGranted) {
                  alert(dialogContext, 0,
                      "Izin mikrofon diperlukan untuk Voice Text", "warning");
                  return;
                }

                if (!isSpeechInit) {
                  isSpeechInit = await speech.initialize(
                    onStatus: (st) {
                      if (st == 'done' || st == 'notListening') {
                        if (dialogContext.mounted) {
                          setDialogState(() => isListening = false);
                        }
                      }
                    },
                    onError: (err) {
                      print("Speech Error: ${err.errorMsg}");
                      if (dialogContext.mounted) {
                        setDialogState(() => isListening = false);
                      }
                    },
                  );
                }

                if (isSpeechInit) {
                  if (dialogContext.mounted) {
                    setDialogState(() => isListening = true);
                  }
                  final String baseText = txtCatatan.text.trim();

                  var locales = await speech.locales();
                  String? idLocale;
                  for (var loc in locales) {
                    if (loc.localeId.toLowerCase().startsWith('id')) {
                      idLocale = loc.localeId;
                      break;
                    }
                  }

                  await speech.listen(
                    localeId: idLocale ?? 'id_ID',
                    onResult: (result) {
                      if (dialogContext.mounted) {
                        setDialogState(() {
                          final recognized = result.recognizedWords;
                          if (baseText.isNotEmpty) {
                            txtCatatan.text = "$baseText $recognized".trim();
                          } else {
                            txtCatatan.text = recognized;
                          }
                          txtCatatan.selection = TextSelection.fromPosition(
                            TextPosition(offset: txtCatatan.text.length),
                          );
                          if (result.finalResult) {
                            isListening = false;
                          }
                        });
                      }
                    },
                  );
                } else {
                  alert(dialogContext, 0,
                      "Fitur Voice Text tidak tersedia di perangkat ini",
                      "warning");
                }
              } catch (e) {
                print("Voice error: $e");
                if (dialogContext.mounted) {
                  setDialogState(() => isListening = false);
                }
              }
            }

            return AlertDialog(
              insetPadding:
                  const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              backgroundColor: cardColor,
              titlePadding: const EdgeInsets.fromLTRB(16, 14, 12, 10),
              contentPadding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              title: Row(
                children: [
                  Icon(Icons.speaker_notes_outlined,
                      color: darkOrange, size: 22),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Catatan Work Order',
                      style: TextStyle(
                        color: darkOrange,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close,
                        color: Colors.black54, size: 20),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () {
                      if (isListening) {
                        speech.stop();
                      }
                      Navigator.of(context).pop();
                    },
                  ),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 8),
                      decoration: BoxDecoration(
                        color: lightOrange,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                            color: accentOrange.withValues(alpha: 0.3)),
                      ),
                      child: Column(
                        children: [
                          _kv("SR Number",
                              (item['srnumber'] ?? '-').toString(),
                              dense: true),
                          _kv("WO Number",
                              (item['wodwonbr'] ?? '-').toString(),
                              dense: true),
                          _kv("Unit / VHCID",
                              (item['vhcid'] ?? '-').toString(),
                              dense: true),
                          _kv("Driver", (item['drvname'] ?? '-').toString(),
                              dense: true),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Isi Catatan:",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color: darkOrange,
                          ),
                        ),
                        // Voice Button badge
                        InkWell(
                          onTap: toggleListening,
                          borderRadius: BorderRadius.circular(20),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: isListening
                                  ? Colors.red.shade50
                                  : lightOrange,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: isListening
                                    ? Colors.redAccent
                                    : primaryOrange,
                                width: isListening ? 1.5 : 1.0,
                              ),
                              boxShadow: isListening
                                  ? [
                                      BoxShadow(
                                        color: Colors.redAccent
                                            .withValues(alpha: 0.3),
                                        blurRadius: 6,
                                        spreadRadius: 1,
                                      )
                                    ]
                                  : null,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  isListening ? Icons.mic : Icons.mic_none,
                                  color: isListening
                                      ? Colors.redAccent
                                      : primaryOrange,
                                  size: 16,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  isListening
                                      ? "Mendengarkan..."
                                      : "Voice Text",
                                  style: TextStyle(
                                    color: isListening
                                        ? Colors.redAccent
                                        : primaryOrange,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: txtCatatan,
                      maxLines: 4,
                      cursorColor: primaryOrange,
                      style:
                          const TextStyle(fontSize: 13, color: Colors.black87),
                      decoration: InputDecoration(
                        fillColor: Colors.white,
                        filled: true,
                        hintText: isListening
                            ? "Sedang mendengarkan ucapan Anda..."
                            : "Ketik manual atau gunakan tombol Voice Text...",
                        hintStyle: TextStyle(
                          fontSize: 12,
                          color: isListening
                              ? Colors.redAccent.withValues(alpha: 0.7)
                              : Colors.grey.shade400,
                          fontStyle: isListening
                              ? FontStyle.italic
                              : FontStyle.normal,
                        ),
                        contentPadding: const EdgeInsets.all(12),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(
                            color: isListening
                                ? Colors.redAccent
                                : Colors.grey.shade300,
                            width: isListening ? 1.5 : 1.0,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(
                            color: isListening
                                ? Colors.redAccent
                                : primaryOrange,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                    if (isListening)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Row(
                          children: [
                            const SizedBox(
                              width: 12,
                              height: 12,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.redAccent),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                "Silakan bicara sekarang. Tap 'Mendengarkan...' untuk berhenti.",
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.redAccent,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              actions: <Widget>[
                ElevatedButton.icon(
                  icon: const Icon(Icons.close,
                      color: Colors.white, size: 16.0),
                  label: pmBtnLabel("Batal"),
                  style: pmBtnStyle(Colors.grey.shade500),
                  onPressed: () {
                    if (isListening) {
                      speech.stop();
                    }
                    Navigator.of(context).pop();
                  },
                ),
                ElevatedButton.icon(
                  icon: const Icon(Icons.send_rounded,
                      color: Colors.white, size: 16.0),
                  label: pmBtnLabel("Kirim Catatan"),
                  style: pmBtnStyle(primaryOrange),
                  onPressed: () {
                    if (isListening) {
                      speech.stop();
                    }
                    // Confirm Dialog Yes or No sebelum hit to server
                    showDialog(
                      context: globalScaffoldKey.currentContext!,
                      builder: (BuildContext confirmContext) {
                        return pmAlertDialog(
                          title: 'Konfirmasi',
                          content: Text(
                              "Apakah Anda yakin ingin mengirim catatan untuk WO ${item['wodwonbr']}?"),
                          actions: [
                            ElevatedButton.icon(
                              icon: const Icon(Icons.close,
                                  color: Colors.white, size: 16.0),
                              label: pmBtnLabel("Tidak"),
                              style: pmBtnStyle(Colors.grey.shade500),
                              onPressed: () =>
                                  Navigator.of(confirmContext).pop(),
                            ),
                            ElevatedButton.icon(
                              icon: const Icon(Icons.check,
                                  color: Colors.white, size: 16.0),
                              label: pmBtnLabel("Ya, Kirim"),
                              style: pmBtnStyle(primaryOrange),
                              onPressed: () async {
                                Navigator.of(confirmContext).pop();
                                Navigator.of(dialogContext).pop();
                                await _hitUpdateCatatanServer(
                                    (item['wodwonbr'] ?? '').toString(),
                                    txtCatatan.text.trim(),
                                    item);
                              },
                            ),
                          ],
                        );
                      },
                    );
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _hitUpdateCatatanServer(
      String wodwonbr, String catatan, dynamic item) async {
    try {
      EasyLoading.show(status: "Menyimpan catatan...");
      final url =
          Uri.parse("${BASE_URL}api/maintenance/sr/update_catatan_wo.jsp")
              .replace(queryParameters: {
        'wodwonbr': wodwonbr,
        'wh': catatan,
      });
      final res = await http.get(url, headers: {"Accept": "application/json"});
      EasyLoading.dismiss();
      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        if (data['status_code'] == 200) {
          setState(() {
            item['srnotes'] = catatan;
          });
          alert(
              globalScaffoldKey.currentContext!,
              1,
              data['message'] ?? "Catatan berhasil disimpan ke server",
              "success");
        } else {
          alert(globalScaffoldKey.currentContext!, 3,
              data['message'] ?? "Gagal update catatan", "error");
        }
      } else {
        alert(globalScaffoldKey.currentContext!, 3,
            "Server error: ${res.statusCode}", "error");
      }
    } catch (e) {
      EasyLoading.dismiss();
      alert(globalScaffoldKey.currentContext!, 3, "Error: $e", "error");
    }
  }

  void _showCreatePrPbDialogQC(BuildContext context, dynamic item) async {
    final String currentWoNumber = (item['wodwonbr'] ?? '').toString();
    final String currentSrNumber = (item['srnumber'] ?? '').toString();
    final String currentVhcId = (item['vhcid'] ?? '').toString();
    final String currentDrvName = (item['drvname'] ?? '-').toString();

    wonumberopname = currentWoNumber;
    srnumberopname = currentSrNumber;
    txtOpnameWONUMBER.text = currentSrNumber;
    txtOpnameVHCID.text = currentVhcId;
    fnVHCID = currentVhcId;
    fnWONUMBER = currentWoNumber;
    fnSRNUMBER = currentSrNumber;
    fnWONUMBERQC = currentWoNumber;
    service_typeid = (item['srtypeid'] ?? '').toString();
    pm_locid = (item['srlocid'] ?? '').toString();
    METHOD_DETAIL = 'PURCHASE-ORDER';
    btnNameCreatePR = 'Create PR';

    // Bersihkan form input saat dialog dibuka
    txtItemID.text = "";
    txtPartName.text = "";
    txtItemSize.text = "";
    txtTypeID.text = "";
    txtTypeAccess.text = "";
    txtGenuineNoOpname.text = "";
    txtOpnameMerk.text = "";
    txtOpnameQty.text = "";
    selKatalog = "";
    selStatusItem = "";
    txtEstimasi.text = "";

    if (lstVKatalog.isEmpty) {
      await getMenuKatalog();
    }

    String? editingDetailId;
    List<Map<String, dynamic>> dialogDetails = [];
    bool isLoadingDetails = false;
    bool hasInitialized = false;

    showDialog(
      context: globalScaffoldKey.currentContext!,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            // 1. SELECT API: list_opname_sr_detail_dialog.jsp
            Future<void> fetchDetails() async {
              setDialogState(() => isLoadingDetails = true);
              try {
                final url = Uri.parse(
                        "${BASE_URL}api/maintenance/sr/list_opname_sr_detail_dialog.jsp")
                    .replace(
                  queryParameters: {
                    'wonumber': currentWoNumber,
                    'srnumber': currentSrNumber,
                    'vhcid': currentVhcId,
                  },
                );
                final res = await http
                    .get(url, headers: {"Accept": "application/json"});
                if (res.statusCode == 200) {
                  final decoded = json.decode(res.body);
                  if (decoded is List) {
                    dialogDetails = decoded
                        .map((e) => Map<String, dynamic>.from(e))
                        .toList();
                  }
                }
              } catch (e) {
                print("Error fetchDetails dialog: $e");
              } finally {
                setDialogState(() => isLoadingDetails = false);
              }
            }

            if (!hasInitialized) {
              hasInitialized = true;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                fetchDetails();
              });
            }

            // 2. DELETE API: delete_opname_sr_detail_dialog.jsp
            Future<void> deleteDetail(dynamic detailItem) async {
              final String detailId = (detailItem['id'] ?? '').toString();
              if (detailId.isEmpty) return;

              showDialog(
                context: context,
                builder: (ctx) => pmAlertDialog(
                  title: 'Konfirmasi Hapus',
                  content: Text(
                      "Hapus ${detailItem['partname'] ?? 'item ini'} dari detail opname?"),
                  actions: [
                    ElevatedButton.icon(
                      icon: const Icon(Icons.close,
                          color: Colors.white, size: 16.0),
                      label: pmBtnLabel("Batal"),
                      style: pmBtnStyle(Colors.grey.shade500),
                      onPressed: () => Navigator.of(ctx).pop(),
                    ),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.delete,
                          color: Colors.white, size: 16.0),
                      label: pmBtnLabel("Ya, Hapus"),
                      style: pmBtnStyle(Colors.redAccent),
                      onPressed: () async {
                        Navigator.of(ctx).pop();
                        EasyLoading.show(status: "Menghapus item...");
                        try {
                          final url = Uri.parse(
                                  "${BASE_URL}api/maintenance/sr/delete_opname_sr_detail_dialog.jsp")
                              .replace(
                            queryParameters: {
                              'id': detailId,
                              'itemid': (detailItem['itemid'] ?? '').toString(),
                              'nomor_sr': currentWoNumber,
                              'userid': userid.toUpperCase(),
                            },
                          );
                          final res = await http.get(url,
                              headers: {"Accept": "application/json"});
                          EasyLoading.dismiss();
                          if (res.statusCode == 200) {
                            final data = json.decode(res.body);
                            if (data['status_code'] == 200) {
                              alert(globalScaffoldKey.currentContext!, 1,
                                  "Item berhasil dihapus", "success");
                              await fetchDetails();
                            } else {
                              alert(
                                  globalScaffoldKey.currentContext!,
                                  0,
                                  data['message'] ?? "Gagal menghapus",
                                  "error");
                            }
                          } else {
                            alert(globalScaffoldKey.currentContext!, 0,
                                "Gagal menghapus item", "error");
                          }
                        } catch (e) {
                          EasyLoading.dismiss();
                          alert(globalScaffoldKey.currentContext!, 0,
                              "Error: $e", "error");
                        }
                      },
                    ),
                  ],
                ),
              );
            }

            // 3. CLOSE APPROVAL API: approve_opname_sr_detail_dialog.jsp
            Future<void> approveOpname({String? specificItemId}) async {
              if (dialogDetails.isEmpty) {
                alert(globalScaffoldKey.currentContext!, 0,
                    "Belum ada item detail untuk di-approve", "error");
                return;
              }
              final String headerIdParam =
                  (dialogDetails[0]['id_header'] ?? '').toString().trim();
              if (headerIdParam.isEmpty || headerIdParam == '0') {
                alert(globalScaffoldKey.currentContext!, 0,
                    "ID Header opname tidak ditemukan", "error");
                return;
              }

              String itemidParam = (specificItemId ?? '').trim();
              if (itemidParam.isEmpty) {
                final List<String> listItems = dialogDetails
                    .map((d) => (d['itemid'] ?? '').toString().trim())
                    .where((id) => id.isNotEmpty)
                    .toSet()
                    .toList();
                if (listItems.isEmpty) {
                  alert(globalScaffoldKey.currentContext!, 0,
                      "Item ID tidak ditemukan pada detail", "error");
                  return;
                }
                itemidParam = listItems.join(',');
              }

              final String confirmText = specificItemId != null
                  ? "Approve item $specificItemId untuk WO $currentWoNumber?"
                  : "Approve seluruh detail opname (${itemidParam.split(',').length} item) untuk WO $currentWoNumber?";

              showDialog(
                context: context,
                builder: (ctx) => pmAlertDialog(
                  title: 'Konfirmasi Approval',
                  content: Text(confirmText),
                  actions: [
                    ElevatedButton.icon(
                      icon: const Icon(Icons.close,
                          color: Colors.white, size: 16.0),
                      label: pmBtnLabel("Batal"),
                      style: pmBtnStyle(Colors.grey.shade500),
                      onPressed: () => Navigator.of(ctx).pop(),
                    ),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.check_circle,
                          color: Colors.white, size: 16.0),
                      label: pmBtnLabel("Ya, Approve"),
                      style: pmBtnStyle(primaryOrange),
                      onPressed: () async {
                        Navigator.of(ctx).pop();
                        EasyLoading.show(status: "Memproses approval...");
                        try {
                          final url = Uri.parse(
                                  "${BASE_URL}api/maintenance/sr/approve_opname_sr_detail_dialog.jsp")
                              .replace(
                            queryParameters: {
                              'id_header': headerIdParam,
                              'itemid': itemidParam,
                              'filterItem': itemidParam,
                              'wonumber': currentWoNumber,
                              'vhcid': currentVhcId,
                              'estimasi': txtEstimasi.text.trim(),
                              'userid': userid.toUpperCase(),
                            },
                          );
                          final res = await http.get(url,
                              headers: {"Accept": "application/json"});
                          EasyLoading.dismiss();
                          if (res.statusCode == 200) {
                            final data = json.decode(res.body);
                            if (data['status_code'] == 200) {
                              alert(
                                  globalScaffoldKey.currentContext!,
                                  1,
                                  data['message'] ??
                                      "Berhasil approve opname",
                                  "success");
                              await fetchDetails();
                            } else {
                              alert(
                                  globalScaffoldKey.currentContext!,
                                  0,
                                  data['message'] ?? "Gagal approve opname",
                                  "error");
                            }
                          } else {
                            alert(globalScaffoldKey.currentContext!, 0,
                                "Gagal approve opname", "error");
                          }
                        } catch (e) {
                          EasyLoading.dismiss();
                          alert(globalScaffoldKey.currentContext!, 0,
                              "Error: $e", "error");
                        }
                      },
                    ),
                  ],
                ),
              );
            }

            // 4. SAVE (create_opname_sr_detail_dialog.jsp) & EDIT (edit_opname_sr_detail_dialog.jsp)
            Future<void> saveOrUpdateItem() async {
              if (txtItemID.text.isEmpty) {
                alert(globalScaffoldKey.currentContext!, 0,
                    "Item belum dipilih", "error");
                return;
              }
              if (txtOpnameQty.text.isEmpty ||
                  (double.tryParse(txtOpnameQty.text) ?? 0) <= 0) {
                alert(globalScaffoldKey.currentContext!, 0,
                    "QTY tidak boleh 0 / kosong", "error");
                return;
              }

              final isEditing = editingDetailId != null;
              final confirmTitle =
                  isEditing ? "Konfirmasi Edit" : "Konfirmasi Simpan";
              final confirmContent = isEditing
                  ? "Update data ${txtPartName.text} (QTY: ${txtOpnameQty.text})?"
                  : "Simpan PR/PB untuk ${txtPartName.text} (QTY: ${txtOpnameQty.text})?";

              showDialog(
                context: globalScaffoldKey.currentContext!,
                builder: (ctx) => pmAlertDialog(
                  title: confirmTitle,
                  content: Text(confirmContent),
                  actions: [
                    ElevatedButton.icon(
                      icon: const Icon(Icons.close,
                          color: Colors.white, size: 16.0),
                      label: pmBtnLabel("Tidak"),
                      style: pmBtnStyle(Colors.grey.shade500),
                      onPressed: () => Navigator.of(ctx).pop(),
                    ),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.check,
                          color: Colors.white, size: 16.0),
                      label:
                          pmBtnLabel(isEditing ? "Ya, Update" : "Ya, Simpan"),
                      style: pmBtnStyle(primaryOrange),
                      onPressed: () async {
                        Navigator.of(ctx).pop();
                        EasyLoading.show(
                            status: isEditing
                                ? "Mengupdate item..."
                                : "Menyimpan item...");
                        try {
                          final String endpoint = isEditing
                              ? "${BASE_URL}api/maintenance/sr/edit_opname_sr_detail_dialog.jsp"
                              : "${BASE_URL}api/maintenance/sr/create_opname_sr_detail_dialog.jsp";

                          final Map<String, String> data = isEditing
                              ? {
                                  'id': editingDetailId!,
                                  'kode_katalog': selKatalog,
                                  'itemid': txtItemID.text.trim(),
                                  'genuineno': txtGenuineNoOpname.text.trim(),
                                  'idtype': txtTypeID.text.trim(),
                                  'partname': txtPartName.text.trim(),
                                  'item_size': txtItemSize.text.trim(),
                                  'idaccess': txtTypeAccess.text.trim(),
                                  'status_item': selStatusItem ?? '',
                                  'merk': txtOpnameMerk.text.trim(),
                                  'qty': txtOpnameQty.text.trim(),
                                  'estimasi': txtEstimasi.text.trim(),
                                  'userid': userid.toUpperCase(),
                                }
                              : {
                                  'method': "create-detail-proses_qc",
                                  'wonumber_detail': currentWoNumber,
                                  'vhcid': currentVhcId,
                                  'kode_katalog': selKatalog,
                                  'itemid': txtItemID.text.trim(),
                                  'genuineno': txtGenuineNoOpname.text.trim(),
                                  'merk': txtOpnameMerk.text.trim(),
                                  'qty': txtOpnameQty.text.trim(),
                                  'estimasi': txtEstimasi.text.trim(),
                                  'idtype': txtTypeID.text.trim(),
                                  'partname': txtPartName.text.trim(),
                                  'item_size': txtItemSize.text.trim(),
                                  'idaccess': txtTypeAccess.text.trim(),
                                  'status_item': selStatusItem ?? '',
                                  'userid': userid.toUpperCase(),
                                  'company': 'AN',
                                };

                          final res = await http.post(
                            Uri.parse(endpoint),
                            body: data,
                            headers: {
                              "Content-Type":
                                  "application/x-www-form-urlencoded"
                            },
                            encoding: Encoding.getByName('utf-8'),
                          );
                          EasyLoading.dismiss();
                          if (res.statusCode == 200) {
                            final resData = json.decode(res.body);
                            if (resData['status_code'] == 200) {
                              alert(
                                  globalScaffoldKey.currentContext!,
                                  1,
                                  resData['message'] ??
                                      (isEditing
                                          ? "Berhasil update"
                                          : "Berhasil disimpan"),
                                  "success");
                              setDialogState(() {
                                editingDetailId = null;
                                txtItemID.text = "";
                                txtPartName.text = "";
                                txtItemSize.text = "";
                                txtTypeID.text = "";
                                txtTypeAccess.text = "";
                                txtGenuineNoOpname.text = "";
                                txtOpnameMerk.text = "";
                                txtOpnameQty.text = "";
                                selKatalog = "";
                                selStatusItem = "";
                                txtEstimasi.text = "";
                              });
                              await fetchDetails();
                            } else {
                              alert(
                                  globalScaffoldKey.currentContext!,
                                  0,
                                  resData['message'] ?? "Gagal menyimpan",
                                  "error");
                            }
                          } else {
                            alert(globalScaffoldKey.currentContext!, 0,
                                "Gagal menghubungi server", "error");
                          }
                        } catch (e) {
                          EasyLoading.dismiss();
                          alert(globalScaffoldKey.currentContext!, 0,
                              "Error: $e", "error");
                        }
                      },
                    ),
                  ],
                ),
              );
            }

            return AlertDialog(
              insetPadding:
                  const EdgeInsets.symmetric(horizontal: 10.0, vertical: 14.0),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              backgroundColor: cardColor,
              titlePadding: const EdgeInsets.fromLTRB(16, 14, 12, 8),
              contentPadding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
              actionsPadding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
              title: Row(
                children: [
                  Icon(Icons.inventory_2_outlined,
                      color: primaryOrange, size: 24),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Form PR/PB - Data Opname',
                      style: TextStyle(
                        color: darkOrange,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close,
                        color: Colors.black54, size: 20),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              content: SizedBox(
                width: MediaQuery.of(context).size.width,
                height: MediaQuery.of(context).size.height * 0.82,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header Info Card
                      Container(
                        padding: const EdgeInsets.all(10),
                        margin: const EdgeInsets.only(top: 6, bottom: 8),
                        decoration: BoxDecoration(
                          color: lightOrange,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                              color: accentOrange.withValues(alpha: 0.3)),
                        ),
                        child: Column(
                          children: [
                            _kv("SR Number", currentSrNumber, dense: true),
                            _kv("WO Number", currentWoNumber, dense: true),
                            _kv("VHCID", currentVhcId, dense: true),
                            _kv("Driver", currentDrvName, dense: true),
                          ],
                        ),
                      ),
                      // Edit Banner if in edit mode
                      if (editingDetailId != null)
                        Container(
                          margin: const EdgeInsets.only(bottom: 6),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.blue.shade300),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.edit_note,
                                  color: Colors.blue.shade700, size: 20),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  "Mode Edit Detail (ID: $editingDetailId)",
                                  style: TextStyle(
                                    color: Colors.blue.shade900,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              GestureDetector(
                                onTap: () {
                                  setDialogState(() {
                                    editingDetailId = null;
                                    txtItemID.text = "";
                                    txtPartName.text = "";
                                    txtItemSize.text = "";
                                    txtTypeID.text = "";
                                    txtTypeAccess.text = "";
                                    txtGenuineNoOpname.text = "";
                                    txtOpnameMerk.text = "";
                                    txtOpnameQty.text = "";
                                    selKatalog = "";
                                    selStatusItem = "";
                                    txtEstimasi.text = "";
                                  });
                                },
                                child: Icon(Icons.cancel,
                                    color: Colors.blue.shade700, size: 18),
                              ),
                            ],
                          ),
                        ),
                      // Katalog dropdown
                      Container(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 4, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            isExpanded: true,
                            hint: Text(
                              selKatalog.isEmpty
                                  ? 'Pilih Katalog'
                                  : 'Katalog: ${_katalogTitleOf(selKatalog)}',
                              style: TextStyle(
                                  color: selKatalog.isEmpty
                                      ? Colors.grey.shade600
                                      : darkOrange,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600),
                            ),
                            items: lstVKatalog.map((k) {
                              final val = k['value']?.toString() ?? '';
                              final tit = _katalogChoiceTitle(k);
                              return DropdownMenuItem<String>(
                                value: val,
                                child: Text(tit,
                                    style: const TextStyle(fontSize: 13)),
                              );
                            }).toList(),
                            onChanged: (val) async {
                              if (val != null && val.isNotEmpty) {
                                setDialogState(() {
                                  selKatalog = val;
                                  nama_katalog =
                                      '(${_katalogTitleOf(selKatalog)})';
                                });
                                await _openItemSearchDialog(
                                    search: txtPartName.text);
                                setDialogState(() {});
                              }
                            },
                          ),
                        ),
                      ),
                      // Item ID with Search & Scan
                      Container(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 4, vertical: 4),
                        child: TextField(
                          readOnly: true,
                          cursorColor: primaryOrange,
                          style: const TextStyle(
                              color: Colors.black87, fontSize: 13),
                          controller: txtItemID,
                          decoration: InputDecoration(
                            fillColor: Colors.black12,
                            filled: true,
                            labelText: 'Item ID',
                            isDense: true,
                            contentPadding: const EdgeInsets.all(8.0),
                            suffixIcon: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: Icon(Icons.search,
                                      color: primaryOrange, size: 22),
                                  onPressed: () async {
                                    txtPartName.text = "";
                                    await _openItemSearchDialog(
                                        search: txtPartName.text);
                                    setDialogState(() {});
                                  },
                                ),
                                IconButton(
                                  icon: Icon(Icons.qr_code_scanner,
                                      color: primaryOrange, size: 22),
                                  onPressed: () {
                                    if (selKatalog.isEmpty) {
                                      alert(
                                          globalScaffoldKey.currentContext!,
                                          0,
                                          "Katalog tidak boleh kosong",
                                          "error");
                                    } else {
                                      scanQRCode();
                                      setDialogState(() {});
                                    }
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      // Part Name
                      Container(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 4, vertical: 4),
                        child: TextField(
                          readOnly: true,
                          cursorColor: primaryOrange,
                          style: const TextStyle(
                              color: Colors.black87, fontSize: 13),
                          controller: txtPartName,
                          decoration: softDecoration(
                              label: "Part Name", readOnly: true),
                        ),
                      ),
                      // Item Size & Type ID
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              margin: const EdgeInsets.symmetric(
                                  horizontal: 4, vertical: 4),
                              child: TextField(
                                readOnly: true,
                                style: const TextStyle(
                                    color: Colors.black87, fontSize: 13),
                                controller: txtItemSize,
                                decoration: softDecoration(
                                    label: "Item Size", readOnly: true),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Container(
                              margin: const EdgeInsets.symmetric(
                                  horizontal: 4, vertical: 4),
                              child: TextField(
                                readOnly: true,
                                style: const TextStyle(
                                    color: Colors.black87, fontSize: 13),
                                controller: txtTypeID,
                                decoration: softDecoration(
                                    label: "Type ID", readOnly: true),
                              ),
                            ),
                          ),
                        ],
                      ),
                      // ID Access & Genuine No
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              margin: const EdgeInsets.symmetric(
                                  horizontal: 4, vertical: 4),
                              child: TextField(
                                readOnly: true,
                                style: const TextStyle(
                                    color: Colors.black87, fontSize: 13),
                                controller: txtTypeAccess,
                                decoration: softDecoration(
                                    label: "ID Access", readOnly: true),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Container(
                              margin: const EdgeInsets.symmetric(
                                  horizontal: 4, vertical: 4),
                              child: TextField(
                                readOnly: true,
                                style: const TextStyle(
                                    color: Colors.black87, fontSize: 13),
                                controller: txtGenuineNoOpname,
                                decoration: softDecoration(
                                    label: "Genuine No", readOnly: true),
                              ),
                            ),
                          ),
                        ],
                      ),
                      // Merk & QTY
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              margin: const EdgeInsets.symmetric(
                                  horizontal: 4, vertical: 4),
                              child: TextField(
                                readOnly: true,
                                style: const TextStyle(
                                    color: Colors.black87, fontSize: 13),
                                controller: txtOpnameMerk,
                                decoration: softDecoration(
                                    label: "Merk", readOnly: true),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Container(
                              margin: const EdgeInsets.symmetric(
                                  horizontal: 4, vertical: 4),
                              child: TextField(
                                cursorColor: primaryOrange,
                                style: const TextStyle(
                                    color: Colors.black87, fontSize: 13),
                                controller: txtOpnameQty,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                        decimal: true),
                                decoration: const InputDecoration(
                                  filled: true,
                                  labelText: 'QTY',
                                  isDense: true,
                                  contentPadding: EdgeInsets.all(8.0),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      // Status Item dropdown
                      Container(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 4, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            isExpanded: true,
                            hint: Text(
                              (selStatusItem == null || selStatusItem.isEmpty)
                                  ? 'Status Item'
                                  : 'Status: $selStatusItem',
                              style: TextStyle(
                                  color: (selStatusItem == null ||
                                          selStatusItem.isEmpty)
                                      ? Colors.grey.shade600
                                      : darkOrange,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600),
                            ),
                            items: choices.collStatusItemOpname.map((c) {
                              return DropdownMenuItem<String>(
                                value: c.value,
                                child: Text(c.title ?? '',
                                    style: const TextStyle(fontSize: 13)),
                              );
                            }).toList(),
                            onChanged: (val) {
                              setDialogState(() {
                                selStatusItem = val ?? '';
                              });
                            },
                          ),
                        ),
                      ),
                      // Estimasi Date Picker
                      Container(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 4, vertical: 4),
                        child: TextField(
                          onTap: () async {
                            await dateTimePickerWidget(context);
                            setDialogState(() {});
                          },
                          readOnly: true,
                          cursorColor: primaryOrange,
                          style: const TextStyle(
                              color: Colors.black87, fontSize: 13),
                          controller: txtEstimasi,
                          keyboardType: TextInputType.datetime,
                          decoration: InputDecoration(
                            filled: true,
                            labelText: 'Estimasi',
                            isDense: true,
                            contentPadding: const EdgeInsets.all(8.0),
                            suffixIcon: Icon(Icons.calendar_today,
                                color: primaryOrange, size: 18),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      // Tombol Form (Create/Update, Clear)
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              icon: Icon(
                                  editingDetailId != null
                                      ? Icons.edit
                                      : Icons.save,
                                  color: Colors.white,
                                  size: 16.0),
                              label: pmBtnLabel(editingDetailId != null
                                  ? "Update PR/PB"
                                  : "Create PR/PB"),
                              style: pmBtnStyle(primaryOrange),
                              onPressed: saveOrUpdateItem,
                            ),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton.icon(
                            icon: const Icon(Icons.cancel,
                                color: Colors.white, size: 16.0),
                            label: pmBtnLabel(editingDetailId != null
                                ? "Batal Edit"
                                : "Clear"),
                            style: pmBtnStyle(Colors.orangeAccent),
                            onPressed: () {
                              setDialogState(() {
                                editingDetailId = null;
                                txtItemID.text = "";
                                txtPartName.text = "";
                                txtItemSize.text = "";
                                txtTypeID.text = "";
                                txtTypeAccess.text = "";
                                txtGenuineNoOpname.text = "";
                                txtOpnameMerk.text = "";
                                txtOpnameQty.text = "";
                                selKatalog = "";
                                selStatusItem = "";
                                txtEstimasi.text = "";
                              });
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Divider(thickness: 1.2),
                      const SizedBox(height: 6),

                      // SECTION: LIST DETAIL YANG SUDAH DI-INPUT
                      Row(
                        children: [
                          Icon(Icons.format_list_bulleted_rounded,
                              color: darkOrange, size: 20),
                          const SizedBox(width: 6),
                          Text(
                            "List Detail Opname",
                            style: TextStyle(
                              color: darkOrange,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: lightOrange,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              "${dialogDetails.length}",
                              style: TextStyle(
                                color: primaryOrange,
                                fontWeight: FontWeight.bold,
                                fontSize: 11,
                              ),
                            ),
                          ),
                          const Spacer(),
                          IconButton(
                            icon: Icon(Icons.refresh,
                                color: primaryOrange, size: 20),
                            tooltip: "Refresh List",
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            onPressed: fetchDetails,
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton.icon(
                            icon: const Icon(Icons.check_circle_outline,
                                color: Colors.white, size: 14),
                            label: pmBtnLabel("Approval"),
                            style: pmBtnStyle(Colors.green.shade700),
                            onPressed: approveOpname,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      if (isLoadingDetails)
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: CircularProgressIndicator(
                                color: primaryOrange, strokeWidth: 2.5),
                          ),
                        )
                      else if (dialogDetails.isEmpty)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 20),
                          alignment: Alignment.center,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.inbox_outlined,
                                  size: 36, color: Colors.grey.shade400),
                              const SizedBox(height: 6),
                              Text(
                                "Belum ada item detail yang di-input",
                                style: TextStyle(
                                    fontSize: 12, color: Colors.grey.shade600),
                              ),
                            ],
                          ),
                        )
                      else
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: dialogDetails.length,
                          itemBuilder: (ctx, idx) {
                            final d = dialogDetails[idx];
                            final isCurEdit =
                                editingDetailId == d['id']?.toString();
                            return Container(
                              margin: const EdgeInsets.symmetric(vertical: 4),
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: isCurEdit
                                    ? Colors.blue.shade50
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: isCurEdit
                                      ? Colors.blue.shade400
                                      : Colors.grey.shade300,
                                  width: isCurEdit ? 1.5 : 1.0,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          (d['partname'] ?? '-').toString(),
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 13,
                                            color: darkOrange,
                                          ),
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 7, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: lightOrange,
                                          borderRadius:
                                              BorderRadius.circular(6),
                                          border: Border.all(
                                              color: accentOrange
                                                  .withValues(alpha: 0.4)),
                                        ),
                                        child: Text(
                                          "QTY: ${d['qty'] ?? '0'}",
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 11,
                                            color: primaryOrange,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "Item: ${d['itemid'] ?? '-'} | Merk: ${d['merk'] ?? '-'} | Status: ${d['status_item'] ?? '-'}",
                                    style: TextStyle(
                                        fontSize: 11,
                                        color: Colors.grey.shade700),
                                  ),
                                  if ((d['item_size'] ?? '')
                                          .toString()
                                          .isNotEmpty ||
                                      (d['estimasi'] ?? '')
                                          .toString()
                                          .isNotEmpty) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      "Size: ${d['item_size'] ?? '-'} | Est: ${d['estimasi'] ?? '-'}",
                                      style: TextStyle(
                                          fontSize: 11,
                                          color: Colors.grey.shade600),
                                    ),
                                  ],
                                  const SizedBox(height: 6),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      ElevatedButton.icon(
                                        icon: const Icon(Icons.check_circle_outline,
                                            size: 13, color: Colors.white),
                                        label: pmBtnLabel("Approve"),
                                        style: pmBtnStyle(Colors.green.shade700),
                                        onPressed: () => approveOpname(
                                            specificItemId: (d['itemid'] ?? '').toString()),
                                      ),
                                      const SizedBox(width: 6),
                                      ElevatedButton.icon(
                                        icon: const Icon(Icons.edit,
                                            size: 13, color: Colors.white),
                                        label: pmBtnLabel("Edit"),
                                        style: pmBtnStyle(Colors.blue.shade600),
                                        onPressed: () {
                                          setDialogState(() {
                                            editingDetailId =
                                                d['id']?.toString();
                                            txtItemID.text =
                                                (d['itemid'] ?? '').toString();
                                            txtPartName.text =
                                                (d['partname'] ?? '')
                                                    .toString();
                                            txtItemSize.text =
                                                (d['item_size'] ?? '')
                                                    .toString();
                                            txtTypeID.text =
                                                (d['idtype'] ?? '').toString();
                                            txtTypeAccess.text =
                                                (d['idaccess'] ?? '')
                                                    .toString();
                                            txtGenuineNoOpname.text =
                                                (d['genuineno'] ?? '')
                                                    .toString();
                                            txtOpnameMerk.text =
                                                (d['merk'] ?? '').toString();
                                            txtOpnameQty.text =
                                                (d['qty'] ?? '').toString();
                                            selKatalog =
                                                (d['katalog'] ?? '').toString();
                                            selStatusItem =
                                                (d['status_item'] ?? '')
                                                    .toString();
                                            txtEstimasi.text =
                                                (d['estimasi'] ?? '')
                                                    .toString();
                                          });
                                        },
                                      ),
                                      const SizedBox(width: 6),
                                      ElevatedButton.icon(
                                        icon: const Icon(Icons.delete_outline,
                                            size: 13, color: Colors.white),
                                        label: pmBtnLabel("Hapus"),
                                        style: pmBtnStyle(Colors.redAccent),
                                        onPressed: () => deleteDetail(d),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                    ],
                  ),
                ),
              ),
              actions: <Widget>[
                ElevatedButton.icon(
                  icon:
                      const Icon(Icons.close, color: Colors.white, size: 16.0),
                  label: pmBtnLabel("Tutup"),
                  style: pmBtnStyle(Colors.grey.shade500),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            );
          },
        );
      },
    );
  }


//QC
  Widget _buildDListRequestOprQC(dynamic item, int index) {
    return _pmListCard(
      title: "SR Number : ${_s(item['srnumber'])}",
      rows: [
        _kv("WO Number", (item['wodwonbr'] ?? '').toString()),
        _kv("VHCID", (item['vhcid'] ?? '').toString()),
        _kv("DRV. NAME", (item['drvname'] ?? '').toString()),
        _kv("Notes", (item['srnotes'] ?? '').toString()),
      ],
      actions: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              buildButtonApproveQC(context, item['srnumber'], item['wodwonbr'],
                  item['vhcid'], item['drvid'], item['woprint']),
              if (getAkses("FO")) const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                  icon: const Icon(
                    Icons.list_alt,
                    color: Colors.white,
                    size: 16.0,
                  ),
                  label: pmBtnLabel("Detail List"), //AS LIST DETAIL QC
                  onPressed: () async {
                    METHOD_DETAIL = '';
                    await getListViewQC(true, item['wodwonbr']);
                    if (dataListTyreFitQC.isNotEmpty) {
                      showDialog(
                          context: context,
                          builder: (BuildContext context) {
                            return AlertDialog(
                              insetPadding: const EdgeInsets.symmetric(
                                  horizontal: 8.0, vertical: 18.0),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16)),
                              backgroundColor: Colors.white,
                              titlePadding: const EdgeInsets.fromLTRB(
                                  16, 14, 12, 10),
                              contentPadding:
                                  const EdgeInsets.fromLTRB(6, 0, 6, 8),
                              title: Row(
                                children: [
                                  Icon(Icons.fact_check_outlined,
                                      color: darkOrange, size: 22),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'List Item QC: ${item['wodwonbr'] ?? ''}',
                                      style: TextStyle(
                                          color: darkOrange,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15),
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.close,
                                        color: Colors.black54),
                                    onPressed: () =>
                                        Navigator.of(context).pop(false),
                                  ),
                                ],
                              ),
                              content:
                                  setupAlertDialoadContainerViewQC(context),
                            );
                          });
                    } else {
                      alert(
                          context,
                          2,
                          "tidak ada data yang di temukan",
                          "warning");
                    }
                  },
                  style: pmBtnStyle(accentOrange2),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: <Widget>[
              Expanded(
                child: ElevatedButton.icon(
                  icon: const Icon(
                    Icons.post_add_rounded,
                    color: Colors.white,
                    size: 16.0,
                  ),
                  label: pmBtnLabel("Create PR/PB"),
                  onPressed: () => _showCreatePrPbDialogQC(context, item),
                  style: pmBtnStyle(primaryOrange),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                  icon: const Icon(
                    Icons.speaker_notes_outlined,
                    color: Colors.white,
                    size: 16.0,
                  ),
                  label: pmBtnLabel("Catatan"),
                  onPressed: () => _showCatatanDialogQC(context, item),
                  style: pmBtnStyle(accentOrange),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: <Widget>[
              Expanded(
                child: ElevatedButton.icon(
                  icon: const Icon(
                    Icons.assignment_turned_in_outlined,
                    color: Colors.white,
                    size: 16.0,
                  ),
                  label: pmBtnLabel("Serah Terima"),
                  onPressed: () async {
                    METHOD_DETAIL = 'QC';
                    fnVHCIDQC = item['vhcid'];
                    fnSTARTKMQC = item['vhckm'];
                    fnWONUMBERQC = item['wodwonbr'];
                    fnSRNUMBER = item['srnumber'];
                    setState(() {
                      txtOpnameWONUMBER.text = item['srnumber'] ?? '';
                      txtOpnameVHCID.text = fnVHCIDQC ?? '';
                    });
                    _openSrTab('SR_TAB_HANDOVER');
                  },
                  style: pmBtnStyle(darkOrange),//
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _sizeBoxApprove(BuildContext context) {
    if (getAkses("OP") || username == "ADMIN") {
      return SizedBox(
        width: 10,
      );
    } else {
      return Container();
    }
  }

  Widget buildButtonApprove(BuildContext context, String appSrnumber,
      String wodNumber, String appVhcid, String appDrvid, String woPrint) {
    //if (username == "ADI" || username == "MAJID" || username == "ADMIN") {
    if (getAkses("OP")) {
      return Expanded(
          child: ElevatedButton.icon(
        icon: Icon(
          Icons.save,
          color: Colors.white,
          size: 15.0,
        ),
        label: pmBtnLabel("Approve"),
        onPressed: () async {
          showDialog(
            context: globalScaffoldKey.currentContext!,
            builder: (context) => new AlertDialog(
              title: new Text('Information'),
              //content: new Text("Close WO data ${appSrnumber}"),
              content: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                //position
                mainAxisSize: MainAxisSize.min,
                // wrap content in flutter
                children: <Widget>[
                  Container(
                    margin: EdgeInsets.all(10.0),
                    child: Text("Close WO data ${appSrnumber}"),
                  ),
                  Container(
                    margin: EdgeInsets.all(12.0),
                    child: TextField(
                      cursorColor: primaryOrange,
                      style: TextStyle(color: Colors.black87, fontSize: 14),
                      controller: txtWodCloseNotes,
                      keyboardType: TextInputType.text,
                      decoration: new InputDecoration(
                        fillColor: Colors.white,
                        filled: true,
                        isDense: true,
                        labelText: "Notes...",
                        contentPadding: EdgeInsets.all(5.0),
                      ),
                    ),
                  ),
                ],
              ),
              actions: <Widget>[
                new TextButton(
                    onPressed: () {
                      Navigator.of(globalScaffoldKey.currentContext!)
                          .pop(false);
                      resetTeks();
                    },
                    child: new Text('No')),
                new ElevatedButton.icon(
                    icon: Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 15.0,
                    ),
                    label:
                        Text("Finish", style: TextStyle(color: Colors.white)),
                    onPressed: () async {
                      Navigator.of(globalScaffoldKey.currentContext!)
                          .pop(false);
                      closeWoRequestService(appSrnumber, wodNumber, appVhcid,
                          appDrvid, woPrint, txtWodCloseNotes.text);
                    },
                    style: ElevatedButton.styleFrom(
                        elevation: 0.0,
                        backgroundColor: Colors.redAccent,
                        padding:
                            EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                        textStyle: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.bold))),
              ],
            ),
          );
        },
        style: ElevatedButton.styleFrom(
            elevation: 0.0,
            backgroundColor: primaryOrange,
            padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            textStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
      ));
    } else {
      return Container();
    }
  }

  Widget buildButtonApprovePROSES(BuildContext context, String appSrnumber,
      String wodNumber, String appVhcid, String appDrvid, String woPrint) {
    if (_hasSrTab('SR_TAB_PROSES')) {
      return Expanded(
          child: ElevatedButton.icon(
        icon: Icon(
          Icons.save,
          color: Colors.white,
          size: 15.0,
        ),
        label: pmBtnLabel("Approve"),
        onPressed: () async {
          showDialog(
            context: globalScaffoldKey.currentContext!,
            builder: (context) => new AlertDialog(
              title: new Text('Information'),
              //content: new Text("Close WO data ${appSrnumber}"),
              content: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                //position
                mainAxisSize: MainAxisSize.min,
                // wrap content in flutter
                children: <Widget>[
                  Container(
                    margin: EdgeInsets.all(10.0),
                    child: Text("Close WO data ${appSrnumber}"),
                  ),
                  Container(
                    margin: EdgeInsets.all(12.0),
                    child: TextField(
                      cursorColor: primaryOrange,
                      style: TextStyle(color: Colors.black87, fontSize: 14),
                      controller: txtWodCloseNotesQC,
                      keyboardType: TextInputType.text,
                      decoration: new InputDecoration(
                        fillColor: Colors.white,
                        filled: true,
                        isDense: true,
                        labelText: "Notes...",
                        contentPadding: EdgeInsets.all(5.0),
                      ),
                    ),
                  ),
                ],
              ),
              actions: <Widget>[
                new TextButton(
                    onPressed: () {
                      Navigator.of(globalScaffoldKey.currentContext!)
                          .pop(false);
                      resetTeks();
                    },
                    child:
                        new Text('No', style: TextStyle(color: Colors.white))),
                new ElevatedButton.icon(
                    icon: Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 15.0,
                    ),
                    label:
                        Text("Finish", style: TextStyle(color: Colors.white)),
                    onPressed: () async {
                      Navigator.of(globalScaffoldKey.currentContext!)
                          .pop(false);
                      closeWoRequestServicePROSES(appSrnumber, wodNumber,
                          appVhcid, appDrvid, woPrint, txtWodCloseNotesQC.text);
                    },
                    style: ElevatedButton.styleFrom(
                        elevation: 0.0,
                        backgroundColor: Colors.redAccent,
                        padding:
                            EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                        textStyle: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.bold))),
              ],
            ),
          );
        },
        style: ElevatedButton.styleFrom(
            elevation: 0.0,
            backgroundColor: primaryOrange,
            padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            textStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
      ));
    } else {
      return Container();
    }
  }

  Widget buildButtonApproveQC(BuildContext context, String appSrnumber,
      String wodNumber, String appVhcid, String appDrvid, String woPrint) {
    //if (username == "ADI" || username == "MAJID" || username == "ADMIN") {
    if (_hasSrTab('SR_TAB_QC')) {
      return Expanded(
          child: ElevatedButton.icon(
        icon: Icon(
          Icons.save,
          color: Colors.white,
          size: 15.0,
        ),
        label: pmBtnLabel("Approve"),
        onPressed: () async {
          showDialog(
            context: globalScaffoldKey.currentContext!,
            builder: (context) => pmAlertDialog(
              title: 'Konfirmasi Approve QC',
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    "Apakah Anda yakin ingin Approve / Close WO:",
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: lightOrange,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: accentOrange.withOpacity(0.4)),
                    ),
                    child: Text(
                      appSrnumber,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: darkOrange,
                      ),
                    ),
                  ),
                  if (wodNumber.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      "No. WO: $wodNumber",
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ],
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: () {
                    Navigator.of(globalScaffoldKey.currentContext!).pop(false);
                    resetTeks();
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.grey.shade700,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                  ),
                  child: const Text(
                    'No',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                ),
                ElevatedButton.icon(
                  icon: const Icon(
                    Icons.check,
                    color: Colors.white,
                    size: 16.0,
                  ),
                  label: pmBtnLabel("Yes"),
                  onPressed: () async {
                    Navigator.of(globalScaffoldKey.currentContext!).pop(false);
                    closeWoRequestServiceQC(
                        appSrnumber, wodNumber, appVhcid, appDrvid, woPrint, "");
                  },
                  style: pmBtnStyle(primaryOrange),
                ),
              ],
            ),
          );
        },
        style: ElevatedButton.styleFrom(
            elevation: 0.0,
            backgroundColor: Color(0xFFE67E22),
            padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            textStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
      ));
    } else {
      return Container();
    }
  }

  dateTimePickerWidget(BuildContext context) {
    return DatePicker.showDatePicker(
      context,
      dateFormat: 'dd MMMM yyyy HH:mm',
      initialDateTime: DateTime.now(),
      minDateTime: DateTime(2000),
      maxDateTime: DateTime(3000),
      onMonthChangeStartWithFirstDate: true,
      onConfirm: (dateTime, List<int> index) {
        print('Done');
        DateTime selectdate = dateTime;
        selEstimasi = DateFormat('yyyy-MM-dd HH:mm').format(selectdate);
        print(selEstimasi);
        setState(() {
          txtEstimasi.text = selEstimasi.toString() + ":00";
        });
      },
    );
  }

  var isShowLocid = false;
  Widget _buildSrTab(String code) {
    final title = _srTabTitles[code];
    switch (code) {
      case 'SR_TAB_CREATE':
        return Tab(icon: const Icon(Icons.car_repair, size: 20), text: title?.isNotEmpty == true ? title : 'CREATE SR');
      case 'SR_TAB_HANDOVER':
        return Tab(icon: const Icon(Icons.car_repair, size: 20), text: title?.isNotEmpty == true ? title : 'SERAH TERIMA');
      case 'SR_TAB_OPNAME':
        return Tab(icon: const Icon(Icons.list, size: 20), text: title?.isNotEmpty == true ? title : 'OPNAME');
      case 'SR_TAB_FOREMAN':
        return Tab(icon: const Icon(Icons.list, size: 20), text: title?.isNotEmpty == true ? title : 'FOREMAN');
      case 'SR_TAB_PROSES':
        return Tab(icon: const Icon(Icons.list, size: 20), text: title?.isNotEmpty == true ? title : 'PROSES');
      default:
        return Tab(icon: const Icon(Icons.list, size: 20), text: title?.isNotEmpty == true ? title : 'QC');
    }
  }

  Widget _buildSrTabPage(String code, BuildContext context) {
    switch (code) {
      case 'SR_TAB_CREATE': return _buildListViewCREATE(context);
      case 'SR_TAB_HANDOVER': return _buildListViewCHKUNITS(context);
      case 'SR_TAB_OPNAME': return _buildListViewOPNAME(context);
      case 'SR_TAB_FOREMAN': return _buildListViewStartFOREMAN(context);
      case 'SR_TAB_PROSES': return _buildListViewFinish(context);
      default: return _buildListViewQC(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: _srTabCodes.length,
      child: Theme(
        data: Theme.of(context).copyWith(
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              elevation: 0.0,
              backgroundColor: primaryOrange,
              foregroundColor: Colors.white,
              shadowColor: Colors.transparent,
              side: BorderSide.none,
              textStyle: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 13),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            ),
          ),
        ),
        child: PopScope(
            canPop: false,
            onPopInvokedWithResult: (didPop, result) {
              if (!didPop) {
                Navigator.pushReplacement(context,
                    MaterialPageRoute(builder: (context) => ViewDashboard()));
              }
            },
            child: Scaffold(
              backgroundColor: backgroundColor,
              appBar: AppBar(
                backgroundColor: primaryOrange,
                foregroundColor: Colors.white,
                elevation: 2,
                leading: IconButton(
                  icon: Icon(Icons.arrow_back, color: Colors.white),
                  iconSize: 20.0,
                  onPressed: () {
                    _goBack(context);
                  },
                ),
                bottom: _srTabCodes.isEmpty ? null : TabBar(
                  controller: _tabController,
                  isScrollable: true,
                  indicatorColor: Colors.white,
                  indicatorWeight: 3,
                  labelColor: Colors.white,
                  unselectedLabelColor: Colors.white70,
                  labelStyle:
                      TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
                  unselectedLabelStyle:
                      TextStyle(fontWeight: FontWeight.w500, fontSize: 12),
                  tabs: _srTabCodes.map(_buildSrTab).toList(),
                ),
                title: Text('Service Request', // MENU SR
                    style: TextStyle(
                        color: Colors.white, fontWeight: FontWeight.w600)),
              ),
              body: _srTabsLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _srTabsError != null
                      ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                          const Text('Gagal memuat menu Service Request'),
                          TextButton(onPressed: _loadSrTabs, child: const Text('Coba lagi')),
                        ]))
                      : _srTabCodes.isEmpty
                          ? const Center(child: Text('Tidak ada tab Service Request untuk role ini'))
                          : SafeArea(
                top: false,
                bottom: true,
                child: TabBarView(
                  key: globalScaffoldKey,
                  controller: _tabController,
                   children: _srTabCodes.map((code) => _buildSrTabPage(code, context)).toList(),
                ),
              ),
            )),
      ),
    );
  }
}

class _ItemSearchDialog extends StatefulWidget {
  final String initialSearch;
  final TextEditingController searchController;
  final Future<List<Map<String, dynamic>>> Function(String search) onSearch;
  final Widget Function(Map<String, dynamic> item, int index) itemBuilder;

  const _ItemSearchDialog({
    required this.initialSearch,
    required this.searchController,
    required this.onSearch,
    required this.itemBuilder,
  });

  @override
  State<_ItemSearchDialog> createState() => _ItemSearchDialogState();
}

class _ItemSearchDialogState extends State<_ItemSearchDialog> {
  List<Map<String, dynamic>> _items = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    widget.searchController.text = widget.initialSearch;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _load(widget.initialSearch);
    });
  }

  Future<void> _load(String query) async {
    if (mounted) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final result = await widget.onSearch(query);
      if (!mounted) return;
      setState(() {
        _items = result;
        _loading = false;
        if (result.isEmpty) {
          _error = "Data part tidak di temukan";
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _items = [];
        _loading = false;
        _error = "Gagal load data item";
      });
    }
  }

  static const Color _primary = Color(0xFFFF8C69);
  static const Color _light = Color(0xFFFFF4E6);
  static const Color _accent = Color(0xFFFFB347);
  static const Color _dark = Color(0xFFE07B39);
  static const Color _card = Color(0xFFFFF8F0);

  ButtonStyle get _whiteBtn => ElevatedButton.styleFrom(
        elevation: 0,
        backgroundColor: _primary,
        foregroundColor: Colors.white,
        disabledForegroundColor: Colors.white70,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      );

  Widget _whiteLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w600,
        fontSize: 13,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return AlertDialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      backgroundColor: _card,
      titlePadding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      contentPadding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
      actionsPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      title: Row(
        children: [
          const Icon(Icons.inventory_2_outlined, color: _dark, size: 22),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'List Detail Item',
              style: TextStyle(
                color: _dark,
                fontWeight: FontWeight.w700,
                fontSize: 16,
              ),
            ),
          ),
          if (!_loading)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: _light,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '${_items.length}',
                style: const TextStyle(
                  color: _primary,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ),
        ],
      ),
      content: SizedBox(
        width: size.width,
        height: size.height * 0.7,
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: widget.searchController,
                    cursorColor: _primary,
                    style: TextStyle(color: Colors.grey.shade800, fontSize: 14),
                    keyboardType: TextInputType.text,
                    textInputAction: TextInputAction.search,
                    onSubmitted: (value) => _load(value),
                    decoration: InputDecoration(
                      labelText: "Partname",
                      hintText: "Cari partname / item id",
                      isDense: true,
                      filled: true,
                      fillColor: Colors.white,
                      labelStyle:
                          TextStyle(color: Colors.grey.shade600, fontSize: 13),
                      hintStyle:
                          TextStyle(color: Colors.grey.shade400, fontSize: 13),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 12),
                      prefixIcon:
                          const Icon(Icons.search, color: _primary, size: 20),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: _primary, width: 2),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () => _load(widget.searchController.text),
                  style: _whiteBtn,
                  child: _whiteLabel("Search"),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Expanded(
              child: _loading
                  ? const Center(
                      child: CircularProgressIndicator(color: _primary),
                    )
                  : _items.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.search_off,
                                  size: 40, color: Colors.grey.shade400),
                              const SizedBox(height: 8),
                              Text(
                                _error ?? "Data part tidak di temukan",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.grey.shade600,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.only(bottom: 4),
                          itemCount: _items.length,
                          itemBuilder: (context, index) {
                            return widget.itemBuilder(_items[index], index);
                          },
                        ),
            ),
          ],
        ),
      ),
      actions: [
        ElevatedButton.icon(
          icon: const Icon(Icons.close, color: Colors.white, size: 16),
          label: _whiteLabel("Close"),
          style: ElevatedButton.styleFrom(
            elevation: 0,
            backgroundColor: _accent,
            foregroundColor: Colors.white,
            disabledForegroundColor: Colors.white70,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}
