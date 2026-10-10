import 'dart:io';
import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:amaal_tracker/features/journal/presentation/screens/journal_list_screen.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:amaal_tracker/features/journal/data/models/journal_model.dart';
import 'package:amaal_tracker/core/storage/hive_storage_service.dart';
// import 'package:amaal_tracker/constants/storage/storage_keys.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final tempDir = await Directory.systemTemp.createTemp('hive_test');
    Hive.init(tempDir.path);

    if (!Hive.isAdapterRegistered(40)) {
      Hive.registerAdapter(JournalModelAdapter());
    }
    await Hive.openBox(HiveStorageService.userBoxName);
    await Hive.openBox(HiveStorageService.syncQueueBoxName);
    await Hive.openBox('journal_box');
  });

  testWidgets('JournalListScreen renders without crashing', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: JournalListScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();
    final exception = tester.takeException();
    if (exception != null) {
      debugPrint('Exception caught: $exception');
    }
    expect(exception, isNull);
  });
}
