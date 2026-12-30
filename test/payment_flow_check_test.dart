import 'dart:convert';
import 'package:dms_anp/src/pages/payment/PaymentPage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Payment add edit and close', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 840);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    SharedPreferences.setMockInitialValues({'username': 'TEST'});
    final actions = <String>[];
    final row = <String, String>{};
    final client = MockClient((request) async {
      final fields = request.bodyFields;
      final method = fields['method']!;
      final data = <String, dynamic>{};
      if (method == 'print') {
        if (fields.containsKey('numbers')) {
          expect(fields['numbers'], 'ANPY001,ANPY002');
        } else {
          expect(fields['number'], 'ANPY001');
        }
        return http.Response('{"status_code":404,"message":"PDF belum tersedia."}', 200);
      }
      if (method == 'options') {
        data.addAll({
          'drivers': [],
          'locations': [{'id': 'LOC', 'label': 'Cabang'}],
          'vehicles': [],
          'types': [
            {'id': 'TYPE', 'label': 'Test'}
          ]
        });
      } else if (method == 'list') {
        final rows = [
          row,
          if (row['status'] == 'OPEN') {...row, 'number': 'ANPY002', 'amount': '10000'},
        ];
        data['rows'] = rows.where((item) =>
            item['status'] == fields['status'] &&
            item['number']!.contains(fields['search']!)).toList();
        data['more'] = false;
      } else {
        actions.add(method);
        if (method != 'close') expect(fields['location'], 'LOC');
        if (method != 'add') {
          expect(fields['number'], 'ANPY001');
          expect(fields['version'], row['version']);
        }
        row.addAll(fields);
        row.addAll({
          'number': 'ANPY001',
          'driverName': '',
          'typeName': 'Test',
          'status': method == 'close' ? 'CLOSE' : 'OPEN',
          'version': actions.length.toString()
        });
        data['number'] = row['number'];
      }
      return http.Response(jsonEncode({'status_code': 200, 'data': data}), 200);
    });
    await tester.pumpWidget(MaterialApp(home: PaymentPage(client: client)));
    await tester.pumpAndSettle();
    Future<void> tap(String text) async {
      final target = text == 'Payment Type' || text == 'Lokasi / Cabang'
          ? find
              .ancestor(of: find.text(text), matching: find.byType(InkWell))
              .first
          : find.text(text).last;
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    await tap('Add');
    await tap('Payment Type');
    await tap('TYPE - Test');
    await tap('Lokasi / Cabang');
    await tap('LOC - Cabang');
    await tester.enterText(find.byType(TextFormField).at(2), '25000');
    await tap('Add Payment');
    expect(actions, ['add']);
    expect(find.text('Rp 25.000'), findsOneWidget);
    final search = find.byType(TextField).first;
    await tester.enterText(search, 'ANPY001');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    expect(find.text('ANPY002'), findsNothing);
    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();
    await tester.enterText(search, 'ANPY002');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    expect(find.text('ANPY001'), findsNothing);
    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();
    await tap('Print terpilih (2)');
    await tap('Hapus pilihan');
    await tester.enterText(search, 'ANPY001');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    await tap('Print');
    expect(find.text('PDF belum tersedia.'), findsOneWidget);
    await tap('Edit');
    await tester.enterText(find.byType(TextFormField).at(2), '50000');
    await tap('Simpan Edit');
    expect(actions, ['add', 'edit']);
    expect(find.text('Rp 50.000'), findsOneWidget);
    await tap('Payment Close');
    await tap('Batal');
    expect(actions, ['add', 'edit']);
    await tap('Payment Close');
    await tap('Payment Close');
    expect(actions, ['add', 'edit', 'close']);
    await tap('CLOSE');
    expect(find.text('Rp 50.000'), findsOneWidget);
    expect(find.text('Print'), findsOneWidget);
    expect(find.text('Edit'), findsNothing);
    expect(find.text('Payment Close'), findsNothing);
  });
}
