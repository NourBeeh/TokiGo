import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tokigo/core/ai/ai_assistant_service.dart';
import 'package:tokigo/core/auth/auth_provider.dart';
import 'package:tokigo/core/network/api_client.dart';
import 'package:tokigo/core/network/http_api_client.dart';
import 'package:tokigo/core/profile/profile_repository.dart';
import 'package:tokigo/core/storage/secure_token_storage_provider.dart';
import 'package:tokigo/shared/providers/locale_provider.dart';
import 'package:tokigo/features/ai/application/ai_chat_guest_only_cache.dart';
import 'package:tokigo/features/ai/application/ai_chat_service_adapter.dart';
import 'package:tokigo/features/ai/application/ai_controller.dart';
import 'package:tokigo/features/ai/application/ai_state.dart';
import 'package:tokigo/features/ai/application/chat_search_pipeline.dart';
import 'package:tokigo/features/ai/data/ai_chat_repository.dart';
import 'package:tokigo/features/ai/data/ai_chat_repository_impl.dart';
import 'package:tokigo/features/ai/data/ai_conversation_memory_store.dart';
import 'package:tokigo/features/ai/domain/ai_home_mapper.dart';
import 'package:tokigo/features/search/application/providers/hotel_car_providers.dart'
    show hotelSearchControllerProvider, carSearchControllerProvider;
import 'package:tokigo/features/search/application/providers/search_providers.dart'
    show flightSearchControllerProvider;
import 'package:tokigo/core/storage/offline_cache_providers.dart';
import 'package:tokigo/features/home/providers/home_providers.dart'
    show profileRepositoryProvider;

/// 2C-C2 — provider wiring for the full-screen AI conversation page.
///
/// The CHAT PAGE watches [aiChatControllerProvider] (this file); the legacy
/// `aiControllerProvider` in `ai_providers.dart` stays untouched for its
/// existing consumers (AI-mode shell + bottom sheet) — zero edits there.
///
/// Composition (all existing pieces, one new adapter node):
///   AiController (existing, unchanged)
///     → AiChatServiceAdapter (2C-C2 — identity-aware cache policy)
///       → AiChatRepositoryImpl (2C-C1 — /ai/chat | /ai/query routing)
///
/// Own local HttpApiClient (per-library Riverpod scoping, same shape as
/// 2C-C1's `aiChatApiClientProvider`) + the shared secure token storage.
final aiChatServiceApiClientProvider = Provider<ApiClient>((ref) {
  return HttpApiClient();
});

/// The 2C-C1 conversation repository, rebound for the chat-page slice.
final aiChatServiceRepositoryProvider = Provider<AiChatRepository>((ref) {
  return AiChatRepositoryImpl(
    ref.watch(aiChatServiceApiClientProvider),
    ref.watch(secureTokenStorageProvider),
  );
});

/// The [AiAssistantService] the conversation page talks to — the 2C-C2
/// adapter carrying the guest-only cache policy.
final aiChatServiceAdapterProvider = Provider<AiAssistantService>((ref) {
  return AiChatServiceAdapter(ref.watch(aiChatServiceRepositoryProvider));
});

/// Single shared mapper instance (mirrors `aiHomeMapperProvider`).
final aiChatHomeMapperProvider = Provider<AiHomeMapper>((ref) {
  return const AiHomeMapper();
});

/// Loads the signed-in traveller's explicit AI preferences through the
/// existing profile repository, outside the presentation page.
final aiChatProfileProvider = FutureProvider.autoDispose<ProfileView?>((
  ref,
) async {
  if (ref.watch(authUserProvider) == null) return null;
  return ref.watch(profileRepositoryProvider).fetchProfile();
});

final aiChatExplicitPreferencesProvider =
    FutureProvider.autoDispose<Map<String, dynamic>?>((ref) async {
      if (ref.watch(authUserProvider) == null) return null;
      final profile = await ref.watch(aiChatProfileProvider.future);
      if (profile?.personalizationEnabled != true) return null;
      return profile?.explicitPreferences?.toMap() ?? <String, dynamic>{};
    });

/// `null` means the profile could not be checked; only an explicit `false`
/// should erase a previously saved local transcript.
final aiChatPersonalizationEnabledProvider = FutureProvider.autoDispose<bool?>((
  ref,
) async {
  if (ref.watch(authUserProvider) == null) return null;
  final profile = await ref.watch(aiChatProfileProvider.future);
  return profile?.personalizationEnabled;
});

/// Encrypted Hive transcript store. It is opened only for authenticated
/// conversations and keeps a separate record for each account.
final aiConversationMemoryStoreProvider = Provider<AiConversationMemoryStore>((
  ref,
) {
  return HiveAiConversationMemoryStore();
});

/// The conversation page's reactive state — the EXISTING [AiController]
/// (cache, retry, idle-expiry, rolling cap) driven by the 2C-C2 adapter,
/// with the shared cache wrapped guest-only (see [AiChatGuestOnlyCache]).
final aiChatControllerProvider = StateNotifierProvider<AiController, AiState>((
  ref,
) {
  final tokenStorage = ref.watch(secureTokenStorageProvider);
  final userId = ref.watch(authUserProvider)?.id;
  final AiConversationMemoryStore conversationStore = ref.watch(
    aiConversationMemoryStoreProvider,
  );

  final controller = AiController(
    service: ref.watch(aiChatServiceAdapterProvider),
    mapper: ref.watch(aiChatHomeMapperProvider),
    cache: AiChatGuestOnlyCache(
      inner: ref.watch(offlineCacheProvider),
      tokenStorage: tokenStorage,
    ),
    searchPipeline: ChatSearchPipeline(
      flightSearch: ref.watch(flightSearchControllerProvider.notifier),
      hotelSearch: ref.watch(hotelSearchControllerProvider.notifier),
      carSearch: ref.watch(carSearchControllerProvider.notifier),
      languageCode: () => ref.read(localeProvider).languageCode,
    ),
    conversationMemoryStore: conversationStore,
    conversationScope: userId,
    canPersistConversation: userId == null || userId.isEmpty
        ? null
        : () async {
            if (ref.read(authUserProvider)?.id != userId) return false;
            try {
              final preferences = await ref.read(
                aiChatExplicitPreferencesProvider.future,
              );
              return preferences != null &&
                  ref.read(authUserProvider)?.id == userId;
            } catch (_) {
              return false;
            }
          },
  );

  if (userId != null && userId.isNotEmpty) {
    // An explicit personalization opt-out also removes the in-memory and
    // persisted transcript, so a later opt-in cannot restore old context.
    ref.listen<AsyncValue<bool?>>(aiChatPersonalizationEnabledProvider, (
      _,
      next,
    ) {
      final bool optedOut = next.when(
        data: (enabled) => enabled == false,
        error: (_, _) => false,
        loading: () => false,
      );
      if (optedOut && ref.read(authUserProvider)?.id == userId) {
        controller.reset();
      }
    }, fireImmediately: true);
  }

  return controller;
});
