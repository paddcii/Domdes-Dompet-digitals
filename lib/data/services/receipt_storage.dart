import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Menyimpan foto struk di penyimpanan privat aplikasi (tidak muncul di galeri,
/// tidak bisa dibaca aplikasi lain pada perangkat non-root).
class ReceiptStorage {
  static Future<String> save(String sourcePath) async {
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(base.path, 'receipts'));
    await dir.create(recursive: true);
    final target = p.join(dir.path, 'receipt_${DateTime.now().millisecondsSinceEpoch}.jpg');
    await File(sourcePath).copy(target);
    return target;
  }
}
