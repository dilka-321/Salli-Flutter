import 'dart:js_interop';
import 'dart:typed_data';

import 'package:flutter/widgets.dart' show Rect;
import 'package:share_plus/share_plus.dart';
import 'package:web/web.dart' as web;

/// Web: share with the iPhone share sheet (Mail, WhatsApp, Files…); falls back to a download.
Future<void> shareBytes(Uint8List bytes, String name, String mime, {String? subject, String? text}) async {
  try {
    await SharePlus.instance.share(ShareParams(files: [XFile.fromData(bytes, mimeType: mime, name: name)], fileNameOverrides: [name], subject: subject, text: text));
  } catch (_) {
    await saveBytes(bytes, name);
  }
}

/// Web has no share-sheet anchor.
Rect? shareOrigin() => null;

/// Web: download the file (on iPhone it opens / saves to Files).
Future<bool> saveBytes(Uint8List bytes, String name) async {
  final blob = web.Blob([bytes.toJS].toJS);
  final url = web.URL.createObjectURL(blob);
  final a = web.HTMLAnchorElement()
    ..href = url
    ..download = name;
  web.document.body?.appendChild(a);
  a.click();
  a.remove();
  Future.delayed(const Duration(seconds: 30), () => web.URL.revokeObjectURL(url));
  return true;
}

Future<Uint8List?> readPathBytes(String? path) async => null;

/// Web: automatic backup copies are kept only by the phone app.
Future<void> keepAutoBackup(String json, String name) async {}
