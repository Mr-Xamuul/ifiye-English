import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ifiye_english/core/storage/local_storage_service.dart';
import 'package:ifiye_english/data/repositories/cefr_content_repository.dart';
import 'package:ifiye_english/providers/app_provider.dart';
import 'package:ifiye_english/screens/levels/levels_screen.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _validLevel = '''
{
  "id": "A1",
  "title": "A1 - Beginner",
  "descriptionSomali": "Heerka bilowga ah.",
  "introductionSomali": "Barashada English-ka aasaasiga ah.",
  "requiredPreviousLevelId": null,
  "unitFiles": [],
  "finalExamFile": "assets/content/a1/final_exam.json"
}
''';

class _MemoryAssetBundle extends AssetBundle {
  _MemoryAssetBundle(this.assets, {this.failCatalogOnce = false});

  final Map<String, String> assets;
  bool failCatalogOnce;

  @override
  Future<ByteData> load(String key) async {
    final value = assets[key];
    if (value == null) throw FlutterError('Asset not found: $key');
    return ByteData.sublistView(Uint8List.fromList(utf8.encode(value)));
  }

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    if (key == CefrContentRepository.catalogPath && failCatalogOnce) {
      failCatalogOnce = false;
      throw FlutterError('Temporary catalog failure');
    }
    final value = assets[key];
    if (value == null) throw FlutterError('Asset not found: $key');
    return value;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('one broken level file does not hide the valid CEFR levels', () async {
    final bundle = _MemoryAssetBundle({
      CefrContentRepository.catalogPath: jsonEncode({
        'levelFiles': ['valid.json', 'missing.json'],
      }),
      'valid.json': _validLevel,
    });

    final levels = await CefrContentRepository(bundle: bundle).loadLevels();

    expect(levels.map((level) => level.id), ['A1']);
  });

  testWidgets('Levels screen can retry after a temporary asset failure', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final storage = await LocalStorageService.create();
    final state = AppProvider(storage);
    final bundle = _MemoryAssetBundle({
      CefrContentRepository.catalogPath: jsonEncode({
        'levelFiles': ['valid.json'],
      }),
      'valid.json': _validLevel,
    }, failCatalogOnce: true);

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: state,
        child: MaterialApp(
          home: LevelsScreen(repository: CefrContentRepository(bundle: bundle)),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Mar kale isku day'), findsOneWidget);
    await tester.tap(find.text('Mar kale isku day'));
    await tester.pumpAndSettle();

    expect(find.text('Heerarka CEFR'), findsOneWidget);
    expect(find.text('A1'), findsOneWidget);
  });
}
