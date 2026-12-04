import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tokigo/core/auth/auth_provider.dart';
import 'package:tokigo/core/auth/user_model.dart';
import 'package:tokigo/core/memory/explicit_preference_signal.dart';
import 'package:tokigo/core/network/api_client.dart';
import 'package:tokigo/core/profile/profile_repository.dart';
import 'package:tokigo/core/storage/secure_token_storage.dart';
import 'package:tokigo/features/ai/application/ai_chat_page_providers.dart';
import 'package:tokigo/features/home/providers/home_providers.dart';

class _UnusedApiClient implements ApiClient {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeProfileRepository extends ProfileRepository {
  _FakeProfileRepository(this.profile)
    : super(_UnusedApiClient(), InMemorySecureTokenStorage());

  final ProfileView? profile;
  int fetchCount = 0;

  @override
  Future<ProfileView?> fetchProfile() async {
    fetchCount++;
    return profile;
  }
}

void main() {
  test(
    'loads explicit preferences through the existing profile repository',
    () async {
      final repository = _FakeProfileRepository(
        const ProfileView(
          userId: 'user-1',
          explicitPreferences: ExplicitPreferenceSignal(destination: 'Kyoto'),
        ),
      );
      final container = ProviderContainer(
        overrides: [
          authUserProvider.overrideWithValue(
            const AuthUser(id: 'user-1', email: 'traveller@example.com'),
          ),
          profileRepositoryProvider.overrideWithValue(repository),
        ],
      );
      addTearDown(container.dispose);

      expect(await container.read(aiChatExplicitPreferencesProvider.future), {
        'destination': 'Kyoto',
      });
      expect(repository.fetchCount, 1);
    },
  );

  test('does not fetch profile preferences for a guest', () async {
    final repository = _FakeProfileRepository(null);
    final container = ProviderContainer(
      overrides: [
        authUserProvider.overrideWithValue(null),
        profileRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);

    expect(
      await container.read(aiChatExplicitPreferencesProvider.future),
      isNull,
    );
    expect(repository.fetchCount, 0);
  });

  test(
    'only an explicit personalization opt-out is reported as disabled',
    () async {
      final disabledRepository = _FakeProfileRepository(
        const ProfileView(userId: 'user-1', personalizationEnabled: false),
      );
      final disabledContainer = ProviderContainer(
        overrides: [
          authUserProvider.overrideWithValue(
            const AuthUser(id: 'user-1', email: 'traveller@example.com'),
          ),
          profileRepositoryProvider.overrideWithValue(disabledRepository),
        ],
      );
      addTearDown(disabledContainer.dispose);

      expect(
        await disabledContainer.read(
          aiChatPersonalizationEnabledProvider.future,
        ),
        isFalse,
      );

      final unavailableRepository = _FakeProfileRepository(null);
      final unavailableContainer = ProviderContainer(
        overrides: [
          authUserProvider.overrideWithValue(
            const AuthUser(id: 'user-1', email: 'traveller@example.com'),
          ),
          profileRepositoryProvider.overrideWithValue(unavailableRepository),
        ],
      );
      addTearDown(unavailableContainer.dispose);

      expect(
        await unavailableContainer.read(
          aiChatPersonalizationEnabledProvider.future,
        ),
        isNull,
      );
    },
  );
}
