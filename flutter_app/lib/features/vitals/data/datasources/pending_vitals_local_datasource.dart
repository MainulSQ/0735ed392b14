import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../models/pending_vital_model.dart';
import '../models/vital_model.dart';

typedef DirectoryProvider = Future<Directory> Function();

class PendingVitalsLocalDataSource {
  final DirectoryProvider directoryProvider;
  final String fileName;

  PendingVitalsLocalDataSource({
    DirectoryProvider? directoryProvider,
    this.fileName = 'pending_vitals.json',
  }) : directoryProvider = directoryProvider ?? getApplicationDocumentsDirectory;

  Future<void> enqueue(VitalModel model) async {
    final items = await readAll();
    items.add(
      PendingVitalModel(
        vital: model,
        createdAt: DateTime.now().toUtc().toIso8601String(),
      ),
    );
    await replaceAll(items);
  }

  Future<List<PendingVitalModel>> readAll() async {
    final file = await getFile();
    if (!await file.exists()) {
      return [];
    }

    final contents = await file.readAsString();
    if (contents.trim().isEmpty) {
      return [];
    }

    final decoded = jsonDecode(contents);
    if (decoded is! Map<String, dynamic>) {
      return [];
    }

    final pending = decoded['pending'];
    if (pending is! List) {
      return [];
    }

    final List<PendingVitalModel> items = [];
    for (final entry in pending) {
      if (entry is Map<String, dynamic>) {
        items.add(PendingVitalModel.fromJson(entry));
      }
    }

    items.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return items;
  }

  Future<void> removeFirstN(int count) async {
    if (count <= 0) {
      return;
    }
    final items = await readAll();
    final remaining = items.skip(count).toList();
    await replaceAll(remaining);
  }

  Future<void> replaceAll(List<PendingVitalModel> remaining) async {
    final file = await getFile();
    final data = {
      'pending': remaining.map((item) => item.toJson()).toList(),
    };
    await file.parent.create(recursive: true);
    await file.writeAsString(jsonEncode(data));
  }

  Future<int> count() async {
    final items = await readAll();
    return items.length;
  }

  Future<void> clear() async {
    await replaceAll([]);
  }

  Future<File> getFile() async {
    final directory = await directoryProvider();
    return File('${directory.path}/$fileName');
  }
}
