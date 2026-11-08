import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../models/category_model.dart';
import '../models/dua_model.dart';

abstract class DuaAssetDatasource {
  Future<List<CategoryModel>> getCategories();
  Future<List<DuaModel>> getAllDuas();
  Future<List<DuaModel>> getDuasByCategory(String categoryId);
  Future<List<DuaModel>> searchDuas(String query);
  Future<DuaModel?> getDuaById(String id);
}

class DuaAssetDatasourceImpl implements DuaAssetDatasource {
  final AssetBundle _bundle;
  final String _basePath;

  DuaAssetDatasourceImpl({
    AssetBundle? bundle,
    String basePath = 'assets/data/duas',
  })  : _bundle = bundle ?? rootBundle,
        _basePath = basePath;

  Map<String, dynamic>? _manifest;
  List<CategoryModel>? _cachedCategories;
  final Map<String, List<DuaModel>> _categoryDuasCache = {};
  List<DuaModel>? _allDuasCache;

  Future<Map<String, dynamic>> _getManifest() async {
    if (_manifest != null) return _manifest!;
    try {
      final jsonStr = await _bundle.loadString('$_basePath/manifest.json');
      _manifest = jsonDecode(jsonStr) as Map<String, dynamic>;
      return _manifest!;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('DuaAssetDatasource: Error loading manifest: $e');
      }
      return {'schemaVersion': 1, 'dataVersion': 1, 'categoriesFile': 'categories.json', 'duaFiles': <String>[]};
    }
  }

  @override
  Future<List<CategoryModel>> getCategories() async {
    if (_cachedCategories != null) return _cachedCategories!;

    final manifest = await _getManifest();
    final catFile = manifest['categoriesFile'] as String? ?? 'categories.json';

    try {
      final jsonStr = await _bundle.loadString('$_basePath/$catFile');
      final list = jsonDecode(jsonStr) as List<dynamic>;
      final categories = <CategoryModel>[];
      for (final item in list) {
        try {
          if (item is Map<String, dynamic>) {
            categories.add(CategoryModel.fromJson(item));
          }
        } catch (e) {
          if (kDebugMode) {
            debugPrint('DuaAssetDatasource: Malformed category skipped: $e');
          }
        }
      }
      _cachedCategories = categories;
      return categories;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('DuaAssetDatasource: Failed to load categories: $e');
      }
      return [];
    }
  }

  static List<DuaModel> _parseDuaJsonList(String jsonStr) {
    final list = jsonDecode(jsonStr) as List<dynamic>;
    final result = <DuaModel>[];
    for (final item in list) {
      try {
        if (item is Map<String, dynamic>) {
          result.add(DuaModel.fromJson(item));
        }
      } catch (e) {
        if (kDebugMode) {
          debugPrint('DuaAssetDatasource: Malformed dua entry skipped: $e');
        }
      }
    }
    return result;
  }

  Future<List<DuaModel>> _loadDuaFile(String fileName) async {
    try {
      final jsonStr = await _bundle.loadString('$_basePath/$fileName');
      // For larger files parse off-thread via compute if running non-test or large payload
      if (jsonStr.length > 10000) {
        return await compute(_parseDuaJsonList, jsonStr);
      } else {
        return _parseDuaJsonList(jsonStr);
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('DuaAssetDatasource: Error loading dua file $fileName: $e');
      }
      return [];
    }
  }

  @override
  Future<List<DuaModel>> getAllDuas() async {
    if (_allDuasCache != null) return _allDuasCache!;

    final manifest = await _getManifest();
    final files = (manifest['duaFiles'] as List<dynamic>?)?.cast<String>() ?? [];

    final all = <DuaModel>[];
    for (final file in files) {
      final duas = await _loadDuaFile(file);
      for (final d in duas) {
        _categoryDuasCache.putIfAbsent(d.categoryId, () => []).add(d);
        all.add(d);
      }
    }

    all.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    _allDuasCache = all;
    return all;
  }

  @override
  Future<List<DuaModel>> getDuasByCategory(String categoryId) async {
    if (_categoryDuasCache.containsKey(categoryId)) {
      return _categoryDuasCache[categoryId]!;
    }

    // If all duas not loaded yet, loading all caches all categories
    await getAllDuas();
    return _categoryDuasCache[categoryId] ?? [];
  }

  @override
  Future<List<DuaModel>> searchDuas(String query) async {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return getAllDuas();

    final all = await getAllDuas();
    return all.where((d) {
      return d.title.toLowerCase().contains(q) ||
          d.translation.toLowerCase().contains(q) ||
          (d.transliteration != null && d.transliteration!.toLowerCase().contains(q)) ||
          d.arabicText.contains(q) ||
          (d.reference != null && d.reference!.toLowerCase().contains(q));
    }).toList();
  }

  @override
  Future<DuaModel?> getDuaById(String id) async {
    final all = await getAllDuas();
    for (final d in all) {
      if (d.id == id) return d;
    }
    return null;
  }
}
