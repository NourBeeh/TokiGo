import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:tokigo/core/ai/ai_assistant_service.dart';
import 'package:tokigo/core/storage/offline_cache.dart';
import 'package:tokigo/features/ai/application/ai_controller.dart';
import 'package:tokigo/features/ai/data/ai_conversation_memory_store.dart';
import 'package:tokigo/features/ai/domain/ai_chat_message.dart';
import 'package:tokigo/features/ai/domain/ai_home_mapper.dart';
import 'package:tokigo/features/ai/domain/ai_response.dart';

void main() {
  test(
    'restores Hive conversation history and sends it with the next turn',
    () async {
      final DateTime now = DateTime.utc(2026, 12, 4, 18);
      final _MemoryConversationStore memory = _MemoryConversationStore()
        ..snapshots['account-1'] = AiConversationSnapshot(
          messages: const <AiChatMessage>[
            AiChatMessage.user('I prefer quiet hotels in Kyoto.'),
            AiChatMessage.assistant('I will keep that in mind.'),
          ],
          updatedAt: now,
        );
      final _CapturingAiService service = _CapturingAiService();
      final AiController controller = AiController(
        service: service,
        mapper: const AiHomeMapper(),
        cache: MemoryOfflineCache(),
        conversationMemoryStore: memory,
        conversationScope: 'account-1',
        canPersistConversation: () async => true,
        now: () => now,
      );
      addTearDown(controller.dispose);

      await controller.submit('Find a hotel in Kyoto');

      expect(service.history, <Map<String, String>>[
        <String, String>{
          'role': 'user',
          'content': 'I prefer quiet hotels in Kyoto.',
        },
        <String, String>{
          'role': 'assistant',
          'content': 'I will keep that in mind.',
        },
      ]);
      expect(
        controller.state.messages.first.text,
        'I prefer quiet hotels in Kyoto.',
      );

      await Future<void>.delayed(Duration.zero);
      expect(
        memory.snapshots['account-1']?.messages.last.text,
        'Here are stays.',
      );

      controller.reset();
      await Future<void>.delayed(Duration.zero);
      expect(memory.snapshots.containsKey('account-1'), isFalse);
    },
  );

  test(
    'reset prevents an in-flight reply from restoring cleared history',
    () async {
      final Completer<AiResponse> pendingResponse = Completer<AiResponse>();
      final _CapturingAiService service = _CapturingAiService(
        pendingResponse: pendingResponse.future,
      );
      final _MemoryConversationStore memory = _MemoryConversationStore();
      final AiController controller = AiController(
        service: service,
        mapper: const AiHomeMapper(),
        cache: MemoryOfflineCache(),
        conversationMemoryStore: memory,
        conversationScope: 'account-1',
        canPersistConversation: () async => true,
      );
      addTearDown(controller.dispose);

      final Future<void> submission = controller.submit(
        'Find a hotel in Kyoto',
      );
      await service.started.future;
      controller.reset();
      pendingResponse.complete(const AiResponse(text: 'Late reply.'));
      await submission;
      await Future<void>.delayed(Duration.zero);

      expect(controller.state.messages, isEmpty);
      expect(memory.snapshots, isEmpty);
    },
  );
}

class _MemoryConversationStore implements AiConversationMemoryStore {
  final Map<String, AiConversationSnapshot> snapshots =
      <String, AiConversationSnapshot>{};

  @override
  Future<AiConversationSnapshot?> read(String userId) async =>
      snapshots[userId];

  @override
  Future<void> write(
    String userId,
    List<AiChatMessage> messages, {
    required DateTime updatedAt,
  }) async {
    snapshots[userId] = AiConversationSnapshot(
      messages: List<AiChatMessage>.of(messages),
      updatedAt: updatedAt,
    );
  }

  @override
  Future<void> clear(String userId) async => snapshots.remove(userId);
}

class _CapturingAiService implements AiAssistantService {
  _CapturingAiService({this.pendingResponse});

  final Future<AiResponse>? pendingResponse;
  final Completer<void> started = Completer<void>();
  List<Map<String, String>>? history;

  @override
  Future<AiResponse> query(
    String prompt, {
    conversationHistory,
    context,
    timeout,
    token,
  }) async {
    history = conversationHistory;
    if (!started.isCompleted) started.complete();
    final pending = pendingResponse;
    if (pending != null) return pending;
    return const AiResponse(text: 'Here are stays.');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
