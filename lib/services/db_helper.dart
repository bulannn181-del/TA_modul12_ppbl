import 'package:flutter/foundation.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

import '../models/setoran.dart';

class DBHelper {
  static const String boxName = 'setoran';
  static Box? _box;

  // Pemberitahuan jika ada perubahan data.
  static final ValueNotifier<int> perubahan = ValueNotifier<int>(0);

  static Future<void> init() async {
    await Hive.initFlutter();
    _box = await Hive.openBox(boxName);
  }

  static Box get box {
    if (_box == null || !_box!.isOpen) {
      throw Exception('Database Hive belum diinisialisasi.');
    }
    return _box!;
  }

  static void _beriTahuPerubahan() {
    perubahan.value++;
  }

  static Future<int> tambahSetoran(Setoran setoran) async {
    final id = DateTime.now().microsecondsSinceEpoch;

    final data = setoran.toMap();
    data['id'] = id;
    data['dirty'] = 1;

    // Key disimpan sebagai String karena Hive hanya menerima integer kecil.
    await box.put(id.toString(), data);
    await box.flush();

    _beriTahuPerubahan();
    return id;
  }

  static Future<List<Setoran>> getSetoran() async {
    final hasil = box.values.map((item) {
      return Setoran.fromMap(Map<String, dynamic>.from(item as Map));
    }).toList();

    hasil.sort((a, b) => (b.id ?? 0).compareTo(a.id ?? 0));

    return hasil;
  }

  static Future<void> updateSetoran(Setoran setoran) async {
    if (setoran.id == null) {
      throw Exception('ID setoran tidak ditemukan.');
    }

    final data = setoran.toMap();
    data['dirty'] = 1;

    await box.put(setoran.id!.toString(), data);
    await box.flush();

    _beriTahuPerubahan();
  }

  static Future<void> hapusSetoran(int id) async {
    await box.delete(id.toString());
    await box.flush();

    _beriTahuPerubahan();
  }

  static Future<int> totalSetoran() async {
    return box.length;
  }

  static Future<int> totalPending() async {
    return box.values.where((item) {
      return (item as Map)['dirty'] == 1;
    }).length;
  }

  static Future<double> totalBerat() async {
    return box.values.fold<double>(0, (total, item) {
      final berat = (item as Map)['berat'] as num;
      return total + berat.toDouble();
    });
  }
}