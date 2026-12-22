import 'package:flutter/services.dart';
import 'package:unique_identifier/unique_identifier.dart';

const mechanicDeviceIdRequired =
    'IMEIID perangkat tidak dapat dibaca. Start/Stop dibatalkan.';

Future<String?> readMechanicDeviceId() async {
  try {
    final id = (await UniqueIdentifier.serial)?.trim() ?? '';
    const invalidIds = {'', 'null', 'undefined', 'failed to get unique identifier'};
    return invalidIds.contains(id.toLowerCase()) ? null : id;
  } on PlatformException {
    return null;
  } on MissingPluginException {
    return null;
  }
}
