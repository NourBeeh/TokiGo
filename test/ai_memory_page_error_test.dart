// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tokigo/core/memory/memory_model.dart';
import 'package:tokigo/core/memory/memory_repository.dart';
import 'package:tokigo/core/network/api_error.dart';
import 'package:tokigo/core/network/api_result.dart';
import 'package:tokigo/core/theme/app_theme.dart';
import 'package:tokigo/features/ai/application/memory_controls_providers.dart';
import 'package:tokigo/features/ai/presentation/pages/ai_memory_page.dart';
import 'package:tokigo/l10n/app_localizations.dart';

class _FailingMemoryRepository implements MemoryRepository {
  @override
  Future<ApiResult<List<MemoryRecord>>> getMyMemories({
    String? type,
    String? source,
    bool includeExpired = false,
  }) async => const ApiResult.failure(ApiNetworkError());

  @override
  Future<ApiResult<MemoryRecord>> createMemory({
    required String type,
    required String key,
    required Map<String, dynamic> value,
    required String source,
    double? confidence,
    String? expiresAt,
  }) async => throw UnimplementedError();

  @override
  Future<ApiResult<MemoryRecord>> updateMemory(
    String id, {
    Map<String, dynamic>? value,
    String? source,
    double? confidence,
    String? expiresAt,
  }) async => throw UnimplementedError();

  @override
  Future<ApiResult<void>> deleteMemory(String id) async =>
      throw UnimplementedError();

  @override
  Future<ApiResult<void>> clearMyMemories() async => throw UnimplementedError();
}

void main() {
  testWidgets('shows the load error instead of the empty state', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          memoryControlsSignedInProvider.overrideWith((ref) async => true),
          memoryControlsRepositoryProvider.overrideWithValue(
            _FailingMemoryRepository(),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const AiMemoryPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('No connection. Check your internet and try again.'),
      findsOneWidget,
    );
    expect(
      find.text(
        AppLocalizations.of(
          tester.element(find.byType(AiMemoryPage)),
        )!.aiMemoryEmpty,
      ),
      findsNothing,
    );
    expect(
      find.text(
        AppLocalizations.of(tester.element(find.byType(AiMemoryPage)))!.retry,
      ),
      findsOneWidget,
    );
  });
}
