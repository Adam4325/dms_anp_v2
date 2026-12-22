import 'dart:convert';

import 'package:dms_anp/src/pages/pb/PrCreateTab.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('draft details stay in the form and are sent on Submit',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(600, 1100);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    SharedPreferences.setMockInitialValues({'username': 'LOCAL'});
    Map<String, String>? create;
    final mock = MockClient((request) async {
      final body = request.bodyFields;
      const options = {
        'companies': [
          {'id': 'AN', 'label': 'Company test'}
        ],
        'types': [
          {'id': 'OPEX', 'label': 'OPEX test'}
        ],
        'accounts': [],
        'divisions': [
          {'id': '01', 'label': 'Division test'}
        ],
      };
      switch (body['method']) {
        case 'options':
          return _ok(options);
        case 'company-options':
          return _ok({
            'locations': [
              {'id': 'L1', 'label': 'Location test'}
            ],
          });
        case 'catalog-items':
          expect(body['company'], 'AN');
          expect(body['warehouse'], 'RR-05 KRG');
          return _ok({
            'items': [
              {'item': 'PART-01', 'name': 'Filter test', 'unit': 'PCS'},
            ],
          });
        case 'create':
          create = body;
          return _ok({'pbnbr': 'LOCAL-PR'});
        default:
          throw StateError('Unexpected method ${body['method']}');
      }
    });

    await http.runWithClient(() async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: PrCreateTab())),
      );
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Detail List'));
      await tester.pumpAndSettle();
      expect(
          find.textContaining('Pilih perusahaan dan gudang'), findsOneWidget);
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();

      Future<void> select(String field, String option) async {
        await tester.tap(find.textContaining(field, findRichText: true).first);
        await tester.pumpAndSettle();
        await tester.tap(find.text(option).last);
        await tester.pumpAndSettle();
      }

      await select('Perusahaan', 'Company test');
      await select('Lokasi', 'Location test');
      await select('Tipe PO', 'OPEX test');
      await select('Divisi', 'Division test');
      await tester.tap(find.text('Pilih tanggal'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Detail List'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add Item'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Select Part'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pilih'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).last, '2,5');
      await tester.tap(find.text('Simpan'));
      await tester.pumpAndSettle();
      expect(find.text('2.5 PCS'), findsOneWidget);
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(find.text('Detail List (1)'), findsOneWidget);
      await tester.tap(find.text('Submit'));
      await tester.pumpAndSettle();
      expect(jsonDecode(create!['details']!), [
        {'item': 'PART-01', 'qty': '2.5'},
      ]);
      expect(find.text('LOCAL-PR'), findsOneWidget);
    }, () => mock);
  });

  testWidgets('saved PR supports Add, part search, and Edit until it closes',
      (tester) async {
    SharedPreferences.setMockInitialValues({'username': 'LOCAL'});
    const launcher = MethodChannel('plugins.flutter.io/url_launcher');
    final messenger = tester.binding.defaultBinaryMessenger;
    Uri? launchedUrl;
    messenger.setMockMethodCallHandler(launcher, (call) async {
      expect(call.method, 'launch');
      launchedUrl = Uri.parse(call.arguments['url'] as String);
      expect(call.arguments['useWebView'], false);
      return true;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(launcher, null));
    const parts = [
      {
        'item': 'PART-01',
        'name': 'Filter test',
        'unit': 'PCS',
        'brand': 'Brand test',
        'type': 'GENUINE',
        'access': 'STD',
        'stock': '12',
      },
      {
        'item': 'PART-02',
        'name': 'Seal test',
        'unit': 'SET',
        'brand': 'Brand edit',
        'type': 'GENUINE',
        'access': 'STD',
        'stock': '5',
      },
    ];
    final searches = <String>[];
    final items = <Map<String, String>>[];
    var status = 'OPEN';
    final saved = <Map<String, String>>[];
    final mock = MockClient((request) async {
      final body = request.bodyFields;
      final header = {
        'pbnbr': 'LOCAL-PR',
        'status': status,
        'warehouse': 'ANP-05 KRG',
        'date': '2026-12-22',
        'type': 'INVENTORY',
        'notes': 'Local check',
      };
      switch (body['method']) {
        case 'list-pr':
          return _ok({
            'requests': [header]
          });
        case 'pr-detail':
          return _ok({
            'header': header,
            'editable': status == 'OPEN',
            'items': items,
          });
        case 'catalog-items':
          expect(body['pbnbr'], 'LOCAL-PR');
          final query = body['search']!;
          searches.add(query);
          return _ok({
            'items':
                parts.where((part) => part['name']!.contains(query)).toList(),
          });
        case 'save-pr-detail':
          saved.add(body);
          final part = parts.singleWhere((row) => row['item'] == body['item']);
          items
            ..clear()
            ..add(
                {...part, 'line': '1', 'qty': body['qty']!, 'status': 'CLOSE'});
          if (body.containsKey('original_item')) status = 'CLOSE';
          return _ok({});
        default:
          throw StateError('Unexpected method ${body['method']}');
      }
    });

    await http.runWithClient(() async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: PrCreateTab())),
      );
      expect(find.text('Add'), findsOneWidget);
      await tester.tap(find.text('Detail List'));
      await tester.pumpAndSettle();
      expect(
          ModalRoute.of(tester.element(find.text('LOCAL-PR'))),
          isA<MaterialPageRoute<void>>()
              .having((route) => route.fullscreenDialog, 'fullscreen', true));
      await tester.tap(find.text('Transaction Detail'));
      await tester.pumpAndSettle();
      expect(launchedUrl?.host, 'apps.tuluatas.com');
      expect(
          launchedUrl?.path, '/trucking/inventory/permintaan-detail_new.jsp');
      expect(launchedUrl?.queryParameters, {
        'number': 'LOCAL-PR',
        'date': '2026-12-22',
        'warehouse': 'ANP-05 KRG',
        'typeee': 'INVENTORY',
        'showClose': '1',
        'showLeft': '0',
      });
      await tester.tap(find.text('Detail Barang'));
      await tester.pumpAndSettle();
      expect(find.text('Buka di Web'), findsOneWidget);

      Future<void> selectPart(String query) async {
        await tester.tap(find.text('Select Part'));
        await tester.pumpAndSettle();
        expect(find.text('List Items Part'), findsOneWidget);
        await tester.enterText(find.byType(TextField).last, query);
        await tester.tap(find.text('Cari'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Pilih'));
        await tester.pumpAndSettle();
      }

      await tester.tap(find.text('Add Item'));
      await tester.pumpAndSettle();
      await selectPart('Filter');
      expect(find.text('Brand test'), findsOneWidget);
      expect(find.text('GENUINE'), findsOneWidget);
      expect(find.text('STD'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField), '2');
      await tester.tap(find.text('Simpan'));
      await tester.pumpAndSettle();
      expect(saved.first['item'], 'PART-01');
      expect(saved.first.containsKey('line'), false);
      expect(find.text('2 PCS'), findsOneWidget);

      await tester.tap(find.text('Edit'));
      await tester.pumpAndSettle();
      await selectPart('Seal');
      await tester.enterText(find.byType(TextFormField), '3');
      await tester.tap(find.text('Simpan'));
      await tester.pumpAndSettle();
      expect(searches, ['', 'Filter', '', 'Seal']);
      expect(saved.last['qty'], '3');
      expect(saved.last['line'], '1');
      expect(saved.last['original_item'], 'PART-01');
      expect(saved.last['item'], 'PART-02');
      expect(find.text('3 SET'), findsOneWidget);
      expect(find.text('Edit'), findsNothing);
      expect(find.text('Add Item'), findsNothing);
    }, () => mock);
  });
}

http.Response _ok(Map<String, dynamic> data) => http.Response(
      jsonEncode({'status_code': 200, 'data': data}),
      200,
    );
