import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/widgets.dart' show Rect, WidgetsBinding;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Share a file to another app (Gmail, Drive, WhatsApp…).
Future<void> shareBytes(Uint8List bytes, String name, String mime, {String? subject, String? text}) async {
  final dir = await getTemporaryDirectory();
  final f = File('${dir.path}/$name');
  await f.writeAsBytes(bytes, flush: true);
  await SharePlus.instance.share(ShareParams(files: [XFile(f.path, mimeType: mime, name: name)], subject: subject, text: text, sharePositionOrigin: shareOrigin()));
}

/// iPhone / iPad need a point on screen for the share sheet to come from (else: "sharePositionOrigin: argument must be set").
Rect shareOrigin() {
  try {
    final v = WidgetsBinding.instance.platformDispatcher.views.first;
    final w = v.physicalSize.width / v.devicePixelRatio, h = v.physicalSize.height / v.devicePixelRatio;
    if (w > 4 && h > 4) return Rect.fromLTWH(w / 2 - 1, h / 3, 2, 2);
  } catch (_) {}
  return const Rect.fromLTWH(100, 100, 2, 2);
}

/// Let the person choose where to save the file on the phone (Downloads, Drive…). Returns false when cancelled.
Future<bool> saveBytes(Uint8List bytes, String name) async {
  final path = await FilePicker.platform.saveFile(dialogTitle: 'Save $name', fileName: name, bytes: bytes);
  return path != null;
}

/// Bytes of a picked file when the picker only returned a path.
Future<Uint8List?> readPathBytes(String? path) async => path == null ? null : File(path).readAsBytes();

/// Keeps the last few automatic backups inside the app's own storage.
Future<void> keepAutoBackup(String json, String name) async {
  final dir = Directory('${(await getApplicationDocumentsDirectory()).path}/Backups');
  if (!await dir.exists()) await dir.create(recursive: true);
  await File('${dir.path}/$name').writeAsString(json, flush: true);
  final files = dir.listSync().whereType<File>().toList()..sort((a, b) => b.path.compareTo(a.path));
  for (final f in files.skip(5)) {
    try {
      await f.delete();
    } catch (_) {}
  }
}
