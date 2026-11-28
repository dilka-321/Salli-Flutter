import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../platform/files_io.dart' if (dart.library.js_interop) '../platform/files_web.dart';
import 'theme.dart';
import 'widgets.dart';

export '../platform/files_io.dart' if (dart.library.js_interop) '../platform/files_web.dart' show shareBytes, saveBytes, keepAutoBackup;

/// Pick a text file (e.g. a backup) and return its contents, or null when cancelled.
Future<String?> pickTextFile() async {
  final r = await FilePicker.platform.pickFiles(type: FileType.any, withData: true);
  final f = r?.files.firstOrNull;
  if (f == null) return null;
  final bytes = f.bytes ?? await readPathBytes(f.path);
  if (bytes == null) return null;
  return utf8.decode(bytes, allowMalformed: true);
}

/// "Save to phone" / "Share to an app" chooser for one file.
Future<void> deliverFileSheet(BuildContext context, {required String title, required String subtitle, required Future<Uint8List> Function() build, required String name, required String mime, String? subject, String? text, VoidCallback? onDone}) {
  return showModalBottomSheet(
    context: context,
    builder: (c) {
      final p = Palette.of(c);
      Future<void> run(bool share) async {
        Navigator.pop(c);
        try {
          final bytes = await build();
          if (share) {
            await shareBytes(bytes, name, mime, subject: subject, text: text);
            onDone?.call();
          } else {
            final ok = await saveBytes(bytes, name);
            if (ok) {
              onDone?.call();
              if (context.mounted) toast(context, 'Saved $name');
            }
          }
        } catch (e) {
          if (context.mounted) toast(context, 'Could not create the file: $e');
        }
      }

      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
            Text(subtitle, textAlign: TextAlign.center, style: TextStyle(color: p.muted)),
            const SizedBox(height: 12),
            ListTile(
              leading: CircleAvatar(backgroundColor: p.pos.withOpacity(.15), child: Icon(Icons.download_rounded, color: p.pos)),
              title: const Text('Save to phone', style: TextStyle(fontWeight: FontWeight.w700)),
              subtitle: const Text('Choose a folder such as Downloads'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => run(false),
            ),
            ListTile(
              leading: CircleAvatar(backgroundColor: const Color(0xFF5B8DEF).withOpacity(.15), child: const Icon(Icons.share_rounded, color: Color(0xFF5B8DEF))),
              title: const Text('Share to an app', style: TextStyle(fontWeight: FontWeight.w700)),
              subtitle: const Text('Gmail, Google Drive, WhatsApp and more'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => run(true),
            ),
            TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
          ]),
        ),
      );
    },
  );
}
