import 'dart:convert';

import 'package:dms_anp/src/pages/pb/PrCreateTab.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('creates a PO header and adds, edits, and deletes its part',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(640, 1280);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    SharedPreferences.setMockInitialValues({'username': 'LOCAL'});

    const header = {
      'ponbr': 'ANPO-TEST',
      'status': 'OPEN',
      'date': '2026-12-22',
      'warehouse': 'WH',
      'vendor': 'Vendor Test',
    };
    const part = {
      'pb': 'ANPR-TEST',
      'pb_line': '4',
      'item': 'ITEM-TEST',
      'name': 'Part Test',
      'qty': '4',
      'unit': 'PCS',
    };
    const units = [
      {'id': 'PCS', 'label': 'PCS'}
    ];
    final rows = <Map<String, String>>[];
    final writes = <Map<String, String>>[];
    final client = MockClient((request) async {
      expect(request.url.path, endsWith('/api/po/create_po.jsp'));
      final fields = request.bodyFields;
      switch (fields['method']) {
        case 'options':
          return _ok({
            'location': 'LOC',
            'vendors': [
              {'id': 'V1', 'label': 'Vendor Test'}
            ],
            'warehouses': [
              {'id': 'WH', 'label': 'Gudang Test'}
            ],
          });
        case 'create':
          expect(fields['vendor'], 'V1');
          expect(fields['warehouse'], 'WH');
          expect(fields['notes'], 'Catatan PO uji');
          return _ok({'ponbr': 'ANPO-TEST'});
        case 'list':
          return _ok({
            'requests': [header]
          });
        case 'detail':
          return _ok({
            'header': header,
            'items': rows,
            'units': units,
            'editable': true,
          });
        case 'parts':
          return _ok({
            'items': [part],
          });
        case 'save-line':
          writes.add(fields);
          rows
            ..clear()
            ..add({
              ...part,
              ...fields,
              'line': '1',
              'editable': '1',
              'version': 'v${writes.length}',
            });
          return _ok({});
        case 'delete-line':
          writes.add(fields);
          rows.clear();
          return _ok({});
        default:
          throw StateError('Unexpected method ${fields['method']}');
      }
    });

    await http.runWithClient(() async {
      Future<void> tap(Finder target) async {
        await tester.ensureVisible(target);
        await tester.tap(target);
        await tester.pumpAndSettle();
      }

      Future<void> fill(String label, String value) async {
        final field = find.ancestor(
          of: find.text(label),
          matching: find.byType(TextFormField),
        );
        await tester.ensureVisible(field);
        await tester.enterText(field, value);
        await tester.pumpAndSettle();
      }

      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: PoCreateTab())),
      );
      await tester.pumpAndSettle();
      await tap(find.text('Pilih Vendor'));
      await tap(find.text('Vendor Test'));
      await tap(find.text('Gudang tujuan'));
      await tap(find.text('Gudang Test'));
      await fill('Notes', 'Catatan PO uji');
      await tap(find.text('Submit'));
      expect(find.text('Transaction Detail'), findsOneWidget);
      await tap(find.text('Add Item'));
      await tap(find.text('Select Part'));
      await tap(find.text('Pilih'));
      await fill('Unit Cost', '500');
      await tap(find.text('Simpan'));
      expect(writes.single['pb_line'], '4');
      expect(writes.single['ponbr'], 'ANPO-TEST');
      await tap(find.text('Edit'));
      await fill('Qty', '2');
      await tap(find.text('Simpan'));
      expect(writes.last['line'], '1');
      expect(writes.last['version'], 'v1');
      expect(find.text('2 PCS'), findsOneWidget);
      await tap(find.text('Delete'));
      await tap(find.text('Batal'));
      expect(writes, hasLength(2));
      await tap(find.text('Delete'));
      await tap(find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Delete'),
      ));
      expect(writes.last['method'], 'delete-line');
      expect(writes.last['version'], 'v2');
      expect(find.text('Belum ada detail barang.'), findsOneWidget);
      await tap(find.byType(CloseButton));
      expect(find.text('ANPO-TEST'), findsOneWidget);
    }, () => client);
  });
}

http.Response _ok(Map<String, dynamic> data) =>
    http.Response(jsonEncode({'status_code': 200, 'data': data}), 200);
