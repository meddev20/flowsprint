import 'dart:convert';
import 'dart:io';
import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/models.dart';

class ExportService {
  Future<void> exportToCsv(List<FocusSession> sessions) async {
    List<List<dynamic>> rows = [
      ['Date', 'Task', 'Duration (m)', 'Type', 'Tag', 'Note']
    ];

    for (var s in sessions) {
      rows.add([
        s.timestamp.toIso8601String(),
        s.taskName ?? 'N/A',
        s.durationSeconds ~/ 60,
        s.type.name,
        s.tag ?? '',
        s.note ?? ''
      ]);
    }

    String csvContent = const ListToCsvConverter().convert(rows);
    final directory = await getTemporaryDirectory();
    final file = File('${directory.path}/focus_history.csv');
    await file.writeAsString(csvContent);

    await Share.shareXFiles([XFile(file.path)], text: 'My FocusFlow Pro History');
  }

  Future<void> exportToJson(List<FocusSession> sessions) async {
    final List<Map<String, dynamic>> data = sessions.map((s) => s.toMap()).toList();
    final jsonContent = jsonEncode(data);
    
    final directory = await getTemporaryDirectory();
    final file = File('${directory.path}/focus_history.json');
    await file.writeAsString(jsonContent);

    await Share.shareXFiles([XFile(file.path)], text: 'My FocusFlow Pro History');
  }
}
