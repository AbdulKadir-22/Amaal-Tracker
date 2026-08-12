import 'dart:convert';
import 'package:flutter/services.dart';
import '../../domain/entities/dua_entity.dart';

/// Local datasource that reads dua data from the bundled JSON asset.
class DuaLocalDatasource {
  static const String _assetPath = 'assets/data/dua_of_the_day.json';

  /// Loads all duas from the JSON asset file.
  Future<List<DuaEntity>> getAllDuas() async {
    final jsonString = await rootBundle.loadString(_assetPath);
    final List<dynamic> jsonList = json.decode(jsonString) as List<dynamic>;

    return jsonList.map((item) {
      final map = item as Map<String, dynamic>;
      return DuaEntity(
        id: map['id'] as String,
        arabic: map['arabic'] as String,
        translation: map['translation'] as String,
        reference: map['reference'] as String,
      );
    }).toList();
  }

  /// Returns a single dua for today, rotating by day-of-year modulo.
  Future<DuaEntity> getDuaOfTheDay() async {
    final duas = await getAllDuas();
    if (duas.isEmpty) {
      return const DuaEntity(
        id: '0',
        arabic: '',
        translation: 'No dua available',
        reference: '',
      );
    }
    final dayOfYear = DateTime.now()
        .difference(DateTime(DateTime.now().year, 1, 1))
        .inDays;
    return duas[dayOfYear % duas.length];
  }
}
