import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dms_anp/src/Helper/Provider.dart';
import 'package:dms_anp/src/flusbar.dart';
import 'package:dms_anp/src/pages/ViewDashboard.dart';
import 'package:dms_anp/src/pages/inventory/FrmInventory.dart';
import 'package:dms_anp/src/pages/inventory/ListInventory.dart';
import 'package:dms_anp/src/pages/other_menu_style.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:dms_anp/src/Helper/globals.dart' as globals;
import 'package:dms_anp/src/widgets/simple_paginator.dart';

class ListInventoryTrans extends StatefulWidget {
  @override
  _ListInventoryTransState createState() => _ListInventoryTransState();
}

class _ListInventoryTransState extends State<ListInventoryTrans> {
  GlobalKey<PaginatorState> paginatorGlobalKey = GlobalKey();
  String _searchText = "";
  final TextEditingController _filter = new TextEditingController();

  _goBack(BuildContext context) {
    Navigator.pushReplacement(
        context, MaterialPageRoute(builder: (context) => ViewDashboard()));
  }

  TextEditingController _txtSearch = new TextEditingController();
  Icon customIcon = const Icon(Icons.search);
  Widget customSearchBar = const Text('List Inventory');

  @override
  void initState() {
    super.initState();
    _txtSearch.text = "";
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) {
          if (!didPop) {
            Navigator.pushReplacement(
                context, MaterialPageRoute(builder: (context) => ViewDashboard()));
          }
        },
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: customSearchBar,
          leading: IconButton(
            icon: Icon(Icons.arrow_back),
            iconSize: 20.0,
            onPressed: () {
              _goBack(context);
            },
          ),
          actions: <Widget>[
            IconButton(
              icon: customIcon,
              onPressed: () {
                setState(() {
                  print(customIcon.icon == Icons.search);
                  if (customIcon.icon == Icons.search) {
                    customIcon = const Icon(Icons.cancel);
                    customSearchBar = ListTile(
                      onTap: () async {
                        if (_txtSearch.text.isEmpty) {
                          return;
                        } else {
                          _searchText = _txtSearch.text;
                          paginatorGlobalKey.currentState?.changeState(
                              pageLoadFuture: sendInventoryDataRequest,
                              resetState: true);
                        }
                      },
                      leading: Icon(
                        Icons.search,
                        color: Colors.white,
                        size: 28,
                      ),
                      title: TextField(
                        controller: _txtSearch,
                        decoration: InputDecoration(
                          filled: false,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          hintText: 'Trx Inventory number',
                          hintStyle: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontStyle: FontStyle.italic,
                          ),
                          border: InputBorder.none,
                        ),
                        style: TextStyle(
                          color: Colors.white,
                        ),
                      ),
                    );
                  } else {
                    setState(() {
                      _searchText = "";
                      _txtSearch.text = "";
                    });
                    customIcon = const Icon(Icons.search);
                    customSearchBar = const Text('List Inventory');
                  }
                });
              },
            ),
          ],
        ),
        body: Paginator.listView(
          key: paginatorGlobalKey,
          pageLoadFuture: sendInventoryDataRequest,
          pageItemsGetter: (data) => listItemsGetter(data as InventoryTransDataModel),
          listItemBuilder: listItemBuilder,
          loadingWidgetBuilder: loadingWidgetMaker,
          errorWidgetBuilder: errorWidgetMaker,
          emptyListWidgetBuilder: (data) => emptyListWidgetMaker(data),
          totalItemsGetter: (data) => totalPagesGetter(data as InventoryTransDataModel),
          pageErrorChecker: (data) => pageErrorChecker(data as InventoryTransDataModel),
          scrollPhysics: const BouncingScrollPhysics(),
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            setState(() {
              _searchText = "";
              _txtSearch.text = "";
            });
            paginatorGlobalKey.currentState?.changeState(
                pageLoadFuture: sendInventoryDataRequest, resetState: true);
          },
          child: Icon(Icons.refresh),
        ),
      ),
    );
  }

  Future<InventoryTransDataModel> sendInventoryDataRequest(int page) async {
    print('page ${page}');
    try {
      // String url = Uri.encodeFull(
      //     'http://apps.tuluatas.com:8085/cemindo/api/inventory/list_inventory_trans.jsp?method=list-inventory-trans-v1&page=${page}&search=' +
      //         _searchText);
      String url = Uri.encodeFull(
          '${GlobalData.baseUrl}api/inventory/list_inventory_trans.jsp?method=list-inventory-trans-v1&page=${page}&search=' +
              _searchText);
      Uri myUri = Uri.parse(url);
      print(myUri);
      http.Response response = await http.get(myUri);
      print('body ${response.body} end');
      return InventoryTransDataModel.fromResponse(response);
    } catch (e) {
      if (e is IOException) {
        //paginatorGlobalKey
        alert(context, 2, "Please check your internet connection.", "warning");
        return InventoryTransDataModel.withError(
            'Please check your internet connection.');
      } else {
        alert(context, 2, "Something went wrong.", "warning");
        return InventoryTransDataModel.withError('Something went wrong.');
      }
    }
  }

  List<Map<String, dynamic>> listItemsGetter(InventoryTransDataModel data) {
    List<Map<String, dynamic>> list = [];
    print("listItemsGetter");
    data.inventorydataModel.forEach((value) {
      list.add({
        "inv_trx_number": value['inv_trx_number'],
        "inv_trx_status": value['inv_trx_status'],
        "inv_trx_type": value['inv_trx_type'],
        "from_ware_house": value['from_ware_house'],
        "wo_number": value['wo_number'],
        "locid": value['locid'],
        "created_user": value['created_user'],
        "nopol": value['nopol'],
      });
    });
    return list;
  }

  Widget listItemBuilder(value, int index) {
    //print(value["drvid"]);
    return Card(
      elevation: 2.0,
      color: const Color(0xFFFFF8F0),
      shadowColor: const Color(0x20FF8C69),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0x73FFB347)),
      ),
      margin: new EdgeInsets.symmetric(horizontal: 10.0, vertical: 6.0),
      child: Column(
        children: <Widget>[
          Container(
            width: MediaQuery.of(context).size.width,
            decoration: const BoxDecoration(color: Color(0xFFFFF4E6)),
            child: Container(
              child: ListTile(
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
                  leading: Container(
                    padding: EdgeInsets.only(right: 12.0),
                    decoration: new BoxDecoration(
                        border: new Border(
                            right: new BorderSide(
                                width: 1.0, color: Colors.black45))),
                    child: const Icon(Icons.inventory_2_outlined, color: Color(0xFFFF8C69)),
                  ),

                  title: Text(
                    "Inv. Trx Number: ${value['inv_trx_number']}",
                    style: TextStyle(
                        color: Colors.black, fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
                    Text(
                        "Nopol: ${value['nopol']}",
                        style: TextStyle(color: Colors.black)),
                    Divider(
                      color: Colors.transparent,
                      height: 0,
                    ),
                    Text(
                        "Inv. Trx Status / Type: ${value['inv_trx_status']} / ${value['inv_trx_type']}",
                        style: TextStyle(color: Colors.black)),
                    Divider(
                      color: Colors.transparent,
                      height: 0,
                    ),
                    Text("From Ware House: ${value['from_ware_house']}",
                        style: TextStyle(color: Colors.black)),
                    Divider(
                      color: Colors.transparent,
                      height: 0,
                    ),
                    Text("Wo Number: ${value['wo_number']=='null'?'-':value['wo_number']}",
                        style: TextStyle(color: Colors.black)),
                    Divider(
                      color: Colors.transparent,
                      height: 0,
                    ),
                    Text("Cabang: ${value['locid']}",
                        style: TextStyle(color: Colors.black)),
                  ]),
                  // trailing: Icon(Icons.keyboard_arrow_right,
                  //     color: Colors.black, size: 30.0)
              ),
            ),
          ),
          Container(
            width: MediaQuery.of(context).size.width,
            padding: EdgeInsets.all(10.0),
            decoration: const BoxDecoration(color: Color(0xFFFFF4E6)),
            child: Container(
              child: Row(children: <Widget>[
                Expanded(
                    child: ElevatedButton.icon(
                  icon: Icon(
                    Icons.add,
                    color: Colors.white,
                    size: 15.0,
                  ),
                  label: Text("Add"),
                  onPressed: () {
                    globals.inv_trx_number = value['inv_trx_number'];
                    globals.from_ware_house = value['from_ware_house'];
                    globals.inv_trx_type = value['inv_trx_type'];
                    globals.inv_locid = value['locid'];
                    globals.inv_method = "";
                    Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                            builder: (context) => OtherMenuStyle.wrap(context, FrmInventory(invTrxStatusBarang: '',))));
                  },
                  style: ElevatedButton.styleFrom(
                      elevation: 0.0,
                      backgroundColor: const Color(0xFFFFB347),
                      padding: EdgeInsets.symmetric(horizontal: 5, vertical: 0),
                      textStyle:
                          TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                )),
                SizedBox(
                  width: 2,
                ),
                Expanded(
                    child: ElevatedButton.icon(
                  icon: Icon(
                    Icons.check,
                    color: Colors.white,
                    size: 15.0,
                  ),
                  label: Text("Transaction Detail"),
                  onPressed: () async {
                    print(value['inv_trx_number']);
                    globals.inv_trx_number = value['inv_trx_number'];
                    globals.from_ware_house = value['from_ware_house'];
                    globals.inv_trx_type = value['inv_trx_type'];
                    Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                            builder: (context) => OtherMenuStyle.wrap(context, ListInventory())));
                  },
                  style: ElevatedButton.styleFrom(
                      elevation: 0.0,
                      backgroundColor: const Color(0xFFFFB347),
                      padding:
                          EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                      textStyle:
                          TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                )),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget loadingWidgetMaker() {
    return Container(
      alignment: Alignment.center,
      height: 160.0,
      child: CircularProgressIndicator(),
    );
  }

  Widget errorWidgetMaker(dynamic data, VoidCallback retry) {
    final inventorydataModel = data as InventoryTransDataModel?;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Text(inventorydataModel?.errorMessage ?? "Something went wrong."),
        ),
        TextButton(
          onPressed: retry,
          child: Text('Retry'),
        )
      ],
    );
  }

  Widget emptyListWidgetMaker(dynamic data) {
    return Center(
      child: Text('Tidak ada inventory dalam list'),
    );
  }

  int totalPagesGetter(dynamic data) {
    return (data as InventoryTransDataModel).total;
  }

  bool pageErrorChecker(dynamic data) {
    return (data as InventoryTransDataModel).statusCode != 200;
  }
}

class InventoryTransDataModel {
  late List<dynamic> inventorydataModel;
  late int statusCode;
  late String errorMessage;
  late int total;
  late int nItems;

  InventoryTransDataModel.fromResponse(http.Response response) {
    statusCode = response.statusCode;
    List jsonData = json.decode(response.body);
    inventorydataModel = jsonData[1] ?? [];
    total = ((jsonData[0] as Map)['total'] ?? 0) as int;
    nItems = inventorydataModel.length;
    errorMessage = '';
  }

  InventoryTransDataModel.withError(String msg)
      : inventorydataModel = [],
        statusCode = 0,
        total = 0,
        nItems = 0,
        errorMessage = msg;
}
