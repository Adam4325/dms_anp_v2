import 'package:flutter/services.dart';

Future<Map<String, String>> readLoginDeviceInfo() async {
  const channel = MethodChannel('dms_anp/login_device');
  try {
    return await channel.invokeMapMethod<String, String>('info') ?? {};
  } on PlatformException {
    return {};
  } on MissingPluginException {
    return {};
  }
}
