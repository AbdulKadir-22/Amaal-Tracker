// ignore_for_file: depend_on_referenced_packages
import 'dart:convert';
import 'dart:io';
import 'package:sqlite3/sqlite3.dart';

void main() {
  final dbFile = File('assets/db/dua.db');
  if (!dbFile.existsSync()) {
    stderr.writeln('Error: assets/db/dua.db does not exist');
    exit(1);
  }

  final db = sqlite3.open(dbFile.path);

  // Read categories
  final categoriesResultSet = db.select('SELECT * FROM categories ORDER BY id ASC');
  final categories = <Map<String, dynamic>>[];
  final categoryMap = <int, Map<String, dynamic>>{};

  for (final row in categoriesResultSet) {
    final cat = {
      'id': 'cat_${row['id']}',
      'legacyId': row['id'],
      'name': row['name'],
      'iconKey': row['icon_key'],
      'duaCount': row['dua_count'],
      'isPopular': row['is_popular'] == 1,
    };
    categories.add(cat);
    categoryMap[row['id'] as int] = cat;
  }

  // Read duas
  final duasResultSet = db.select('SELECT * FROM duas ORDER BY sort_order ASC, id ASC');
  final duasByCategory = <int, List<Map<String, dynamic>>>{};

  for (final catId in categoryMap.keys) {
    duasByCategory[catId] = [];
  }

  int totalDuas = 0;
  for (final row in duasResultSet) {
    final catId = row['category_id'] as int;
    final dua = {
      'id': 'dua_${row['id']}',
      'legacyId': row['id'],
      'categoryId': 'cat_$catId',
      'title': row['title'],
      'arabic': row['arabic_text'],
      'transliteration': row['transliteration'],
      'translation': row['translation'],
      'reference': row['reference'],
      'arabicAudioUrl': row['arabic_audio_url'],
      'translationAudioUrl': row['translation_audio_url'],
      'sortOrder': row['sort_order'],
    };
    duasByCategory[catId]?.add(dua);
    totalDuas++;
  }

  final outDir = Directory('assets/data/duas');
  if (!outDir.existsSync()) {
    outDir.createSync(recursive: true);
  }

  // Slug helper
  String slugify(String text) {
    return text
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
  }

  final duaFiles = <String>[];
  final encoder = const JsonEncoder.withIndent('  ');

  for (final cat in categories) {
    final legacyId = cat['legacyId'] as int;
    final catDuas = duasByCategory[legacyId] ?? [];
    final slug = slugify(cat['name'] as String);
    final fileName = 'duas_$slug.json';
    duaFiles.add(fileName);

    final catFile = File('${outDir.path}/$fileName');
    catFile.writeAsStringSync('${encoder.convert(catDuas)}\n');
    stdout.writeln('Category: "${cat['name']}" -> $fileName (${catDuas.length} duas)');
  }

  // Save categories.json (strip legacyId or keep for schema)
  final cleanCategories = categories.map((c) {
    return {
      'id': c['id'],
      'name': c['name'],
      'iconKey': c['iconKey'],
      'isPopular': c['isPopular'],
      'sortOrder': c['legacyId'],
    };
  }).toList();

  final categoriesFile = File('${outDir.path}/categories.json');
  categoriesFile.writeAsStringSync('${encoder.convert(cleanCategories)}\n');

  // Save manifest.json
  final manifest = {
    'schemaVersion': 1,
    'dataVersion': 1,
    'categoriesFile': 'categories.json',
    'duaFiles': duaFiles,
  };
  final manifestFile = File('${outDir.path}/manifest.json');
  manifestFile.writeAsStringSync('${encoder.convert(manifest)}\n');

  stdout.writeln('\nConversion complete!');
  stdout.writeln('Total categories converted: ${categories.length}');
  stdout.writeln('Total duas converted: $totalDuas');

  db.close();
}
