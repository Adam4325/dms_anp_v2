import 'dart:convert';

import 'package:dms_anp/src/pages/inventory/MasterInventory.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  testWidgets('scan performs exact lookup while text search stays available',
      (tester) async {
    const code = '00-01-06-05';
    final requests = <Map<String, String>>[];
    final navigator = GlobalKey<NavigatorState>();
    final client = MockClient((request) async {
      requests.add(request.url.queryParameters);
      return http.Response(
          jsonEncode([
            {
              'ititemid': code,
              'partname': 'Pipe Oil',
              'merk': '-',
              'itemsize': '-',
              'vhtid': 'HINO',
              'photo_item': '',
            },
          ]),
          200);
    });

    await http.runWithClient(() async {
      await tester.pumpWidget(MaterialApp(
        navigatorKey: navigator,
        home: MasterInventory(),
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Scan QR / barcode'));
      navigator.currentState!.pop();
      await tester.pumpAndSettle();
      expect(requests.length, 1);

      await tester.tap(find.byTooltip('Scan QR / barcode'));
      navigator.currentState!.pop(' $code ');
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(find.byType(TextField)).controller!.text,
          code);
      expect(requests.last['search'], code);
      expect(requests.last['is_barcode'], '1');
      expect(find.text('ITEM ID $code'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Pipe Oil');
      await tester.tap(find.byTooltip('Cari inventory'));
      await tester.pumpAndSettle();
      expect(requests.last['search'], 'Pipe Oil');
      expect(requests.last.containsKey('is_barcode'), false);

      await tester.tap(find.byType(Image).first);
      await tester.pumpAndSettle();
      final cancel = find.widgetWithText(ElevatedButton, 'No');
      final camera = find.widgetWithText(ElevatedButton, 'Camera');
      expect(find.descendant(of: cancel, matching: find.byIcon(Icons.close)),
          findsOneWidget);
      expect(
          find.descendant(
              of: camera, matching: find.byIcon(Icons.camera_alt_outlined)),
          findsOneWidget);
      await tester.tap(cancel);
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
    }, () => client);
  });
}
