import 'package:dms_anp/src/Color/hex_color.dart';
import 'package:dms_anp/src/pages/DetailMenu.dart';
import 'package:dms_anp/src/pages/inventory/ListInventoryTrans.dart';
import 'package:dms_anp/src/pages/inventory/MasterInventory.dart';
import 'package:dms_anp/src/pages/other_menu_style.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../flusbar.dart';
import 'package:dms_anp/src/Helper/globals.dart' as globals;

class SubMenuInventory extends StatefulWidget {
  @override
  _SubMenuInventoryState createState() => _SubMenuInventoryState();
}

class _SubMenuInventoryState extends State<SubMenuInventory> {
  GlobalKey globalScaffoldKey = GlobalKey<ScaffoldState>();

  _goBack(BuildContext context) {
    Navigator.pushReplacement(
        context, MaterialPageRoute(builder: (context) => DetailMenu()));
  }

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, dynamic result) {
        if (didPop) return;
        Navigator.pushReplacement(
            context, MaterialPageRoute(builder: (context) => DetailMenu()));
      },
      child: new Scaffold(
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
            //backgroundColor: Colors.transparent,
            //elevation: 0.0,
            centerTitle: true,
            title: const Text('Sub Menu Inventory',
                style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 18))),
        body: Container(
          key: globalScaffoldKey,
          constraints: BoxConstraints.expand(),
          color: const Color(0xFFFFFAF5),
          child: ListTileTheme(
            iconColor: const Color(0xFFFF8C69),
            textColor: const Color(0xFF3A332F),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
            child: buildMenu(context),
          ),
        ),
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

  Widget buildMenu(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
      child: ListView(
        children: <Widget>[
          Container(
            child: Card(
              elevation: 3.0,
              color: const Color(0xFFFFF8F0),
              shadowColor: const Color(0x20FF8C69),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15.0)),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: <Widget>[
                  Container(
                      margin: EdgeInsets.all(5.0),
                      child: InkWell(
                          onTap: () async {
                            SharedPreferences prefs =
                                await SharedPreferences.getInstance();
                            var loginname = prefs.get("loginname");

                            var isOK = globals.akses_pages == null
                                ? globals.akses_pages
                                : globals.akses_pages.where(
                                    (x) => x == "IN" || x == "IR" || x == "UA");
                            print('isOK ${isOK.length}');
                            if (isOK != null) {
                              if (isOK.length > 0) {
                                Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                        builder: (context) =>
                                            OtherMenuStyle.wrap(
                                                context, MasterInventory())));
                              } else {
                                alert(globalScaffoldKey.currentContext!, 0,
                                    "Anda tidak punya akses", "error");
                              }
                            } else {
                              alert(globalScaffoldKey.currentContext!, 0,
                                  "Anda tidak punya akses", "error");
                            }
                          },
                          child: Column(children: <Widget>[
                            ListTile(
                                title: Text("Master Inventory"),
                                leading: Icon(Icons.book),
                                trailing: Icon(Icons.arrow_right)),
                          ]))),
                  Container(
                      margin: EdgeInsets.all(5.0),
                      child: InkWell(
                          onTap: () async {
                            SharedPreferences prefs =
                                await SharedPreferences.getInstance();
                            var loginname = prefs.get("loginname");

                            var isOK = globals.akses_pages == null
                                ? globals.akses_pages
                                : globals.akses_pages.where(
                                    (x) => x == "IN" || x == "IR" || x == "UA");
                            print('isOK ${isOK.length}');
                            if (isOK != null) {
                              if (isOK.length > 0) {
                                Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                        builder: (context) =>
                                            OtherMenuStyle.wrap(context,
                                                ListInventoryTrans())));
                              } else {
                                alert(globalScaffoldKey.currentContext!, 0,
                                    "Anda tidak punya akses", "error");
                              }
                            } else {
                              alert(globalScaffoldKey.currentContext!, 0,
                                  "Anda tidak punya akses", "error");
                            }
                          },
                          child: Column(children: <Widget>[
                            ListTile(
                                title: Text("Transaction Inventory"),
                                leading: Icon(Icons.book),
                                trailing: Icon(Icons.arrow_right)),
                          ]))),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
